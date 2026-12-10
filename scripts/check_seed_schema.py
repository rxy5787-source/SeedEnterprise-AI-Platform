"""Read-only static preflight; does not connect to MySQL."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1] / "database" / "business"
FILES = ("V001__seed_p0.sql", "V002__seed_workflow_constraints.sql")

def check():
    tables = set()
    errors = []
    for name in FILES:
        sql = (ROOT / name).read_text(encoding="utf-8")
        sql = re.sub(r"(?m)^\s*--.*$", "", sql)
        if re.search(r"\b(DROP|TRUNCATE|DELETE|UPDATE|INSERT)\s+(TABLE|FROM|INTO|seed_)", sql, re.I):
            errors.append(f"{name}: unexpected destructive or data statement")
        if re.search(r"\bundefined\b", sql, re.I):
            errors.append(f"{name}: undefined type")
        for table in re.findall(r"CREATE TABLE\s+`?(\w+)`?", sql, re.I):
            if table in tables or not table.startswith("seed_"):
                errors.append(f"{name}: duplicate or non-seed table {table}")
            tables.add(table)
        for table in re.findall(r"(?:ALTER TABLE|REFERENCES)\s+`?(\w+)`?", sql, re.I):
            if table not in tables:
                errors.append(f"{name}: unknown table {table}")
    if len(tables) != 22:
        errors.append(f"expected 22 tables, got {len(tables)}")
    retired = (ROOT / "V002__seed_workflow_support.sql").read_text(encoding="utf-8")
    if re.sub(r"(?m)^\s*--.*$", "", retired).strip():
        errors.append("retired V002 contains executable content")
    for error in errors:
        print(error, file=sys.stderr)
    print(f"Static preflight: {len(tables)} tables; {len(errors)} errors. No database validation performed.")
    return int(bool(errors))

if __name__ == "__main__":
    sys.exit(check())
