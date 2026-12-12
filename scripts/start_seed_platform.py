"""Start local application services; never migrate or start external dependencies."""
import os
import sys
import socket
import subprocess
import shutil
import secrets
import time
import signal
import json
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
    env = dict(os.environ)
    if env.get("SEED_SERVER_PORT","48180") != "48180" or env.get("SEED_MYSQL_HOST","127.0.0.1") not in ("localhost","127.0.0.1"):
        raise SystemExit("This launcher requires the local fixed-port profile.")
    for port in (int(env.get("SEED_MYSQL_PORT","3306")),int(env.get("SEED_REDIS_PORT","6379")),11434,48134):
        if not reachable(port):
            raise SystemExit(f"External dependency not listening on {port}")
    for port in (48180,48181,48182,45173):
        if reachable(port):
            raise SystemExit(f"Application port already occupied: {port}")
    if not (ROOT/"backend/yudao-server/target/yudao-server.jar").is_file():
        raise SystemExit("Build backend jar first")
    if not (ROOT/"frontend/node_modules").is_dir():
        raise SystemExit("Install locked frontend dependencies first")
    node=shutil.which("node")
    vite=ROOT/"frontend/node_modules/vite/bin/vite.js"
    if not node or not shutil.which("java") or not vite.is_file():
        raise SystemExit("Java, Node and installed Vite required")
    # Use the actual installed JS entrypoint, avoiding Windows .cmd wrappers.
    env["VITE_BASE_URL"]="http://127.0.0.1:48180"
    env["VITE_API_URL"]="/admin-api"
    env.setdefault("SEED_AI_INTERNAL_TOKEN",secrets.token_hex(32))
    # Check migration ledger without applying SQL before launching services.
    subprocess.run([sys.executable,str(ROOT/"scripts/migrate_seed_business.py"),"--require-current"],cwd=ROOT,env=env,check=True)
    if len(env["SEED_AI_INTERNAL_TOKEN"])<32:
        raise SystemExit("Internal token must contain at least 32 characters")
    # Existing launcher changes master file storage by default. Do not do so here.
    env["SEED_LOCAL_STORAGE"]="0"
    RUNTIME.mkdir(exist_ok=True)
    services=[
        ("backend",[sys.executable,str(ROOT/"scripts/start_backend.py")],ROOT,48180),
        ("rag",[sys.executable,str(ROOT/"d0-rag/server.py")],ROOT,48181),
        ("agent",[sys.executable,str(ROOT/"d0-rag/seed_quality_adapter.py")],ROOT,48182),
        ("frontend",[node,str(vite),"--mode","env.local","--host","127.0.0.1","--port","45173","--strictPort"],ROOT/"frontend",45173),
    ]
    state = RUNTIME / 'launcher-state.json'
    processes=[]
    try:
        for name,cmd,cwd,port in services:
            with (RUNTIME/f"launcher-{name}.log").open("ab") as log:
                options={"creationflags":subprocess.CREATE_NEW_PROCESS_GROUP} if os.name=="nt" else {"start_new_session":True}
                p=subprocess.Popen(cmd,cwd=cwd,env=env,stdout=log,stderr=subprocess.STDOUT,**options)
            processes.append((name,p))
            deadline=time.monotonic()+120
            while not reachable(port):
                if p.poll() is not None or time.monotonic()>deadline:
                    raise RuntimeError(f"{name} startup failed; inspect launcher-{name}.log")
                time.sleep(1)
            print(f"{name}: TCP port {port} listening",flush=True)
        revision = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
        if env.get("SEED_LAUNCH_REVISION") == revision:
            temporary = state.with_suffix(".tmp")
            temporary.write_text(json.dumps({"revision": revision, "launcher_pid": os.getpid(), "services": {name: p.pid for name,p in processes}}), encoding="utf-8")
            temporary.replace(state)
        print("Application listening at http://127.0.0.1:45173/index; functional readiness not verified.")
        while True:
            for name,p in processes:
                if p.poll() is not None:
                    raise RuntimeError(f"{name} exited: {p.returncode}")
            time.sleep(2)
    except KeyboardInterrupt:
        print("Stopping launched services")
    finally:
        if state.exists():
            try:
                if json.loads(state.read_text(encoding="utf-8")).get("launcher_pid") == os.getpid():
                    state.unlink()
            except (OSError, ValueError):
                pass
        for name,p in reversed(processes):
            if os.name=="nt":
                if p.poll() is None:
                    subprocess.run(["taskkill","/PID",str(p.pid),"/T","/F"],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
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

if __name__=="__main__":
    main()
