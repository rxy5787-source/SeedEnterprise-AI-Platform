"""Read-only staffing preflight; never creates or changes users."""
import argparse
import os
import subprocess

REQUIRED = {
    "seed_rd_operator": ("variety:write", "variety:activate"),
    "seed_production_operator": ("plan:write", "plan:submit", "harvest:complete"),
    "seed_production_reviewer": ("plan:review", "site:write"),
    "seed_processing_operator": ("processing:complete",),
    "seed_quality_operator": ("report:submit", "exception:handle"),
    "seed_quality_reviewer": ("report:review", "standard:write", "standard:activate", "exception:decide"),
    "seed_warehouse_operator": ("receipt:confirm", "inventory:read"),
    "seed_warehouse_manager": ("warehouse:write",),
    "seed_business_dispatcher": ("task:assign",),
}

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--tenant", type=int, required=True)
    args = parser.parse_args()
    host = os.getenv("SEED_MYSQL_HOST", "127.0.0.1")
    port = os.getenv("SEED_MYSQL_PORT", "43306")
    db = os.getenv("SEED_MYSQL_DATABASE", "seed_d0")
    if host != "127.0.0.1" or port != "43306" or db not in ("seed_d0", "seed_b0_dev") or args.tenant <= 0:
        raise SystemExit("Refusing non-demo database or invalid tenant")
    sql = f"""SELECT r.code,u.username,d.name,m.permission
    FROM system_users u
    JOIN system_dept d ON d.id=u.dept_id AND d.tenant_id=u.tenant_id AND d.deleted=0 AND d.status=0
    JOIN system_tenant t ON t.id=u.tenant_id AND t.deleted=0 AND t.status=0
    JOIN system_user_role ur ON ur.user_id=u.id AND ur.tenant_id=u.tenant_id AND ur.deleted=0
    JOIN system_role r ON r.id=ur.role_id AND r.tenant_id=u.tenant_id AND r.deleted=0 AND r.status=0
    LEFT JOIN system_role_menu rm ON rm.role_id=r.id AND rm.tenant_id=u.tenant_id AND rm.deleted=0
    LEFT JOIN system_menu m ON m.id=rm.menu_id AND m.deleted=0 AND m.status=0
    WHERE u.tenant_id={args.tenant} AND u.deleted=0 AND u.status=0
    AND r.code LIKE 'seed_%' ORDER BY r.code,u.username"""
    output = subprocess.check_output([os.getenv("SEED_MYSQL_BIN","mysql"), "--no-defaults",
        "--protocol=TCP","-h",host,"-P",port,"-u",os.getenv("SEED_MYSQL_USER","root"),
        "--default-character-set=utf8mb4","--batch","--skip-column-names",db,"-e",sql],
        env=dict(os.environ,MYSQL_PWD=os.getenv("SEED_MYSQL_PASSWORD",""))).decode("utf-8")
    staff = {}
    for line in output.splitlines():
        role, user, dept, permission = line.split("\t")
        staff.setdefault(role, {}).setdefault((user, dept), set()).add(permission)
    gaps = 0
    for role, actions in REQUIRED.items():
        required = {"seed:"+action for action in actions}
        candidates = staff.get(role, {})
        ready = [key for key, permissions in candidates.items() if required <= permissions]
        print(role, "READY" if ready else "MISSING", ready)
        for key, permissions in candidates.items():
            if required - permissions:
                print("  incomplete:", key, sorted(required - permissions))
        gaps += not bool(ready)
    print("Missing staffing roles:", gaps)
    print("Static role-menu audit only; actual login and backend authorization still require testing.")
    return int(bool(gaps))

if __name__ == "__main__":
    raise SystemExit(main())
