"""Read-only inventory for the existing isolated seed_d0 database."""
import os
import subprocess

def main():
    host = os.getenv("SEED_MYSQL_HOST", "127.0.0.1")
    port = os.getenv("SEED_MYSQL_PORT", "43306")
    database = os.getenv("SEED_MYSQL_DATABASE", "seed_d0")
    if host != "127.0.0.1" or port != "43306" or database != "seed_d0":
        raise SystemExit("Only the isolated local seed_d0 instance on 43306 is supported.")
    sql = """
SELECT id,username,nickname,dept_id,status FROM system_users
 WHERE tenant_id=1 AND deleted=0 ORDER BY id;
SELECT id,name,parent_id FROM system_dept WHERE tenant_id=1 AND deleted=0 ORDER BY id;
SELECT id,name,code FROM system_role WHERE tenant_id=1 AND deleted=0 ORDER BY id;
SELECT ur.user_id,ur.role_id FROM system_user_role ur
 JOIN system_users u ON u.id=ur.user_id
 WHERE ur.tenant_id=1 AND ur.deleted=0 AND u.deleted=0 ORDER BY ur.user_id;
"""
    subprocess.run([os.getenv("SEED_MYSQL_BIN", "mysql"), "--no-defaults",
        "--protocol=TCP", "-h", host, "-P", port, "-u",
        os.getenv("SEED_MYSQL_USER", "root"), "-D", database,
        "--default-character-set=utf8mb4", "--batch", "-e", sql],
        env=dict(os.environ, MYSQL_PWD=os.getenv("SEED_MYSQL_PASSWORD", "")), check=True)

if __name__ == "__main__":
    main()
