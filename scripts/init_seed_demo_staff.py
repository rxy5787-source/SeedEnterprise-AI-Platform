"""Create missing demo staff only, on local seed_d0, tenant 1.
Stop backend and back up database before --apply. Existing accounts are never changed.
"""
import argparse
import getpass
import os
import subprocess
from bootstrap_db import password_hash

STAFF = [
    ("seed11rd", "研发人员", "研发育种部", "seed_rd_operator"),
    ("seedprod", "生产人员", "生产管理部", "seed_production_operator"),
    ("seedprodreview", "生产主管", "生产管理部", "seed_production_reviewer"),
    ("b0qaprocess", "加工人员", "加工管理部", "seed_processing_operator"),
    ("b0qaquality", "质检人员", "质量检测部", "seed_quality_operator"),
    ("b0qareview", "质检主管", "质量检测部", "seed_quality_reviewer"),
    ("b0qawarehouse", "仓储人员", "仓储管理部", "seed_warehouse_operator"),
    ("b0qawhmanager", "仓储管理员", "仓储管理部", "seed_warehouse_manager"),
    ("b0qadispatch", "业务调度员", "生产管理部", "seed_business_dispatcher"),
]

def lit(value):
    return "CONVERT(0x" + value.encode("utf-8").hex() + " USING utf8mb4)"

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--apply", action="store_true")
    p.add_argument("--backup-confirmed", action="store_true")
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
    if query("SELECT COUNT(*) FROM system_tenant WHERE id=1 AND deleted=0 AND status=0;") != "1":
        raise SystemExit("Demo tenant unavailable")
    pending = []
    blocked = False
    for user,nick,dept,role in STAFF:
        if query(f"SELECT COUNT(*) FROM system_users WHERE tenant_id=1 AND username={lit(user)};") != "0":
            rows = query(f"SELECT u.id,u.status,u.deleted+0,COALESCE(d.name,'MISSING'),COALESCE(d.status,-1),COALESCE(d.deleted+0,1) FROM system_users u LEFT JOIN system_dept d ON d.id=u.dept_id AND d.tenant_id=u.tenant_id WHERE u.tenant_id=1 AND u.username={lit(user)};").splitlines()
            if len(rows) != 1:
                blocked = True
                print(user,"BLOCKED: ambiguous existing account")
                continue
            uid,status,deleted,actual,ds,dd = rows[0].split("\t")
            roles = query(f"SELECT r.code FROM system_user_role ur JOIN system_role r ON r.id=ur.role_id AND r.tenant_id=ur.tenant_id WHERE ur.tenant_id=1 AND ur.user_id={int(uid)} AND ur.deleted=0 AND r.deleted=0 AND r.status=0;").splitlines()
            problems = []
            if status != "0" or deleted != "0": problems.append("account disabled/deleted")
            if actual != dept or ds != "0" or dd != "0": problems.append("department: "+actual+"; expected "+dept)
            if role not in roles: problems.append("missing role: "+role)
            if problems: blocked = True
            print(user, "NEEDS REVIEW" if problems else "READY", problems, "active roles:", roles)
            continue
        d = query(f"SELECT id FROM system_dept WHERE tenant_id=1 AND deleted=0 AND status=0 AND name={lit(dept)};").splitlines()
        r = query(f"SELECT id FROM system_role WHERE tenant_id=1 AND deleted=0 AND status=0 AND code={lit(role)};").splitlines()
        if len(d)!=1 or len(r)!=1:
            blocked = True
            print(user,"BLOCKED: missing or ambiguous department/role",dept,role)
            continue
        pending.append((user,nick,int(d[0]),int(r[0])))
        print(user,"READY",dept,role)
    if blocked:
        raise SystemExit("Resolve existing account or department/role problems before continuing; no writes made")
    if not args.apply or not pending:
        return
    if not args.backup_confirmed:
        raise SystemExit("Stop backend, back up database, then pass --backup-confirmed")
    sql = ["START TRANSACTION"]
    for user,nick,d,r in pending:
        pw = getpass.getpass("New password for "+user+": ")
        if not 8 <= len(pw) <= 16:
            raise SystemExit("Password must be 8–16 characters; no writes made")
        hashed = password_hash(pw)
        sql.append(f"INSERT INTO system_users(username,password,nickname,dept_id,status,tenant_id,creator) SELECT {lit(user)},{lit(hashed)},{lit(nick)},{d},0,1,'seed-demo-staff' WHERE NOT EXISTS(SELECT 1 FROM system_users WHERE tenant_id=1 AND username={lit(user)})")
        sql.append("SET @new_user=IF(ROW_COUNT()=1,LAST_INSERT_ID(),NULL)")
        sql.append(f"INSERT INTO system_user_role(user_id,role_id,tenant_id,creator) SELECT @new_user,{r},1,'seed-demo-staff' WHERE @new_user IS NOT NULL")
    sql.append("COMMIT")
    query(";\n".join(sql)+";")
    print("Initialization executed. Restart backend and run check_seed_demo_roles.py --tenant 1.")

if __name__ == "__main__":
    main()
