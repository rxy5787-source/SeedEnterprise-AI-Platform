"""Pure draft contracts. No database access or business mutations."""
import re
from decimal import Decimal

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
                from datetime import datetime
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
        clean_rows, missing = [], []
        for i, row in enumerate(rows):
            if not isinstance(row, dict) or set(row) - {"recordType", "occurredAt", "description"}:
                raise ValueError("INVALID_RECORD")
            clean_row = {}
            for k, limit in (("recordType", 32), ("occurredAt", 19), ("description", 4000)):
                v = row.get(k)
                if v is None or v == "":
                    missing.append(f"第{i+1}条:{k}")
                    continue
                if not isinstance(v, str) or len(v) > limit:
                    raise ValueError("INVALID_RECORD")
                if k == "occurredAt":
                    from datetime import datetime
                    if not re.fullmatch(r"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}", v):
                        missing.append(f"第{i+1}条:occurredAt")
                        continue
                    try:
                        datetime.fromisoformat(v)
                    except ValueError:
                        missing.append(f"第{i+1}条:occurredAt")
                        continue
                clean_row[k] = v
            clean_rows.append(clean_row)
        return {"skill": skill, "fields": {"records": clean_rows}, "missing": missing or ([] if rows else ["records"]), "issues": [], "requiresHumanConfirmation": True}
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
