"""Start the existing Spring Boot monolith with loopback-only D0 settings."""
import json
import os
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
JAR = ROOT / "backend/yudao-server/target/yudao-server.jar"


def main():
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
    redis = {
        "host": "127.0.0.1",
        "port": int(os.environ.get("SEED_REDIS_PORT", "6379")),
        "database": int(os.environ.get("SEED_REDIS_DATABASE", "0")),
    }
    if redis_password := os.environ.get("SEED_REDIS_PASSWORD"):
        redis["password"] = redis_password
    config = {
        "server": {"address": "127.0.0.1", "port": int(os.environ.get("SEED_SERVER_PORT", "48180"))},
        "spring": {
            "datasource": {"dynamic": {"datasource": {"master": datasource, "slave": datasource}}},
            "data": {"redis": redis},
            "quartz": {"auto-startup": False}, "boot": {"admin": {"client": {"enabled": False}}},
        },
        "logging": {"file": {"name": str(runtime / "backend.log")}},
        "yudao": {"security": {"mock-enable": False}, "captcha": {"enable": False}},
    }
    subprocess.run(["java", "-jar", str(JAR), "--spring.profiles.active=local"], cwd=ROOT,
                   env=dict(os.environ, SPRING_APPLICATION_JSON=json.dumps(config)), check=True)


if __name__ == "__main__":
    main()
