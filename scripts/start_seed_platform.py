"""Start local application services; never migrate or start external dependencies."""
import os
import argparse
import json
from urllib.request import urlopen
import sys
import socket
import subprocess
import shutil
import secrets
import time
import signal
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RUNTIME = ROOT / "runtime"
def reachable(port):
    try:
        with socket.create_connection(("127.0.0.1",port),timeout=1):
            return True
    except OSError:
        return False

def main():
    parser = argparse.ArgumentParser(description="种业平台统一启动入口")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--check", action="store_true", help="只检查环境，不启动应用")
    mode.add_argument("--prepare-demo", action="store_true", help="交互准备本地演示部门、账号和数据，不启动应用")
    args = parser.parse_args()
    env = dict(os.environ)
    if args.prepare_demo:
        if (env.get("SEED_MYSQL_HOST","127.0.0.1"),env.get("SEED_MYSQL_PORT","3306"),env.get("SEED_MYSQL_DATABASE","seed_d0")) != ("127.0.0.1","43306","seed_d0"):
            raise SystemExit("演示初始化仅支持本地 seed_d0 / 43306；请显式设置 SEED_MYSQL_PORT")
        if any(reachable(p) for p in (48180,48181,48182,45173)):
            raise SystemExit("请先停止应用服务")
        subprocess.run([sys.executable,str(ROOT/"scripts/migrate_seed_business.py"),"--require-current"],cwd=ROOT,env=env,check=True)
        if input("确认已备份数据库、已初始化角色且无其他写入进程，输入 seed_d0 继续: ") != "seed_d0":
            raise SystemExit("Cancelled")
        for script in ("init_seed_demo_departments.py","init_seed_demo_staff.py","check_seed_demo_roles.py","init_seed_demo_data.py"):
            flags = ["--tenant","1"] if script=="check_seed_demo_roles.py" else ["--apply","--backup-confirmed"]
            subprocess.run([sys.executable,str(ROOT/"scripts"/script),*flags],cwd=ROOT,env=env,check=True)
        print("演示准备命令已执行；仍需配置流转规则并验收。")
        return
    if env.get("SEED_SERVER_PORT","48180") != "48180" or env.get("SEED_MYSQL_HOST","127.0.0.1") not in ("localhost","127.0.0.1"):
        raise SystemExit("This launcher requires the local fixed-port profile.")
    for name,port in (("MySQL",int(env.get("SEED_MYSQL_PORT","3306"))),("Redis",int(env.get("SEED_REDIS_PORT","6379"))),("Ollama chat",11434),("Ollama embedding",48134)):
        if not reachable(port):
            raise SystemExit(f"{name} 未启动或端口不可访问: {port}")
    for port,model in ((11434,"qwen3:1.7b"),(48134,"qwen3-embedding:0.6b")):
        try:
            with urlopen(f"http://127.0.0.1:{port}/api/tags",timeout=5) as response:
                names = {m.get("name") for m in json.load(response).get("models",[])}
        except (OSError,ValueError) as exc:
            raise SystemExit(f"Ollama {port} API 检查失败: {exc}")
        if model not in names:
            raise SystemExit(f"Ollama {port} 缺少模型 {model}，请在对应实例下载")
    for port in (48180,48181,48182,45173):
        if reachable(port):
            raise SystemExit(f"Application port already occupied: {port}")
    jar = ROOT/"backend/yudao-server/target/yudao-server.jar"
    if not jar.is_file():
        raise SystemExit("Build backend jar first")
    # A frontend checkout can be newer than the compiled backend. Refuse
    # to launch a stale jar instead of exposing missing business routes.
    jar_mtime = jar.stat().st_mtime_ns
    for source in (ROOT/"backend").rglob("*"):
        relative = source.relative_to(ROOT/"backend")
        if "target" in relative.parts or ".git" in relative.parts:
            continue
        if not source.is_file():
            continue
        if source.name != "pom.xml" and not (
            "src" in relative.parts and "main" in relative.parts
        ):
            continue
        if source.stat().st_mtime_ns > jar_mtime:
            raise SystemExit(
                f"后端源码比 JAR 更新: {relative}。请先重新打包后端："
                "mvn -f backend/pom.xml -pl yudao-server -am -Dmaven.test.skip=true package"
            )
    if not (ROOT/"frontend/node_modules").is_dir():
        raise SystemExit("Install locked frontend dependencies first")
    node=shutil.which("node")
    vite=ROOT/"frontend/node_modules/vite/bin/vite.js"
    if not node or not shutil.which("java") or not vite.is_file():
        raise SystemExit("Java, Node and installed Vite required")
    # Use the actual installed JS entrypoint, avoiding Windows .cmd wrappers.
    env["VITE_BASE_URL"]="http://127.0.0.1:48180"
    env["VITE_API_URL"]="/admin-api"
    env["VITE_SEED_HR_DEMO"]="true" if (
        (env.get("SEED_MYSQL_HOST"),env.get("SEED_MYSQL_PORT")) == ("127.0.0.1","43306")
        and env.get("SEED_MYSQL_DATABASE") in ("seed_hr_demo", "seed_hr_demo_verify")
    ) else "false"
    captcha = env.get("SEED_CAPTCHA_ENABLED", "false").lower()
    if captcha not in ("true", "false"):
        raise SystemExit("SEED_CAPTCHA_ENABLED must be true or false")
    env["VITE_APP_CAPTCHA_ENABLE"] = captcha
    env.setdefault("SEED_AI_INTERNAL_TOKEN",secrets.token_hex(32))
    # Check migration ledger without applying SQL before launching services.
    subprocess.run([sys.executable,str(ROOT/"scripts/migrate_seed_business.py"),"--require-current"],cwd=ROOT,env=env,check=True)
    if len(env["SEED_AI_INTERNAL_TOKEN"])<32:
        raise SystemExit("Internal token must contain at least 32 characters")
    # Existing launcher changes master file storage by default. Do not do so here.
    env["SEED_LOCAL_STORAGE"]="0"
    if args.check:
        print("环境预检通过；未启动应用，未验证业务功能。")
        return
    RUNTIME.mkdir(exist_ok=True)
    services=[
        ("backend",[sys.executable,str(ROOT/"scripts/start_backend.py")],ROOT,48180),
        ("rag",[sys.executable,str(ROOT/"d0-rag/server.py")],ROOT,48181),
        ("agent",[sys.executable,str(ROOT/"d0-rag/seed_quality_adapter.py")],ROOT,48182),
        ("frontend",[node,str(vite),"--mode","env.local","--host","127.0.0.1","--port","45173","--strictPort"],ROOT/"frontend",45173),
    ]
    processes=[]
    def stop_requested(signum, frame):
        raise KeyboardInterrupt
    previous_term = signal.signal(signal.SIGTERM, stop_requested)
    try:
        for name,cmd,cwd,port in services:
            with (RUNTIME/f"launcher-{name}.log").open("ab") as log:
                options={"creationflags":subprocess.CREATE_NEW_PROCESS_GROUP} if os.name=="nt" else {"start_new_session":True}
                p=subprocess.Popen(cmd,cwd=cwd,env=env,stdout=log,stderr=subprocess.STDOUT,**options)
            processes.append((name,p))
            deadline=time.monotonic()+120
            while True:
                for started_name, started in processes:
                    if started.poll() is not None:
                        raise RuntimeError(f"{started_name} exited during startup: {started.returncode}; inspect runtime/launcher-{started_name}.log")
                if reachable(port):
                    break
                if time.monotonic()>deadline:
                    raise RuntimeError(f"{name} startup timed out; inspect runtime/launcher-{name}.log")
                time.sleep(1)
            print(f"{name}: TCP port {port} listening",flush=True)
        print("Application listening at http://127.0.0.1:45173/index; functional readiness not verified.")
        while True:
            for name,p in processes:
                if p.poll() is not None:
                    raise RuntimeError(f"{name} exited: {p.returncode}")
            time.sleep(2)
    except KeyboardInterrupt:
        print("Stopping launched services")
    finally:
        signal.signal(signal.SIGTERM, signal.SIG_IGN)
        for name,p in reversed(processes):
            print(f"Stopping {name}", flush=True)
            if os.name=="nt":
                if p.poll() is None:
                    subprocess.run(["taskkill","/PID",str(p.pid),"/T","/F"],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,timeout=15)
            else:
                try: os.killpg(p.pid,signal.SIGTERM)
                except ProcessLookupError: pass
            try: p.wait(timeout=10)
            except subprocess.TimeoutExpired:
                if os.name!="nt":
                    try: os.killpg(p.pid,signal.SIGKILL)
                    except ProcessLookupError: pass
                else: p.kill()
                p.wait()
        signal.signal(signal.SIGTERM, previous_term)

if __name__=="__main__":
    main()
