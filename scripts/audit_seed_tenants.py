"""Read-only tenant audit. Requires explicit existing database and port."""
import argparse
import os
import re
import subprocess

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--database", required=True)
    p.add_argument("--port", required=True, type=int)
    a = p.parse_args()
    if not re.fullmatch(r"seed_[A-Za-z0-9_]+", a.database) or not 1 <= a.port <= 65535:
        p.error("Explicit seed database and valid port required")
    cmd = [os.getenv("SEED_MYSQL_BIN", "mysql"), "--no-defaults", "--protocol=TCP",
           "-h", os.getenv("SEED_MYSQL_HOST", "127.0.0.1"), "-P", str(a.port),
           "-u", os.getenv("SEED_MYSQL_USER", "root"), "-D", a.database,
           "--default-character-set=utf8mb4", "--batch"]
    env = dict(os.environ, MYSQL_PWD=os.getenv("SEED_MYSQL_PASSWORD", ""))
    def query(sql, headers=True):
        args = cmd if headers else cmd + ["--skip-column-names"]
        return subprocess.run(args, input=("START TRANSACTION READ ONLY;\n" + sql + "\nROLLBACK;").encode("utf-8"),
                              env=env, stdout=subprocess.PIPE, check=True).stdout.decode("utf-8")
    print(query("SELECT DATABASE() AS db, @@port AS port; SELECT id,name,status,package_id,contact_user_id FROM system_tenant WHERE deleted=0;"))
    print(query("SELECT version,checksum,status FROM seed_schema_migration ORDER BY version;"))
    tables = query("SELECT table_name FROM information_schema.columns WHERE table_schema=DATABASE() AND column_name='tenant_id' ORDER BY table_name;", False).splitlines()
    for table in tables:
        if not re.fullmatch(r"[A-Za-z0-9_]+", table):
            raise SystemExit("Unexpected table identifier; manual review required")
        print(query(f"SELECT '{table}' AS table_name,tenant_id,COUNT(*) AS row_count FROM `{table}` GROUP BY tenant_id;"))
    print(query("SELECT a.id AS source_id,a.tenant_id AS source_tenant,b.id AS target_id,b.tenant_id AS target_tenant FROM system_users a JOIN system_users b ON a.username=b.username AND a.tenant_id<b.tenant_id WHERE a.deleted=0 AND b.deleted=0;"))
    print("Read-only inventory complete; not a migration or acceptance result.")

if __name__ == "__main__":
    main()
