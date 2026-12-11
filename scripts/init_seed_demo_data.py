"""Preview synthetic starter owners; apply only to backed-up local demo database."""
import argparse
import os
import subprocess
from pathlib import Path
from init_seed_demo_staff import STAFF, lit

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--apply", action="store_true")
    p.add_argument("--backup-confirmed", action="store_true")
    args = p.parse_args()
    host,port,db = (os.getenv("SEED_MYSQL_HOST","127.0.0.1"),os.getenv("SEED_MYSQL_PORT","43306"),os.getenv("SEED_MYSQL_DATABASE","seed_d0"))
    if (host,port,db)!=("127.0.0.1","43306","seed_d0"):
        raise SystemExit("Refusing non-demo database")
    cmd = [os.getenv("SEED_MYSQL_BIN","mysql"),"--no-defaults","--protocol=TCP","-h",host,"-P",port,"-u",os.getenv("SEED_MYSQL_USER","root"),"--default-character-set=utf8mb4","--batch","--skip-column-names",db]
    env = dict(os.environ,MYSQL_PWD=os.getenv("SEED_MYSQL_PASSWORD",""))
    def query(sql):
        return subprocess.check_output(cmd,input=sql.encode("utf-8"),env=env).decode("utf-8").strip()
    owners = {"rd":"seed11rd","prod":"seedprod","sup":"seedprodreview","qa":"b0qareview","wh":"b0qawhmanager"}
    values = []
    for key,user in owners.items():
        _,_,dept,role = next(s for s in STAFF if s[0]==user)
        rows = query(f"""SELECT DISTINCT u.id FROM system_users u
        JOIN system_tenant t ON t.id=u.tenant_id AND t.deleted=0 AND t.status=0
        JOIN system_dept d ON d.id=u.dept_id AND d.tenant_id=u.tenant_id AND d.deleted=0 AND d.status=0
        JOIN system_user_role ur ON ur.user_id=u.id AND ur.tenant_id=u.tenant_id AND ur.deleted=0
        JOIN system_role r ON r.id=ur.role_id AND r.tenant_id=u.tenant_id AND r.deleted=0 AND r.status=0
        WHERE u.tenant_id=1 AND u.deleted=0 AND u.status=0 AND u.username={lit(user)} AND d.name={lit(dept)} AND r.code={lit(role)}""").splitlines()
        if len(rows)!=1:
            raise SystemExit("Missing or ambiguous demo owner: "+user)
        values.append(f"@demo_{key}_id={int(rows[0])}")
        print(key,user,dept,role)
    print("Synthetic starter: corn variety, site, draft plan, draft quality standard, warehouse. No approvals or stock.")
    if not args.apply:
        return
    if not args.backup_confirmed:
        raise SystemExit("Stop backend and confirm database backup first")
    sql = (Path(__file__).resolve().parents[1]/"database/business/manual/seed_demo_multirole.sql").read_text(encoding="utf-8")
    print(query("SET "+",".join(values)+";\n"+sql))
    print("Inspect fixture records and configure task routes before starting workflow.")

if __name__ == "__main__":
    main()
