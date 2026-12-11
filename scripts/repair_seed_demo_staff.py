"""Repair one explicitly selected demo account; preview by default.
Stop backend and back up database before applying. Moving staff changes data scope.
"""
import argparse
import os
import subprocess
from init_seed_demo_staff import STAFF, lit

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("username", choices=[s[0] for s in STAFF])
    p.add_argument("--apply", action="store_true")
    p.add_argument("--backup-confirmed", action="store_true")
    p.add_argument("--allow-department-move", action="store_true")
    args = p.parse_args()
    host, port, db = (os.getenv("SEED_MYSQL_HOST","127.0.0.1"),
                      os.getenv("SEED_MYSQL_PORT","43306"),
                      os.getenv("SEED_MYSQL_DATABASE","seed_d0"))
    if (host,port,db) != ("127.0.0.1","43306","seed_d0"):
        raise SystemExit("Refusing non-demo database")
    cmd = [os.getenv("SEED_MYSQL_BIN","mysql"),"--no-defaults","--protocol=TCP",
           "-h",host,"-P",port,"-u",os.getenv("SEED_MYSQL_USER","root"),
           "--default-character-set=utf8mb4","--batch","--skip-column-names",db]
    env = dict(os.environ,MYSQL_PWD=os.getenv("SEED_MYSQL_PASSWORD",""))
    def query(sql):
        return subprocess.check_output(cmd,input=sql.encode("utf-8"),env=env).decode("utf-8").strip()
    def one(sql):
        rows = query(sql).splitlines()
        if len(rows)!=1:
            raise SystemExit("Missing or ambiguous record; no writes")
        return rows[0]
    user, nick, dept, role = next(s for s in STAFF if s[0]==args.username)
    one("SELECT id FROM system_tenant WHERE id=1 AND deleted=0 AND status=0")
    uid, old = one(f"SELECT id,COALESCE(dept_id,0) FROM system_users WHERE tenant_id=1 AND username={lit(user)} AND deleted=0 AND status=0").split("\t")
    uid, old = int(uid), int(old)
    target = int(one(f"SELECT id FROM system_dept WHERE tenant_id=1 AND name={lit(dept)} AND deleted=0 AND status=0"))
    rid = int(one(f"SELECT id FROM system_role WHERE tenant_id=1 AND code={lit(role)} AND deleted=0 AND status=0"))
    roles = query(f"SELECT r.code FROM system_user_role ur JOIN system_role r ON r.id=ur.role_id AND r.tenant_id=ur.tenant_id WHERE ur.tenant_id=1 AND ur.user_id={uid} AND ur.deleted=0 AND r.deleted=0 AND r.status=0").splitlines()
    if any(x != role for x in roles):
        raise SystemExit("Other active roles present; manual review required to avoid privilege accumulation")
    print(user, "department", old, "->", target, dept, "role", role, "existing", roles)
    if not args.apply:
        return
    if not args.backup_confirmed or (old != target and not args.allow_department_move):
        raise SystemExit("Backup confirmation and explicit department move approval required")
    if input("Type the exact username to confirm: ") != user:
        raise SystemExit("Cancelled")
    # Run only with backend stopped; preserve passwords, other accounts and historical records.
    guard = f"tenant_id=1 AND id={uid} AND username={lit(user)} AND deleted=0 AND status=0 AND COALESCE(dept_id,0)={old}"
    sql = f"""START TRANSACTION;
    UPDATE system_users SET dept_id={target} WHERE {guard};
    INSERT INTO system_user_role(user_id,role_id,tenant_id,creator)
    SELECT u.id,{rid},1,'seed-demo-repair' FROM system_users u
    WHERE u.tenant_id=1 AND u.id={uid} AND u.deleted=0 AND u.status=0 AND u.dept_id={target}
    AND NOT EXISTS(SELECT 1 FROM system_user_role ur WHERE ur.tenant_id=1 AND ur.user_id=u.id AND ur.role_id={rid} AND ur.deleted=0);
    COMMIT;"""
    query(sql)
    print("Repair executed; restart backend, audit permissions and verify task ownership manually.")

if __name__ == "__main__":
    main()
