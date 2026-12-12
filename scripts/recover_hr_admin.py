"""Offline recovery for the local HR demo only.

Install dependencies: python -m pip install pymysql bcrypt
Run with backend stopped and database backed up:
  python scripts/recover_hr_admin.py --port MYSQL_PORT --db-user MYSQL_USER
Add --apply only after reviewing the read-only result.
No credentials are stored or passed on the command line.
"""
import argparse
import getpass
import sys

def main():
    import bcrypt
    import pymysql
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--db-user", required=True)
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    conn = pymysql.connect(host="127.0.0.1", port=args.port,
                           user=args.db_user, password=getpass.getpass("MySQL password: "),
                           database="seed_hr_demo", autocommit=False,
                           connect_timeout=5, read_timeout=10, write_timeout=10)
    try:
        with conn.cursor() as cur:
            cur.execute("SELECT DATABASE()")
            if cur.fetchone()[0] != "seed_hr_demo":
                raise RuntimeError("Unexpected database")
            cur.execute("""SELECT id, password FROM system_users
                WHERE username=%s AND tenant_id=1 AND deleted=0 AND status=0
                """ + (" FOR UPDATE" if args.apply else ""), ("admin",))
            rows = cur.fetchall()
            if len(rows) != 1:
                raise RuntimeError("Expected exactly one enabled admin")
            uid, old_hash = rows[0]
            cur.execute("""SELECT COUNT(*) FROM system_user_role ur
                JOIN system_role r ON r.id=ur.role_id AND r.tenant_id=ur.tenant_id
                WHERE ur.user_id=%s AND ur.tenant_id=1 AND ur.deleted=0
                AND r.deleted=0 AND r.status=0 AND r.code='super_admin'""", (uid,))
            if cur.fetchone()[0] < 1:
                raise RuntimeError("Account is not an enabled super administrator")
            print("Verified: seed_hr_demo / tenant 1 / admin / super_admin")
            if not args.apply:
                print("Read-only check; no changes. Back up database and stop backend before --apply.")
                return
            if input("Confirm backup completed and backend stopped; type RECOVER: ") != "RECOVER":
                raise RuntimeError("Cancelled")
            password = getpass.getpass("New temporary password: ")
            if password != getpass.getpass("Repeat temporary password: "):
                raise RuntimeError("Passwords differ")
            raw = password.encode("utf-8")
            if not 12 <= len(raw) <= 72:
                raise RuntimeError("Password must be 12–72 UTF-8 bytes")
            if bcrypt.checkpw(raw, old_hash.removeprefix("{initial}").encode("ascii")):
                raise RuntimeError("Choose a different password")
            new_hash = "{initial}" + bcrypt.hashpw(raw, bcrypt.gensalt(rounds=10)).decode("ascii")
            cur.execute("""UPDATE system_users SET password=%s
                WHERE id=%s AND tenant_id=1 AND username='admin'
                AND deleted=0 AND status=0 AND BINARY password=BINARY %s""",
                        (new_hash, uid, old_hash))
            if cur.rowcount != 1:
                raise RuntimeError("Unexpected update count")
            conn.commit()
            print("Password recovered. Restart existing services without changing ports.")
            print("Sign in with the temporary password and complete mandatory password change.")
            print("Existing sessions are not revoked by this tool; use the existing session revocation procedure before resuming shared access.")
    finally:
        conn.rollback()
        conn.close()

if __name__ == "__main__":
    try:
        main()
    except RuntimeError as exc:
        print("Recovery stopped:", str(exc), file=sys.stderr)
        sys.exit(1)
    except Exception as exc:
        print("Recovery stopped:", type(exc).__name__, file=sys.stderr)
        sys.exit(1)
