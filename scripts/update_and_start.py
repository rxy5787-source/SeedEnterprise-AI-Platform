"""Safe Windows update and launch; run from a stopped application."""
import subprocess
import sys
import shutil
from pathlib import Path
from start_seed_platform import ROOT, reachable

def run(*args, cwd=ROOT):
    subprocess.run(args, cwd=cwd, check=True)

def main():
    if any(reachable(p) for p in (48180,48181,48182,45173)):
        raise SystemExit("Stop the old launcher with Ctrl+C first; no processes were killed.")
    if subprocess.check_output(["git","branch","--show-current"],cwd=ROOT,text=True).strip() != "main":
        raise SystemExit("Switch to main first.")
    if subprocess.check_output(["git","status","--porcelain"],cwd=ROOT,text=True).strip():
        raise SystemExit("Local changes exist. Back up and resolve them before updating.")
    mvn = shutil.which("mvn.cmd") or shutil.which("mvn")
    if not mvn:
        for p in (Path(r"D:\APP\IntelliJ IDEA 2025.2.3\plugins\maven\lib\maven3\bin\mvn.cmd"), Path(r"D:\APP\idea\IntelliJ IDEA Community Edition 2025.1.7\plugins\maven\lib\maven3\bin\mvn.cmd")):
            if p.is_file():
                mvn = str(p)
                break
    if not mvn:
        raise SystemExit("Maven not found; add Maven bin to PATH.")
    run("git","pull","--ff-only","origin","main")
    # Incremental package on every update, including retries after a failed build.
    run(mvn,"-f","backend/pom.xml","-pl","yudao-server","-am","-Dmaven.test.skip=true","package")
    corepack = shutil.which("corepack.cmd") or shutil.which("corepack")
    if not corepack:
        raise SystemExit("Corepack not found.")
    run(corepack,"pnpm","install","--frozen-lockfile",cwd=ROOT/"frontend")
    launcher = ROOT/"scripts/start_seed_platform.py"
    run(sys.executable,str(launcher),"--check")
    print("Open http://127.0.0.1:45173/index after all services are listening.",flush=True)
    run(sys.executable,str(launcher))

if __name__ == "__main__":
    main()
