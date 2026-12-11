"""Preview or add missing departments to the local demo tenant only."""
import argparse
import os
import subprocess
from init_seed_demo_staff import STAFF, lit

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument("--backup-confirmed", action="store_true")
    args = parser.parse_args()
    host = os.getenv("SEED_MYSQL_HOST", "127.0.0.1")
    port = os.getenv("SEED_MYSQL_PORT", "43306")
    db = os.getenv("SEED_MYSQL_DATABASE", "seed_d0")
    if (host, port, db) != ("127.0.0.1", "43306", "seed_d0"):
        raise SystemExit("Refusing non-demo database")
    cmd = [os.getenv("SEED_MYSQL_BIN", "mysql"), "--no-defaults", "--protocol=TCP",
           "-h", host, "-P", port, "-u", os.getenv("SEED_MYSQL_USER", "root"),
           "--default-character-set=utf8mb4", "--batch", "--skip-column-names", db]
    env = dict(os.environ, MYSQL_PWD=os.getenv("SEED_MYSQL_PASSWORD", ""))
    def query(sql):
        return subprocess.check_output(cmd, input=sql.encode("utf-8"), env=env).decode("utf-8").strip()
    roots = query("SELECT d.id FROM system_dept d JOIN system_tenant t ON t.id=d.tenant_id WHERE d.tenant_id=1 AND d.parent_id=0 AND d.deleted=0 AND d.status=0 AND t.deleted=0 AND t.status=0 AND d.name="+lit("种业企业总部")).splitlines()
    if len(roots) != 1:
        raise SystemExit("Expected one enabled demo headquarters; inspect existing department migration first")
    root = int(roots[0])
    missing = []
    blocked = False
    for name in sorted({row[2] for row in STAFF}):
        rows = query(f"SELECT id,status,deleted+0 FROM system_dept WHERE tenant_id=1 AND name={lit(name)}").splitlines()
        if not rows:
            missing.append(name)
            print(name, "MISSING")
        elif len(rows)==1 and rows[0].split("\t")[1:]==["0","0"]:
            print(name, "READY")
        else:
            blocked = True
            print(name, "BLOCKED: ambiguous, disabled or deleted; review manually")
    if not args.apply or not missing:
        return int(blocked or bool(missing))
    if blocked or not args.backup_confirmed:
        raise SystemExit("Resolve blocked departments, stop backend and confirm database backup first")
    statements = ["START TRANSACTION"]
    for name in missing:
        statements.append(f"INSERT INTO system_dept(name,parent_id,sort,status,tenant_id,creator) SELECT {lit(name)},d.id,0,0,1,'seed-demo-dept' FROM system_dept d WHERE d.id={root} AND d.tenant_id=1 AND d.deleted=0 AND d.status=0 AND NOT EXISTS (SELECT 1 FROM system_dept x WHERE x.tenant_id=1 AND x.name={lit(name)})")
    statements.append("COMMIT")
    query(";\n".join(statements)+";")
    print("Department initialization executed; rerun preview before creating staff.")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
