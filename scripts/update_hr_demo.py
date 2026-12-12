"""Explicit, non-destructive update of the local HR demo checkout."""
import json
import os
import subprocess
import time
from start_seed_platform import ROOT, reachable

PORTS = (48180, 48181, 48182, 45173)

def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True).strip()

def windows_listeners():
    script = """$ErrorActionPreference='Stop'
$rows = @(Get-NetTCPConnection -State Listen | Where-Object {$_.LocalPort -in 48180,48181,48182,45173} | ForEach-Object {
    $p = Get-CimInstance Win32_Process -Filter ('ProcessId=' + $_.OwningProcess)
    [pscustomobject]@{port=$_.LocalPort; pid=$_.OwningProcess; name=$p.Name; command=$p.CommandLine; created=[string]$p.CreationDate}
})
ConvertTo-Json -InputObject $rows -Compress"""
    return json.loads(subprocess.check_output(
        ["powershell.exe", "-NoProfile", "-Command", "[Console]::OutputEncoding=[System.Text.Encoding]::UTF8; " + script], encoding="utf-8",
        errors="strict", cwd=ROOT))

def owned(row):
    expected = {
        48180: ("java.exe", "backend/yudao-server/target/yudao-server.jar"),
        48181: ("python.exe", "d0-rag/server.py"),
        48182: ("python.exe", "d0-rag/seed_quality_adapter.py"),
        45173: ("node.exe", "frontend/node_modules/vite/bin/vite.js"),
    }
    name, relative = expected[row["port"]]
    command = (row.get("command") or "").replace("\\", "/").casefold()
    target = (ROOT / relative).as_posix().casefold()
    return (row.get("name") or "").casefold() == name and (
        '"' + target + '"' in command or target + " " in command or command.endswith(target))

def stop_old_services():
    if not any(reachable(port) for port in PORTS):
        return
    if os.name != "nt":
        raise SystemExit("Stop the running application before updating.")
    rows = windows_listeners()
    if not rows or not all(owned(row) for row in rows):
        raise SystemExit("Unknown application port owner; no process was stopped.")
    print("Verified project listeners: " + ", ".join(
        f'{row["port"]} (PID {row["pid"]})' for row in rows))
    if input("Save pending work and close old application services? Type YES: ").strip() != "YES":
        raise SystemExit("Cancelled; no process was stopped.")
    # Recheck identity immediately before stopping; never kill an unknown listener.
    current = windows_listeners()
    if sorted(current, key=lambda r: (r["port"], r["pid"])) != sorted(rows, key=lambda r: (r["port"], r["pid"])):
        raise SystemExit("Listener identity changed; retry safely.")
    for pid in dict.fromkeys(row["pid"] for row in rows):
        subprocess.run(["taskkill", "/PID", str(pid), "/T", "/F"], check=True)
    for _ in range(20):
        if not any(reachable(port) for port in PORTS):
            return
        time.sleep(1)
    raise SystemExit("Application ports still occupied; update cancelled.")

def main():
    if git("branch", "--show-current") != "main":
        raise SystemExit("Update requires the main branch. No branch was changed.")
    if git("status", "--porcelain", "--untracked-files=all"):
        raise SystemExit("Local changes detected. Back up or commit them before updating.")
    subprocess.run(["git", "fetch", "origin", "main"], cwd=ROOT, check=True)
    stop_old_services()
    subprocess.run(["git", "merge", "--ff-only", "FETCH_HEAD"], cwd=ROOT, check=True)
    if git("rev-parse", "HEAD") != git("rev-parse", "FETCH_HEAD"):
        raise SystemExit("Local main differs from remote main; review before starting.")
    print("Update complete. Starting the isolated HR demo.", flush=True)

if __name__ == "__main__":
    main()
