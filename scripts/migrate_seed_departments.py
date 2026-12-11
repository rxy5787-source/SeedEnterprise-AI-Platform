"""U9: migrate known demo department names without deleting accounts or permissions."""
import argparse
import datetime
import os
from pathlib import Path
import subprocess

def main():
    p = argparse.ArgumentParser()
    p.add_argument("--apply", action="store_true")
    args = p.parse_args()
    host, port, db = (os.getenv("SEED_MYSQL_HOST", "127.0.0.1"),
                      os.getenv("SEED_MYSQL_PORT", "43306"),
                      os.getenv("SEED_MYSQL_DATABASE", "seed_d0"))
    if (host, port, db) != ("127.0.0.1", "43306", "seed_d0"):
        raise SystemExit("Refusing non-demo database")
    env = dict(os.environ, MYSQL_PWD=os.getenv("SEED_MYSQL_PASSWORD", ""))
    conn = ["--no-defaults", "--protocol=TCP", "-h", host, "-P", port,
            "-u", os.getenv("SEED_MYSQL_USER", "root")]
    def query(q):
        return subprocess.check_output([os.getenv("SEED_MYSQL_BIN", "mysql"), *conn,
            "--default-character-set=utf8mb4", "--batch", "--skip-column-names", db, "-e", q],
            env=env).decode("utf-8").strip()
    def literal(s):
        return "CONVERT(0x"+s.encode("utf-8").hex()+" USING utf8mb4)"
    rows = [line.split("\t") for line in query("SELECT id,parent_id,name,status FROM system_dept WHERE tenant_id=1 AND deleted=0 ORDER BY id").splitlines()]
    roots = [r for r in rows if r[1]=="0" and r[2] in ("芋道源码","种业企业总部")]
    if len(roots)!=1:
        raise SystemExit("Expected exactly one known demo root; no changes made")
    root = roots[0][0]
    mapping = {"芋道源码":"种业企业总部","深圳总公司":"种业运营中心",
        "长沙分公司":"区域业务中心","研发部门":"研发育种部","市场部门":"市场销售部",
        "测试部门":"质量检测部","财务部门":"财务部","运维部门":"信息技术部",
        "产品部门":"产品与数字化部","支持部门":"综合管理部",
        "某个子部门":"种子生产部","某个子部门2":"生产业务支持组"}
    # Keep hierarchy and IDs: moving departments changes inherited data scopes.
    known = {root}
    for _ in rows:
        known.update(r[0] for r in rows if r[1] in known)
    changes = [(r[0],r[2],mapping[r[2]]) for r in rows if r[0] in known and r[2] in mapping]
    for i,old,new in changes:
        print(i,old,"->",new)
    if not args.apply or not changes:
        return
    folder = Path.home() / "seed-db-backups"
    folder.mkdir(exist_ok=True)
    target = folder / ("u9_"+datetime.datetime.now().strftime("%Y%m%d_%H%M%S_%f")+".sql")
    subprocess.run([os.getenv("SEED_MYSQLDUMP_BIN","mysqldump"),*conn,
        "--single-transaction","--no-tablespaces","--result-file="+str(target),db],env=env,check=True)
    with target.open("rb") as f:
        f.seek(max(0,target.stat().st_size-4096))
        if b"Dump completed" not in f.read():
            raise SystemExit("Incomplete backup")
    print("Backup:",target,flush=True)
    statements = ["START TRANSACTION"]
    for i,old,new in changes:
        statements.append(f"UPDATE system_dept SET name={literal(new)} WHERE tenant_id=1 AND deleted=0 AND id={int(i)} AND BINARY name=BINARY {literal(old)}")
    statements += ["COMMIT","SELECT id,parent_id,name,status FROM system_dept WHERE tenant_id=1 AND deleted=0 ORDER BY id"]
    print(query("; ".join(statements)))
    print("Department names migrated; IDs, hierarchy, users, roles and audit logs retained.")

if __name__ == "__main__":
    main()
