"""Pure draft contracts. No database access or business mutations."""
import re
from decimal import Decimal
from datetime import datetime, timezone, timedelta

SKILLS = {
    "inspection": {
        "description": "检测报告录入",
        "fields": ("reportNo", "sampleNo", "testedAt", "measurements"),
        "required": ("reportNo", "sampleNo", "testedAt", "measurements"),
        "quantities": (),
    },
    "field_records": {
        "description": "田间记录",
        "fields": ("records",),
        "required": ("records",),
        "quantities": (),
    },
    "processing": {
        "description": "加工登记",
        "fields": ("batchNo", "input", "output", "loss", "lossReason", "packageSpec"),
        "required": ("batchNo", "input", "output", "loss"),
        "quantities": ("input", "output", "loss"),
    },
    "receipt": {
        "description": "入库登记",
        "fields": ("receiptNo", "qty", "warehouseName"),
        "required": ("receiptNo", "qty", "warehouseName"),
        "quantities": ("qty",),
    },
    "production": {
        "description": "生产计划",
        "fields": ("planNo", "quantity", "startDate", "endDate", "varietyName", "siteName"),
        "required": ("planNo", "quantity", "startDate", "endDate", "varietyName", "siteName"),
        "quantities": ("quantity",),
    },
}
QTY = re.compile(r"[0-9]{1,15}(?:\.[0-9]{1,3})?\Z")

# Conservative activity aliases: warnings only, never merge distinct records.
ACTIVITY_ALIASES = {
    "harvest": ("收获", "收割", "采收"),
    "sowing": ("播种", "下种"),
    "fertilizing": ("施肥", "追肥"),
    "weeding": ("除草", "拔草"),
    "irrigation": ("灌溉", "浇水"),
    "inspection": ("病虫害巡查", "病虫害检查", "病虫害调查"),
}

def activity_groups(value):
    return {group for group, aliases in ACTIVITY_ALIASES.items()
            if any(alias in value for alias in aliases)}

def similar_activity(left, right):
    a, b = left.get("recordType", ""), right.get("recordType", "")
    if not a or not b:
        return False
    return a in b or b in a or bool(activity_groups(a) & activity_groups(b))

def validate_draft(skill, fields):
    """Missing values stay missing; authoritative IDs never originate from model."""
    if skill not in SKILLS or not isinstance(fields, dict):
        raise ValueError("INVALID_DRAFT")
    spec = SKILLS[skill]
    if set(fields) - set(spec["fields"]):
        raise ValueError("UNKNOWN_FIELD")
    if skill == "inspection":
        clean = {}
        for k in ("reportNo", "sampleNo", "testedAt"):
            v = fields.get(k)
            if v is None or v == "":
                continue
            if not isinstance(v, str) or len(v) > 64:
                raise ValueError("INVALID_FIELD")
            if k == "testedAt":
                if not re.fullmatch(r"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}", v):
                    continue
                try:
                    datetime.fromisoformat(v)
                except ValueError:
                    continue
            clean[k] = v
        rows = fields.get("measurements", [])
        if not isinstance(rows, list) or len(rows) > 100:
            raise ValueError("INVALID_MEASUREMENTS")
        valid, issues = [], []
        for i, row in enumerate(rows):
            if not isinstance(row, dict) or set(row) - {"name", "value", "unit"}:
                raise ValueError("INVALID_MEASUREMENT")
            if not all(isinstance(row.get(k), str) and 0 < len(row[k]) <= limit for k, limit in (("name",128),("value",20),("unit",16))) or not re.fullmatch(r"-?\d{1,12}(?:\.\d{1,6})?", row["value"]):
                issues.append(f"第{i+1}项缺少明确名称、实测值或单位")
                continue
            valid.append(row)
        if valid:
            clean["measurements"] = valid
        return {"skill":skill,"fields":clean,"missing":[k for k in spec["required"] if k not in clean],"issues":issues,"requiresHumanConfirmation":True}
    if skill == "field_records":
        rows = fields.get("records", [])
        if not isinstance(rows, list) or len(rows) > 50:
            raise ValueError("INVALID_RECORDS")
        clean_rows, missing, issues = [], [], []
        seen = set()
        for i, row in enumerate(rows):
            if not isinstance(row, dict) or set(row) - {"recordType", "occurredAt", "description"}:
                raise ValueError("INVALID_RECORD")
            clean_row = {}
            for k, limit in (("recordType", 32), ("occurredAt", 19), ("description", 4000)):
                v = row.get(k)
                if v is None or (isinstance(v, str) and not v.strip()):
                    missing.append(f"第{i+1}条:{k}")
                    continue
                if not isinstance(v, str) or len(v) > limit:
                    raise ValueError("INVALID_RECORD")
                if k == "occurredAt":
                    if not re.fullmatch(r"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}", v):
                        missing.append(f"第{i+1}条:occurredAt")
                        continue
                    try:
                        occurred = datetime.fromisoformat(v)
                        if occurred > datetime.now(timezone(timedelta(hours=8))).replace(tzinfo=None):
                            issues.append(f'第{i+1}条发生时间在未来，请核实原始记录')
                    except ValueError:
                        missing.append(f"第{i+1}条:occurredAt")
                        continue
                clean_row[k] = v.strip()
            if not clean_row:
                issues.append(f'第{i+1}条无有效内容，已忽略')
                continue
            if len(clean_row) == 3:
                signature = tuple(re.sub(r'\s+', '', clean_row[k]) for k in ('recordType', 'occurredAt', 'description'))
                if signature in seen:
                    issues.append(f'第{i+1}条与前文完全重复，已去重')
                    continue
                seen.add(signature)
            for previous in clean_rows:
                if similar_activity(clean_row, previous) and (not clean_row.get('occurredAt') or not previous.get('occurredAt') or clean_row['occurredAt'][:10] == previous['occurredAt'][:10]):
                    issues.append(f'第{i+1}条与前文活动类型相近且日期相同或缺失，请核实是否为同一活动')
                    break
                if clean_row.get('occurredAt') and clean_row.get('occurredAt') == previous.get('occurredAt'):
                    issues.append(f'第{i+1}条与前文发生时间相同，请核实是否重复活动')
                    break
            clean_rows.append(clean_row)
        return {"skill": skill, "fields": {"records": clean_rows}, "missing": missing + ([] if clean_rows else ["records"]), "issues": issues, "requiresHumanConfirmation": True}
    clean = {}
    for name, value in fields.items():
        if value is None or value == "":
            continue
        if not isinstance(value, str) or len(value) > 1000:
            raise ValueError("INVALID_FIELD")
        if name in spec["quantities"] and not QTY.fullmatch(value):
            raise ValueError("INVALID_QUANTITY")
        clean[name] = value
    missing = [name for name in spec["required"] if name not in clean]
    issues = []
    if skill == "processing":
        if all(k in clean for k in ("input", "output", "loss")):
            if Decimal(clean["input"]) <= 0 or Decimal(clean["input"]) != Decimal(clean["output"]) + Decimal(clean["loss"]):
                issues.append("投入量必须大于零且等于产出量加损耗量")
        if "loss" in clean and Decimal(clean["loss"]) > 0 and not clean.get("lossReason"):
            missing.append("lossReason")
    for name in ("qty", "quantity"):
        if name in clean and Decimal(clean[name]) <= 0:
            issues.append(name + "必须大于零")
    return {"skill": skill, "fields": clean, "missing": missing, "issues": issues,
            "requiresHumanConfirmation": True}

FIELD_LABELS = {
    "planNo":"生产计划编号","quantity":"计划数量及单位","startDate":"开始日期",
    "endDate":"结束日期","varietyName":"种子品种","siteName":"生产基地",
    "batchNo":"加工批次编号","input":"投入数量及单位","output":"产出数量及单位",
    "loss":"损耗数量及单位","lossReason":"损耗原因","receiptNo":"入库单编号",
    "qty":"入库数量及单位","warehouseName":"仓库名称","records":"田间活动记录",
    "recordType":"活动类型","occurredAt":"完整发生时间","description":"活动内容",
    "reportNo":"检测报告编号","sampleNo":"样品编号","testedAt":"完整检测时间",
    "measurements":"检测指标、实测值及单位",
}

def clarification(draft):
    questions=[]
    for field in draft["missing"][:200]:
        prefix,sep,key=field.partition(":")
        label=(prefix+"的"+FIELD_LABELS.get(key,key)) if sep else FIELD_LABELS.get(field,field)
        questions.append({"field":field,"question":"请补充"+label+"。"})
    return {"status":"NEEDS_CLARIFICATION" if questions or draft["issues"] else "READY_FOR_REVIEW",
            "questions":questions,"requiresHumanConfirmation":True}
