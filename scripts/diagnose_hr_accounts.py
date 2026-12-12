"""Read-only account inventory for local demo databases; never prints password hashes."""
import argparse
import getpass
import json

def main():
    import pymysql
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--port", type=int, default=43306)
    p.add_argument("--db-user", default="root")
    p.add_argument("--database", choices=["seed_hr_demo", "seed_b0_dev"], default="seed_hr_demo")
    p.add_argument("accounts", nargs="*", default=["admin", "b0demo", "b0qaprod", "b0qadispatch", "seedprod", "seed11rd", "seedprodreview", "b0qaprocess"])
    args = p.parse_args()
    conn = pymysql.connect(host="127.0.0.1", port=args.port, user=args.db_user,
                           password=getpass.getpass("MySQL password: "),
                           database=args.database, autocommit=False,
                           cursorclass=pymysql.cursors.DictCursor,
                           connect_timeout=5, read_timeout=10)
    try:
        with conn.cursor() as cur:
            cur.execute("START TRANSACTION READ ONLY")
            print("Database:", args.database)
            for account in args.accounts:
                cur.execute("""SELECT id, username, tenant_id, status, CAST(deleted AS UNSIGNED) AS deleted, dept_id,
                    CASE WHEN password LIKE %s THEN 1 ELSE 0 END AS initial_password
                    FROM system_users WHERE username=%s""", ("{initial}%", account))
                users = cur.fetchall()
                if not users:
                    print(json.dumps({"username": account, "result": "not_found"}))
                    continue
                for user in users:
                    cur.execute("""SELECT r.code, r.status FROM system_user_role ur
                        JOIN system_role r ON r.id=ur.role_id AND r.tenant_id=ur.tenant_id
                        WHERE ur.user_id=%s AND ur.tenant_id=%s
                        AND ur.deleted=0 AND r.deleted=0""", (user["id"], user["tenant_id"]))
                    user["roles"] = cur.fetchall()
                    user["result"] = ("deleted" if user["deleted"] else
                                      "disabled" if user["status"] != 0 else
                                      "different_tenant" if user["tenant_id"] != 1 else
                                      "eligible_for_password_check")
                    print(json.dumps(user, ensure_ascii=False, default=str))
    finally:
        conn.rollback()
        conn.close()

if __name__ == "__main__":
    main()
