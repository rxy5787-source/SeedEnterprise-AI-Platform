"""Disable known demo accounts only; default is read-only preview."""
import argparse
import os
import subprocess

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    host = os.getenv("SEED_MYSQL_HOST", "127.0.0.1")
    port = os.getenv("SEED_MYSQL_PORT", "43306")
    database = os.getenv("SEED_MYSQL_DATABASE", "seed_d0")
    if (host, port, database) != ("127.0.0.1", "43306", "seed_d0"):
        raise SystemExit("Refusing non-demo database")
    where = """tenant_id=1 AND deleted=0 AND id<>1 AND username<>'admin'
      AND (username IN ('yudao','yuanma','test','admin123','test01')
      OR username REGEXP '^d0final[0-9]+$'
      OR username REGEXP '^seedauth[0-9]+$')"""
    query = "SELECT id,username,nickname,status FROM system_users WHERE " + where
    sql = query + ";"
    if args.apply:
        sql = ("START TRANSACTION; " + sql +
               "UPDATE system_users SET status=1 WHERE " + where +
               "; SELECT ROW_COUNT() AS changed; COMMIT; " + query + ";")
    subprocess.run([os.getenv("SEED_MYSQL_BIN","mysql"),"--no-defaults",
        "--protocol=TCP","-h",host,"-P",port,"-u",
        os.getenv("SEED_MYSQL_USER","root"),"-D",database,
        "--default-character-set=utf8mb4","-e",sql],
        env=dict(os.environ,MYSQL_PWD=os.getenv("SEED_MYSQL_PASSWORD","")),check=True)

if __name__ == "__main__":
    main()
