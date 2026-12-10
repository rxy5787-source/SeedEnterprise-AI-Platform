"""Local demo cleanup. Preview by default; --apply backs up MySQL first."""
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
    def sql(query):
        subprocess.run([os.getenv("SEED_MYSQL_BIN", "mysql"), *conn,
                        "--default-character-set=utf8mb4", db, "-e", query],
                       env=env, check=True)
    # Exact identifiers from the local preview; unknown accounts remain untouched.
    users = """tenant_id=1 AND deleted=0 AND id<>1 AND username<>'admin' AND
      ((id=260 AND username='channel101791808948462ro') OR
       (id=265 AND username='jackforma153612') OR
       (id=281 AND username='cmsui20261030viewer') OR
       (id=282 AND username='cmsremaining20261030') OR
       (id=240 AND username='hrmteam'))"""
    roles = """tenant_id=1 AND deleted=0 AND code IN
      ('test-dp','channel101791808948462ro','jack_form_audit_153612',
       'cms_ui_viewer_20261030','cms_remaining_writer_20261030',
       'hrm_team_leader','eam_admin_role','eam_employee_role','crm_admin')"""
    # Keep roles that are still assigned to any live account.
    unused = """ AND NOT EXISTS (SELECT 1 FROM system_user_role ur
      JOIN system_users u ON u.id=ur.user_id AND u.deleted=0
      WHERE ur.role_id=system_role.id AND ur.deleted=0)"""
    preview = ("SELECT id,username,nickname,status FROM system_users WHERE "+users+
               "; SELECT id,name,code,status FROM system_role WHERE "+roles+
               "; SELECT id,name,parent_id FROM system_dept WHERE tenant_id=1 AND deleted=0;"
               " SELECT id,name,path FROM system_menu WHERE parent_id=0 AND deleted=0;")
    sql(preview)
    if not args.apply:
        return
    backup = Path.home() / "seed-db-backups"
    backup.mkdir(exist_ok=True)
    target = backup / ("seed_d0_" + datetime.datetime.now().strftime("%Y%m%d_%H%M%S_%f") + ".sql")
    subprocess.run([os.getenv("SEED_MYSQLDUMP_BIN", "mysqldump"), *conn,
                    "--single-transaction", "--no-tablespaces",
                    "--result-file="+str(target), db], env=env, check=True)
    if target.stat().st_size == 0:
        raise SystemExit("Empty backup")
    with target.open("rb") as f:
        f.seek(max(0, target.stat().st_size-4096))
        if b"Dump completed" not in f.read():
            raise SystemExit("Incomplete backup")
    print("Backup:", target, flush=True)
    sql("START TRANSACTION; UPDATE system_users SET status=1,deleted=1 WHERE "+users+
        "; SELECT ROW_COUNT() AS users_cleaned;"
        " UPDATE system_role SET status=1 WHERE "+roles+unused+
        "; SELECT ROW_COUNT() AS unused_roles_disabled;"
        " COMMIT; SELECT id,username,status FROM system_users WHERE tenant_id=1 AND deleted=0;")
    print("Unknown users, departments, menu permissions and audit logs retained.")

if __name__ == "__main__":
    main()
