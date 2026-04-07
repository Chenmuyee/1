#!/usr/bin/env python3
import os
from pathlib import Path

root = Path(__file__).resolve().parent
src = root / "DiffDock-main"
venv = root / ".venv-diffdock"

def check(cond, msg):
    if cond:
        print(f"[OK] {msg}")
        return True
    print(f"[FAIL] {msg}")
    return False

ok = True
ok &= check(src.exists(), f"source directory exists: {src}")
ok &= check((src / "requirements.txt").exists(), "requirements.txt exists")
ok &= check(venv.exists(), f"virtual environment exists: {venv}")
ok &= check((root / "diffdock.env").exists(), "diffdock.env exists")

if (root / "diffdock.env").exists():
    content = (root / "diffdock.env").read_text()
    ok &= check("DIFFDOCK_HOME" in content, "DIFFDOCK_HOME configured")
    ok &= check("PYTHONPATH" in content, "PYTHONPATH configured")

raise SystemExit(0 if ok else 1)
