"""Local MySQL business migrations. Default is read-only plan; --apply is explicit."""
import argparse
import hashlib
import os
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "database" / "business"
FILES = (
    "V001__seed_p0.sql",
    "V002__seed_workflow_constraints.sql",
    "V003__seed_ai_execution.sql",
    "V004__seed_skill_execution.sql",
    "V005__seed_skill_usage.sql",
    "V006__seed_operation_timing.sql",
    "V007__seed_receipt_timing.sql",
    "V008__seed_plan_timing.sql",
    "V009__seed_task_timing.sql",
    "V010__seed_assistant_runtime.sql",
    "V011__seed_assistant_session.sql",
    "V012__seed_assistant_context_revision.sql",
    "V013__seed_assistant_route_feedback.sql",
    "V014__seed_assistant_knowledge_feedback.sql",
    "V015__seed_assistant_draft_snapshot.sql",
    "V016__seed_assistant_snapshot_session.sql",
    "V017__seed_assistant_field_feedback.sql",
    "V018__seed_assistant_processing_outcome.sql",
    "V019__seed_assistant_plan_outcome.sql",
    "V020__seed_assistant_receipt_outcome.sql",
    "V021__seed_assistant_harvest_outcome.sql",
    "V022__seed_assistant_inspection_outcome.sql",
    "V023__seed_department_route.sql",
    "V024__seed_task_notice.sql",
    "V025__seed_task_notice_outbox.sql",
    "V026__seed_approval_notice.sql",
    "V027__seed_approval_notice_type.sql",
    "V028__seed_inventory_alert.sql",
    "V029__seed_inventory_alert_notice.sql",
    "V030__seed_organization_defaults.sql",
)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument("--require-current", action="store_true", help="Fail if any migration is pending; never apply SQL")
    args = parser.parse_args()
    if args.require_current and args.apply:
        parser.error("--require-current cannot be combined with --apply")
    db = os.getenv("SEED_MYSQL_DATABASE", "seed_d0")
    if not re.fullmatch(r"[A-Za-z0-9_]{1,64}", db):
        raise SystemExit("Invalid database name")
    cmd = [os.getenv("SEED_MYSQL_BIN","mysql"),"--no-defaults","--protocol=TCP",
           "-h",os.getenv("SEED_MYSQL_HOST","127.0.0.1"),"-P",os.getenv("SEED_MYSQL_PORT","3306"),
           "-u",os.getenv("SEED_MYSQL_USER","root"),"-D",db,"--default-character-set=utf8mb4",
           "--batch","--skip-column-names"]
    env = dict(os.environ, MYSQL_PWD=os.getenv("SEED_MYSQL_PASSWORD",""))
    def query(sql):
        return subprocess.run(cmd,input=sql.encode("utf-8"),env=env,stdout=subprocess.PIPE,check=True).stdout.decode("utf-8").strip()
    files = [(name,(ROOT/name).read_bytes()) for name in FILES]
    actual = {p.name for p in ROOT.glob("V*.sql")} - {"V002__seed_workflow_support.sql"}
    if actual != set(FILES):
        raise SystemExit("Migration manifest mismatch; inspect repository")
    if query("SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=DATABASE() AND table_name IN ('system_users','system_role');") != "2":
        raise SystemExit("Initialize the base application schema first")
    exists = query("SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=DATABASE() AND table_name='seed_schema_migration';") == "1"
    if not exists:
        existing = query("SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=DATABASE() AND LEFT(table_name,5)='seed_';")
        if existing != "0":
            raise SystemExit("Existing untracked seed tables: manual reconciliation required; no automatic baseline")
    ledger = {}
    if exists:
        for line in query("SELECT version,checksum,status FROM seed_schema_migration ORDER BY version;").splitlines():
            version, checksum, status = line.split("\t")
            ledger[version] = (checksum,status)
    expected = {name[:4]:hashlib.sha256(data).hexdigest() for name,data in files}
    legacy_checksums = {"00b5ff9a09788f8129cec4eb1d86c01e14fc8bdb2419ad4e0a051166c2e55b53", "fc5d4c8aff0b6a0915dd53d2660a8aa20be4f2f36f85e405b38b334ce06080d4"}
    archived = ledger.pop("L024", None)
    if archived and (archived[0] not in legacy_checksums or archived[1] != "APPLIED"):
        raise SystemExit("Unexpected legacy migration archive")
    legacy = ledger.get("V024")
    reconcile = bool(legacy and legacy[0] in legacy_checksums and legacy[1] == "APPLIED")
    if reconcile:
        if archived or any(v > "V024" for v in ledger):
            raise SystemExit("Ambiguous legacy migration history")
        if query("SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='seed_dept_post' AND column_name IN ('tenant_id','dept_id','post_id','created_at');") != "4":
            raise SystemExit("Legacy department/post table missing expected columns")
        print("V024 legacy department/post migration detected; archive as L024 on explicit apply")
        del ledger["V024"]
    if set(ledger)-set(expected):
        raise SystemExit("Unknown migration version")
    pending = []
    for name,data in files:
        version = name[:4]
        checksum = expected[version]
        if version in ledger:
            if ledger[version] != (checksum,"APPLIED") or pending:
                raise SystemExit("Migration history mismatch or incomplete migration: "+version)
            print(version,"APPLIED")
        else:
            pending.append((name,data,checksum))
            print(version,"PENDING",name)
    if args.require_current and pending:
        raise SystemExit("Pending business migrations; review migration instructions before startup")
    if not args.apply or not pending:
        return
    if input("Confirm backup exists, services stopped, and no concurrent migration. Type "+db+": ") != db:
        raise SystemExit("Cancelled")
    # A single mysql session holds the advisory lock through all DDL. MySQL DDL
    # auto-commits; an APPLYING marker intentionally survives a partial failure.
    sql = ["SET @seed_lock=GET_LOCK(CONCAT('seed-migrate:',LEFT(SHA2(DATABASE(),256),51)),0);",
           "SET @seed_guard=IF(@seed_lock=1,'SELECT 1','SELECT * FROM information_schema.seed_lock_unavailable');",
           "PREPARE seed_guard FROM @seed_guard; EXECUTE seed_guard; DEALLOCATE PREPARE seed_guard;",
           "CREATE TABLE IF NOT EXISTS seed_schema_migration (version VARCHAR(4) PRIMARY KEY,checksum CHAR(64) NOT NULL,status VARCHAR(16) NOT NULL,applied_at DATETIME(3) NULL) ENGINE=InnoDB;"]
    if reconcile:
        sql.append(f"UPDATE seed_schema_migration SET version='L024' WHERE version='V024' AND checksum='{legacy[0]}' AND status='APPLIED';")
        sql.append("SET @seed_guard=IF(ROW_COUNT()=1,'SELECT 1','SELECT * FROM information_schema.seed_legacy_reconcile_failed');")
        sql.append("PREPARE seed_guard FROM @seed_guard; EXECUTE seed_guard; DEALLOCATE PREPARE seed_guard;")
    for name,data,checksum in pending:
        version=name[:4]
        sql.append(f"INSERT INTO seed_schema_migration(version,checksum,status) VALUES('{version}','{checksum}','APPLYING');")
        sql.append(data.decode("utf-8-sig"))
        sql.append(f"UPDATE seed_schema_migration SET status='APPLIED',applied_at=CURRENT_TIMESTAMP(3) WHERE version='{version}' AND status='APPLYING';")
    sql.append("SELECT RELEASE_LOCK(CONCAT('seed-migrate:',LEFT(SHA2(DATABASE(),256),51)));")
    try:
        query("\n".join(sql))
    except subprocess.CalledProcessError:
        raise SystemExit("Migration stopped. Do not retry blindly: inspect ledger and partial DDL; restore backup or reconcile manually.")
    print("Migration commands completed; formal acceptance is separate.")

if __name__ == "__main__":
    main()
