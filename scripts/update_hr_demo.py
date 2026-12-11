"""Explicit, non-destructive update of the local HR demo checkout."""
import subprocess
from start_seed_platform import ROOT, reachable

def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True).strip()

def main():
    if any(reachable(port) for port in (48180, 48181, 48182, 45173)):
        raise SystemExit("Stop the running application before updating.")
    if git("branch", "--show-current") != "main":
        raise SystemExit("Update requires the main branch. No branch was changed.")
    if git("status", "--porcelain", "--untracked-files=all"):
        raise SystemExit("Local changes detected. Back up or commit them before updating.")
    subprocess.run(["git", "fetch", "origin", "main"], cwd=ROOT, check=True)
    subprocess.run(["git", "merge", "--ff-only", "FETCH_HEAD"], cwd=ROOT, check=True)
    if git("rev-parse", "HEAD") != git("rev-parse", "FETCH_HEAD"):
        raise SystemExit("Local main differs from remote main; review before starting.")
    print("Update complete. Starting the isolated HR demo.", flush=True)

if __name__ == "__main__":
    main()
