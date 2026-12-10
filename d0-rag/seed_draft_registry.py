"""Pure draft contracts. No database access or business mutations."""
import re
from decimal import Decimal

SKILLS = {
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
