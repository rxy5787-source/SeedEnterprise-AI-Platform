"""Start the existing Spring Boot monolith with loopback-only D0 settings."""
import argparse
import json
import os
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
JAR = ROOT / "backend/yudao-server/target/yudao-server.jar"


def configure_local_storage(runtime, host, port, name, server_port):
    # Only the loopback demo launcher may change the default storage.
    if host not in ("127.0.0.1", "localhost", "::1"):
        raise SystemExit("Local demo storage requires a local MySQL instance.")
    uploads = runtime / "uploads"
    uploads.mkdir(parents=True, exist_ok=True)
    config = json.dumps({
        "@class": "cn.iocoder.yudao.module.infra.framework.file.core.client.local.LocalFileClientConfig",
        "basePath": str(uploads.resolve()),
        "domain": f"http://127.0.0.1:{server_port}",
    }, ensure_ascii=False)
    # Hex encoding avoids SQL quoting issues on Windows paths.
    encoded = config.encode("utf-8").hex()
    sql = f"""
START TRANSACTION;
SET @local_id = (SELECT MIN(id) FROM infra_file_config
 WHERE name='Seed demo local storage' AND storage=10 AND deleted=b'0');
INSERT INTO infra_file_config (name,storage,remark,master,config)
 SELECT 'Seed demo local storage',10,'Local demo uploads',b'0',CONVERT(0x{encoded} USING utf8mb4)
 WHERE @local_id IS NULL;
SET @local_id = COALESCE(@local_id,LAST_INSERT_ID());
UPDATE infra_file_config SET master=b'0' WHERE deleted=b'0' AND master=b'1' AND id<>@local_id;
UPDATE infra_file_config SET master=b'1',config=CONVERT(0x{encoded} USING utf8mb4) WHERE id=@local_id;
COMMIT;
"""
    mysql = [os.environ.get("SEED_MYSQL_BIN", "mysql"), "--no-defaults", "--protocol=TCP",
             "-h", host, "-P", port, "-u", os.environ.get("SEED_MYSQL_USER", "root"),
             "-D", name, "--default-character-set=utf8mb4"]
    subprocess.run(mysql, input=sql.encode("utf-8"),
                   env=dict(os.environ, MYSQL_PWD=os.environ.get("SEED_MYSQL_PASSWORD", "")), check=True)
    verify = subprocess.run(mysql + ["--batch", "--skip-column-names", "-e",
        "SELECT id,storage,name FROM infra_file_config WHERE deleted=b'0' AND master=b'1'"],
        env=dict(os.environ, MYSQL_PWD=os.environ.get("SEED_MYSQL_PASSWORD", "")),
        capture_output=True, text=True, check=True)
    rows = verify.stdout.strip().splitlines()
    if len(rows) != 1 or rows[0].split("\t")[1:] != ["10", "Seed demo local storage"]:
        raise SystemExit("Local storage verification failed; check database configuration.")
    print("Verified master file storage:", rows[0])
    print("Local demo file storage:", uploads)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--configure-storage-only", action="store_true", help="Configure local file storage without restarting Java")
    args = parser.parse_args()
    host = os.environ.get("SEED_MYSQL_HOST", "127.0.0.1")
    port = os.environ.get("SEED_MYSQL_PORT", "3306")
    name = os.environ.get("SEED_MYSQL_DATABASE", "seed_d0")
    datasource = {
        "url": f"jdbc:mysql://{host}:{port}/{name}?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Shanghai",
        "username": os.environ.get("SEED_MYSQL_USER", "root"),
        "password": os.environ.get("SEED_MYSQL_PASSWORD", ""),
    }
    runtime = ROOT / "runtime"
    runtime.mkdir(exist_ok=True)
    if args.configure_storage_only or os.environ.get("SEED_LOCAL_STORAGE", "1") == "1":
        configure_local_storage(runtime, host, port, name, int(os.environ.get("SEED_SERVER_PORT", "48180")))
    if args.configure_storage_only:
        return
    redis = {
        "host": "127.0.0.1",
        "port": int(os.environ.get("SEED_REDIS_PORT", "6379")),
        "database": int(os.environ.get("SEED_REDIS_DATABASE", "0")),
    }
    if redis_password := os.environ.get("SEED_REDIS_PASSWORD"):
        redis["password"] = redis_password
    captcha = os.getenv("SEED_CAPTCHA_ENABLED", "false").lower()
    if captcha not in ("true", "false"):
        raise SystemExit("SEED_CAPTCHA_ENABLED must be true or false")
    config = {
        "server": {"address": "127.0.0.1", "port": int(os.environ.get("SEED_SERVER_PORT", "48180"))},
        "spring": {
            "datasource": {"dynamic": {"datasource": {"master": datasource, "slave": datasource}}},
            "data": {"redis": redis},
            "quartz": {"auto-startup": False}, "boot": {"admin": {"client": {"enabled": False}}},
        },
        "logging": {"file": {"name": str(runtime / "backend.log")}},
        "yudao": {"security": {"mock-enable": False}, "captcha": {"enable": captcha == "true"}},
    }
    subprocess.run(["java", "-jar", str(JAR), "--spring.profiles.active=local"], cwd=ROOT,
                   env=dict(os.environ, SPRING_APPLICATION_JSON=json.dumps(config)), check=True)


if __name__ == "__main__":
    main()
