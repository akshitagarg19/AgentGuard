"""Start the guard-service (internal) and the Control Center (public) in one container."""
import os
import subprocess
import sys

ROOT = os.environ.get("APP_ROOT", "/srv")
PORT = os.environ.get("PORT", "8002")

subprocess.Popen(
    [sys.executable, "-m", "uvicorn", "app:app", "--host", "127.0.0.1", "--port", "8001"],
    cwd=os.path.join(ROOT, "guard-service"),
)

os.chdir(os.path.join(ROOT, "approval-dashboard"))
os.execvp(
    sys.executable,
    [sys.executable, "-m", "uvicorn", "app:app", "--host", "0.0.0.0", "--port", PORT, "--workers", "1"],
)