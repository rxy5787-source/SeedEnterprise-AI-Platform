"""Initialize only an empty MySQL schema with synthetic D0 data."""
import getpass
import os
import re
import secrets
import subprocess
import tempfile
from pathlib import Path
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]


def password_hash(password):
    jar = ROOT / "backend/yudao-server/target/yudao-server.jar"
    with tempfile.TemporaryDirectory() as temp, ZipFile(jar) as archive:
        paths = []
        for member in archive.namelist():
            name = Path(member).name
            if member.startswith("BOOT-INF/lib/") and name.startswith(("spring-security-crypto-", "spring-jcl-", "commons-logging-")):
                destination = Path(temp) / name
                destination.write_bytes(archive.read(member))
                paths.append(str(destination))
        if not any("spring-security-crypto-" in path for path in paths):
            raise SystemExit("Build the runnable backend jar before initializing the database.")
        result = subprocess.run(
            ["java", "-cp", os.pathsep.join(paths), str(ROOT / "scripts/SeedBcrypt.java")],
            input=(password + "\n").encode(), stdout=subprocess.PIPE, check=True,
        ).stdout.decode().strip()
    if not re.fullmatch(r"\$2[aby]\$\d{2}\$[./A-Za-z0-9]{53}", result):
        raise SystemExit("Could not generate the administrator password hash.")
    return result


def main():
    database = os.environ.get("SEED_MYSQL_DATABASE", "seed_d0")
    if not re.fullmatch(r"[A-Za-z0-9_]{1,64}", database):
        raise SystemExit("Use a MySQL database name with letters, digits, or underscores.")
    mysql = [
        os.environ.get("SEED_MYSQL_BIN", "mysql"), "--no-defaults", "--protocol=TCP",
        "-h", os.environ.get("SEED_MYSQL_HOST", "127.0.0.1"),
        "-P", os.environ.get("SEED_MYSQL_PORT", "3306"),
        "-u", os.environ.get("SEED_MYSQL_USER", "root"), "-D", database,
        "--default-character-set=utf8mb4", "--batch", "--skip-column-names",
    ]
    env = dict(os.environ, MYSQL_PWD=os.environ.get("SEED_MYSQL_PASSWORD", ""))
    query = b"SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = DATABASE();"
    count = subprocess.run(mysql, env=env, input=query, stdout=subprocess.PIPE, check=True).stdout.strip()
    if count != b"0":
        raise SystemExit("Refusing to initialize a nonempty schema.")
    password = os.getenv("SEED_ADMIN_PASSWORD") or getpass.getpass("Local admin password (8–16 characters): ")
    hashed = password_hash(password)
    files = (
        ROOT / "backend/sql/mysql/ruoyi-vue-pro.sql",
        ROOT / "backend/sql/mysql/quartz.sql",
        ROOT / "database/seed_mysql.sql",
    )
    config = f"SET @seed_admin_hash = '{hashed}', @seed_oauth_secret = '{secrets.token_hex(32)}';\n"
    scripts = "\n".join(path.read_text(encoding="utf-8-sig") for path in files)
    subprocess.run(mysql, env=env, input=(config + scripts).encode(), check=True)
    print(f"Initialized {database}. Sign in as admin using the local password you chose.")


if __name__ == "__main__":
    main()
