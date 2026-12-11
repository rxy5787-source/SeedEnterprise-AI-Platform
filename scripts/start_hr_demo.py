"""Start a loopback-only, independently bootstrapped HR demonstration."""
import argparse
import hashlib
import json
import os
import secrets
import shutil
import subprocess
import sys
import time
from pathlib import Path
from zipfile import BadZipFile, ZipFile
from urllib.request import ProxyHandler, Request, build_opener

from bootstrap_db import password_hash
from seed_hr_demo import ROLES, SCHEMA, sql
from start_seed_platform import ROOT, reachable


DEMO_PASSWORD = "SeedDemo!2026"
RUNTIME = ROOT / "runtime"
JAR = ROOT / "backend/yudao-server/target/yudao-server.jar"
LOCK = ROOT / "frontend/pnpm-lock.yaml"
INSTALLED_LOCK = ROOT / "frontend/node_modules/.pnpm/lock.yaml"


def command(*args, cwd=ROOT, text_input=None):
    if os.name == "nt" and str(args[0]).lower().endswith(".cmd"):
        args = ("cmd.exe", "/d", "/c", *args)
    subprocess.run(args, cwd=cwd, input=text_input, check=True)


def configure_environment():
    os.environ.update(SEED_MYSQL_HOST="127.0.0.1", SEED_MYSQL_PORT="43306",
                      SEED_MYSQL_DATABASE=SCHEMA, SEED_REDIS_PORT="46379",
                      SEED_SERVER_PORT="48180", SEED_REDIS_DATABASE="11" if SCHEMA == "seed_hr_demo" else "12",
                      SEED_LOCAL_STORAGE="0")
    if os.getenv("SEED_NODE_BIN"):
        os.environ["PATH"] = str(Path(os.environ["SEED_NODE_BIN"]).parent) + os.pathsep + os.environ["PATH"]


def configure_console():
    # Redirected Windows output may use cp1252 rather than a Unicode console.
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(errors="backslashreplace")


def check_environment():
    """Read-only preflight; report all missing basic tools and ports together."""
    problems = []
    if sys.version_info < (3, 10):
        problems.append("Python 需要 3.10 或以上版本。")
    for name, executable in (
        ("Git", "git"),
        ("MySQL 客户端", os.getenv("SEED_MYSQL_BIN", "mysql")),
        ("Node.js", os.getenv("SEED_NODE_BIN", "node")),
    ):
        if not shutil.which(executable):
            problems.append(f"未找到 {name}：{executable}，请检查 PATH 或本地配置。")
    occupied = [str(port) for port in (48180, 48181, 48182, 45173) if reachable(port)]
    if occupied:
        problems.append("应用端口已占用：" + ", ".join(occupied) + "。请先关闭旧应用，不要直接结束未知进程。")
    for name, port in (("MySQL", 43306), ("Redis", 46379), ("Ollama 对话模型", 11434), ("Ollama 向量模型", 48134)):
        if not reachable(port):
            problems.append(f"{name} 端口 {port} 不可访问，请启动对应本地服务。")
    if problems:
        raise SystemExit("启动前检查未通过：\n- " + "\n- ".join(problems))
    print("基础工具及端口检查通过；服务认证、模型及构建依赖将在后续步骤验证。", flush=True)


def prepare_artifacts():
    # Fingerprint actual backend inputs, including local edits, rather than the entire commit.
    stamp = RUNTIME / "hr-demo-build.sha"
    digest = hashlib.sha256()
    tracked = subprocess.check_output(["git", "ls-files", "-z", "--", "backend"], cwd=ROOT)
    for name in sorted(tracked.split(b"\0")):
        if not name:
            continue
        relative = os.fsdecode(name)
        source = ROOT / relative
        digest.update(name + b"\0")
        if source.is_file():
            digest.update(hashlib.sha256(source.read_bytes()).digest())
        else:
            digest.update(b"missing")
    # Include new, non-ignored backend files as well.
    untracked = subprocess.check_output(["git", "ls-files", "--others", "--exclude-standard", "-z", "--", "backend"], cwd=ROOT)
    for name in sorted(untracked.split(b"\0")):
        if name:
            source = ROOT / os.fsdecode(name)
            if source.is_file():
                digest.update(name + b"\0" + hashlib.sha256(source.read_bytes()).digest())
    expected = "backend-v2:" + digest.hexdigest()
    # Reuse a build only when its inputs match and the HR route fix is present.
    valid = False
    if JAR.is_file():
        try:
            with ZipFile(JAR) as build:
                valid = b"DataPermissionUtils" in build.read("BOOT-INF/classes/cn/iocoder/yudao/server/seed/SeedAccess.class")
        except (OSError, KeyError, BadZipFile):
            print("Existing backend JAR is invalid; rebuilding it.", flush=True)
    if not valid or not stamp.is_file() or stamp.read_text(encoding="ascii") != expected:
        maven = os.getenv("SEED_MAVEN_BIN") or shutil.which("mvn.cmd") or shutil.which("mvn")
        if not maven:
            raise SystemExit("需要重新构建后端，但未找到 Maven。请在 runtime/windows-local.cmd 设置 SEED_MAVEN_BIN 为 mvn.cmd 的完整路径。")
        flags = []
        if os.getenv("SEED_MAVEN_REPO"):
            flags.append("-Dmaven.repo.local=" + os.environ["SEED_MAVEN_REPO"])
        if os.getenv("SEED_MAVEN_OFFLINE") == "1":
            flags.append("-o")
        command(maven, "-B", "-ntp", *flags, "-f", "backend/pom.xml",
                "-pl", "yudao-server", "-am", "-Dmaven.test.skip=true", "package")
        stamp.write_text(expected, encoding="ascii")
    else:
        print("Java 后端源码未变化，复用已有构建产物。", flush=True)
    if (not INSTALLED_LOCK.is_file()
            or INSTALLED_LOCK.read_text(encoding="utf-8") != LOCK.read_text(encoding="utf-8")):
        corepack = shutil.which("corepack.cmd") or shutil.which("corepack")
        if not corepack:
            raise SystemExit("需要安装前端依赖，但未找到 Corepack。请检查 Node.js 与 Corepack 安装。")
        command(corepack, "pnpm", "install", "--frozen-lockfile", cwd=ROOT / "frontend")
    else:
        print("前端依赖锁文件未变化，跳过依赖安装。", flush=True)


def backup_database(backup, reason):
    """Publish a complete dump before changing the isolated demo schema."""
    dump = os.getenv("SEED_MYSQLDUMP_BIN") or shutil.which("mysqldump")
    if not dump:
        raise SystemExit(f"mysqldump is required before {reason}.")
    RUNTIME.mkdir(exist_ok=True)
    temporary = backup.with_suffix(".sql.tmp")
    subprocess.run([dump, "--no-defaults", "--protocol=TCP", "-h", "127.0.0.1", "-P", "43306",
                    "-u", os.getenv("SEED_MYSQL_USER", "root"), "--single-transaction", "--no-tablespaces",
                    "--set-gtid-purged=OFF", f"--result-file={temporary}", SCHEMA],
                   env=dict(os.environ, MYSQL_PWD=os.getenv("SEED_MYSQL_PASSWORD", "")), check=True)
    if not temporary.is_file() or not temporary.stat().st_size:
        raise SystemExit(f"Database backup is empty; stopped before {reason}.")
    temporary.replace(backup)
    print(f"数据库备份：{backup}", flush=True)


def upgrade_existing_database():
    """Back up only a verified isolated demo schema before pending migrations."""
    if sql("SELECT DATABASE(),@@port") != [f"{SCHEMA}\t43306"]:
        raise SystemExit("Unexpected database; migration stopped.")
    if any(reachable(port) for port in (48180, 48181, 48182, 45173)):
        raise SystemExit("Stop the application before database migration.")
    cmd = [sys.executable, "-B", "scripts/migrate_seed_business.py"]
    # Read-only plan validates checksums and incomplete history before backup.
    plan = subprocess.check_output(cmd, cwd=ROOT, text=True, encoding="utf-8")
    if not any(" PENDING " in line for line in plan.splitlines()):
        command(*cmd, "--require-current")
        return
    backup_database(RUNTIME / f"{SCHEMA}-before-migration-{time.time_ns()}.sql", "upgrading the demo database")
    command(*cmd, "--apply", text_input=(SCHEMA + "\n").encode())
    command(*cmd, "--require-current")


def prepare_database():
    # The admin connection never selects a development or production schema.
    mysql = [os.getenv("SEED_MYSQL_BIN", "mysql"), "--no-defaults", "--protocol=TCP",
             "-h", "127.0.0.1", "-P", "43306", "-u", os.getenv("SEED_MYSQL_USER", "root")]
    subprocess.run(mysql, input=f"CREATE DATABASE IF NOT EXISTS {SCHEMA} CHARACTER SET utf8mb4;".encode(),
                   env=dict(os.environ, MYSQL_PWD=os.getenv("SEED_MYSQL_PASSWORD", "")), check=True)
    count = sql("SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=DATABASE()")
    if count == ["0"]:
        os.environ["SEED_ADMIN_PASSWORD"] = secrets.token_urlsafe(12)
        command(sys.executable, "-B", "scripts/bootstrap_db.py")
        os.environ.pop("SEED_ADMIN_PASSWORD")
        command(sys.executable, "-B", "scripts/migrate_seed_business.py", "--apply",
                text_input=(SCHEMA + "\n").encode())
        sql("CREATE TABLE seed_hr_demo_install (id INT PRIMARY KEY, phase VARCHAR(12) NOT NULL);"
            "INSERT INTO seed_hr_demo_install VALUES (1,'preparing');")
    elif sql("SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=DATABASE() "
             "AND table_name='seed_hr_demo_install'") != ["1"]:
        raise SystemExit(f"数据库 {SCHEMA} 已存在，但缺少演示环境归属标记。已保留全部数据；请联系维护者检查初始化记录，不要直接删除数据库。")
    # The application launcher checks the migration ledger before starting any service.
    phase = sql("SELECT phase FROM seed_hr_demo_install WHERE id=1")
    if phase not in (["preparing"], ["ready"]):
        raise SystemExit("Unexpected HR schema marker; no fixture changes made.")
    upgrade_existing_database()
    return phase == ["preparing"]


def prepare_staff():
    code = (ROOT / "database/business/manual/seed_role_init.sql").read_text(encoding="utf-8-sig")
    sql("SET @seed_tenant_id=1;\n" + code)
    staff = dict(ROLES, knowledge=("hrknowledge", "seed_knowledge_admin"))
    hashed = password_hash(DEMO_PASSWORD)
    sql("INSERT INTO system_dept(name,parent_id,sort,status,tenant_id,creator) "
        "SELECT '模拟质量检测部',103,10,0,1,'seed-hr-demo' WHERE NOT EXISTS "
        "(SELECT 1 FROM system_dept WHERE tenant_id=1 AND name='模拟质量检测部');")
    qa = int(sql("SELECT id FROM system_dept WHERE tenant_id=1 AND name='模拟质量检测部' AND creator='seed-hr-demo'")[0])
    for alias, (name, code) in staff.items():
        dept = qa if alias in ("qa", "tester") else 103
        sql(f"INSERT INTO system_users(username,password,nickname,dept_id,status,tenant_id,creator) "
            f"SELECT '{name}','{hashed}','{name}',{dept},0,1,'seed-hr-demo' WHERE NOT EXISTS "
            f"(SELECT 1 FROM system_users WHERE tenant_id=1 AND username='{name}');")
        if alias == "viewer":
            viewer = sql("SELECT id FROM system_users WHERE tenant_id=1 AND username='b0demo' AND creator='seed-hr-demo'")[0]
            sql(f"SET @seed_tenant_id=1,@seed_demo_user_id={int(viewer)};\n" +
                (ROOT / "database/business/manual/seed_demo_viewer.sql").read_text(encoding="utf-8-sig"))
            continue
        sql(f"INSERT INTO system_user_role(user_id,role_id,tenant_id,creator) "
            f"SELECT u.id,r.id,1,'seed-hr-demo' FROM system_users u JOIN system_role r "
            f"ON r.tenant_id=u.tenant_id AND r.code='{code}' AND r.deleted=0 AND r.status=0 "
            f"WHERE u.tenant_id=1 AND u.username='{name}' AND u.creator='seed-hr-demo' AND u.dept_id={dept} "
            "AND NOT EXISTS (SELECT 1 FROM system_user_role x WHERE x.tenant_id=1 AND x.user_id=u.id "
            "AND x.role_id=r.id AND x.deleted=0);")


def configure_registration():
    if SCHEMA != "seed_hr_demo":
        return
    if sql("SELECT DATABASE(),@@port") != ["seed_hr_demo\t43306"]:
        raise SystemExit("Unexpected database; registration configuration stopped.")
    predicate = "config_key='system.user.register-enabled' AND deleted=b'0'"
    # Include the id so an empty value is distinguishable from an absent row.
    read = f"SELECT id,value FROM infra_config WHERE {predicate} ORDER BY id"
    rows = sql(read)
    if len(rows) > 1:
        raise SystemExit(f"Found {len(rows)} active registration configurations; no rows changed.")
    if rows:
        value = rows[0].partition("\t")[2]
        if value not in ("true", "false"):
            raise SystemExit("Invalid registration configuration; no rows changed.")
        print(f"保留现有普通用户注册设置：{value}", flush=True)
        return
    backup_database(RUNTIME / f"{SCHEMA}-before-registration-{time.time_ns()}.sql", "adding the registration default")
    sql(f"""
SET @registration_lock=GET_LOCK('seed-hr-demo:registration-config',5);
INSERT INTO infra_config(category,type,name,config_key,value,visible,remark,creator)
SELECT 'system',1,'普通用户自主注册','system.user.register-enabled','true',b'0',
       'Local HR demo ordinary account registration','seed-hr-demo'
WHERE DATABASE()='seed_hr_demo' AND @registration_lock=1
  AND NOT EXISTS (SELECT 1 FROM infra_config WHERE {predicate});
DO RELEASE_LOCK('seed-hr-demo:registration-config');
""")
    result = sql(read)
    if len(result) != 1 or result[0].partition("\t")[2] not in ("true", "false"):
        raise SystemExit("HR registration configuration verification failed.")
    print("普通用户注册开关已就绪。", flush=True)


def configure_demo_storage():
    path = str((RUNTIME / "uploads").resolve()).encode().hex().upper()
    domain = "http://127.0.0.1:48180".encode().hex().upper()
    rows = sql("SELECT storage,name,IF(JSON_VALID(config),HEX(JSON_UNQUOTE(JSON_EXTRACT(config,'$.basePath'))),''),"
               "IF(JSON_VALID(config),HEX(JSON_UNQUOTE(JSON_EXTRACT(config,'$.domain'))),'') "
               "FROM infra_file_config WHERE deleted=b'0' AND master=b'1'")
    if rows == [f"10\tSeed demo local storage\t{path}\t{domain}"]:
        return
    backup_database(RUNTIME / f"{SCHEMA}-before-storage-{time.time_ns()}.sql", "configuring local demo storage")
    command(sys.executable, "-B", "scripts/start_backend.py", "--configure-storage-only")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--extend', action='store_true', help='Back up and add missing isolated demo scenarios')
    parser.add_argument('--check', action='store_true', help='Read-only basic tool and port checks; do not start or initialize')
    args = parser.parse_args()
    configure_environment()
    check_environment()
    if args.check:
        return
    RUNTIME.mkdir(exist_ok=True)
    print("[1/4] 检查并准备应用构建产物，首次构建可能需要较长时间。", flush=True)
    prepare_artifacts()
    print(f"[2/4] 检查独立演示数据库 {SCHEMA}。", flush=True)
    preparing = prepare_database()
    backup = RUNTIME / f"{SCHEMA}-before-fixtures.sql"
    if args.extend and not preparing:
        backup = RUNTIME / f"{SCHEMA}-before-extension-{time.time_ns()}.sql"
    if preparing or args.extend:
        if not backup.is_file() or not backup.stat().st_size:
            backup_database(backup, "preparing HR demo fixtures")
        if preparing:
            prepare_staff()
    # Configure storage only for a verified isolated HR schema, never the development database.
    if sql("SELECT DATABASE(),@@port") != [f"{SCHEMA}\t43306"]:
        raise SystemExit("Unexpected database; storage configuration stopped.")
    configure_registration()
    configure_demo_storage()
    print("[3/4] 检查运行环境并启动应用。", flush=True)
    cmd = [sys.executable, "-B", "scripts/start_seed_platform.py"]
    if not preparing and not args.extend:
        print("[4/4] 演示数据已初始化，保留现有数据并启动服务。", flush=True)
        command(*cmd)
        return
    process = subprocess.Popen(cmd, cwd=ROOT)
    try:
        deadline = time.monotonic() + 180
        last_error = "Waiting for application ports"
        while True:
            if process.poll() is not None or time.monotonic() >= deadline:
                raise RuntimeError(f"Demo application failed to start: {last_error}; inspect runtime/launcher-*.log")
            if all(reachable(port) for port in (48180, 48181, 48182, 45173)):
                try:
                    opener = build_opener(ProxyHandler({}))
                    login = Request("http://127.0.0.1:48180/admin-api/system/auth/login",
                                    data=json.dumps({"username": "b0demo", "password": DEMO_PASSWORD}).encode(),
                                    headers={"tenant-id": "1", "Content-Type": "application/json"})
                    with opener.open(login, timeout=5) as response:
                        result = json.load(response)
                    token = (result.get("data") or {}).get("accessToken")
                    if result.get("code") != 0 or not token:
                        raise ValueError("Demo account login not ready")
                    headers = {"tenant-id": "1", "Authorization": "Bearer " + token}
                    with opener.open(Request("http://127.0.0.1:48180/admin-api/system/auth/get-permission-info", headers=headers), timeout=5) as response:
                        permissions = json.load(response)
                    if permissions.get("code") != 0 or "seed_demo_viewer" not in (permissions.get("data") or {}).get("roles", []):
                        raise ValueError("Demo account permissions not ready")
                    with opener.open(Request("http://127.0.0.1:48181/d0-rag-api/libraries", headers=headers), timeout=5) as response:
                        if not isinstance(json.load(response), list):
                            raise ValueError("Knowledge service not ready")
                    with opener.open("http://127.0.0.1:45173/", timeout=5) as response:
                        if response.status != 200:
                            raise ValueError("Frontend not ready")
                    break
                except (OSError, ValueError, TypeError, AttributeError) as exc:
                    last_error = type(exc).__name__ + ": application readiness check failed"
            time.sleep(2)
        print("[4/4] 初始化模拟业务数据与共享知识库，请勿关闭窗口。", flush=True)
        os.environ["SEED_HR_DEMO_PASSWORD"] = DEMO_PASSWORD
        command(sys.executable, "-B", "scripts/seed_hr_demo.py", "--backup", str(backup), * (["--extend"] if args.extend and not preparing else []))
        sql("UPDATE seed_hr_demo_install SET phase='ready' WHERE id=1 AND phase='preparing';")
        print("HR demo ready: http://127.0.0.1:45173/business-assistants", flush=True)
        if process.wait():
            raise RuntimeError("Demo application stopped unexpectedly")
    finally:
        if process.poll() is None:
            if os.name == "nt":
                subprocess.run(["taskkill", "/PID", str(process.pid), "/T", "/F"], check=False)
            else:
                process.terminate()


if __name__ == "__main__":
    configure_console()
    try:
        main()
    except (subprocess.CalledProcessError, OSError, RuntimeError) as exc:
        # Preserve the original traceback; avoid printing environment variables or credentials.
        print("\n启动失败。请保留上方首个错误及下方异常信息。", file=sys.stderr, flush=True)
        if isinstance(exc, subprocess.CalledProcessError):
            print(f"子进程退出码：{exc.returncode}。请检查上方构建或服务输出。", file=sys.stderr)
        elif isinstance(exc, OSError):
            print("请检查工具路径、文件权限和磁盘空间。", file=sys.stderr)
        else:
            print("请检查服务就绪状态、登录权限及本地模型配置。", file=sys.stderr)
        print(f"应用日志目录：{RUNTIME}（若应用已启动，查看 launcher-*.log）。", file=sys.stderr)
        print("不要删除数据库或强制覆盖本地代码；修复原因后重新启动。", file=sys.stderr, flush=True)
        raise
