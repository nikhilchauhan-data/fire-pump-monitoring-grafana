#!/usr/bin/env python3
"""Sanity checks that run in CI (and locally: python3 scripts/check_repo.py).

1. every JSON file parses
2. node-red/flows.json is the merge of node-red/flows/*.json
3. no credentials / personal e-mail addresses / private hosts inside the flows
4. dashboards are portable (no numeric id, shared datasource uid)
"""
import glob
import json
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
errors = []


def fail(msg):
    errors.append(msg)


def load(path):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except Exception as exc:  # noqa: BLE001
        fail(f"{path.relative_to(ROOT)}: invalid JSON ({exc})")
        return None


# 1. JSON validity -----------------------------------------------------------
json_files = [pathlib.Path(p) for p in glob.glob(str(ROOT / "**/*.json"), recursive=True)
              if "node_modules" not in p]
parsed = {p: load(p) for p in json_files}

# 2. merged flows are current ------------------------------------------------
res = subprocess.run([sys.executable, str(ROOT / "scripts" / "merge_flows.py"), "--check"],
                     capture_output=True, text=True)
if res.returncode:
    fail(res.stderr.strip() or "node-red/flows.json is out of date")

# 3. no secrets in flows -----------------------------------------------------
EMAIL = re.compile(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}")
ALLOWED_MAIL_DOMAINS = ("example.com", "example.org")
for path in (ROOT / "node-red" / "flows").glob("*.json"):
    nodes = parsed.get(path) or []
    text = path.read_text(encoding="utf-8")
    for m in EMAIL.findall(text):
        if not m.lower().endswith(ALLOWED_MAIL_DOMAINS):
            fail(f"{path.name}: contains an e-mail address ({m})")
    for n in nodes:
        if n.get("type") == "postgreSQLConfig":
            for field in ("host", "port", "database", "user", "password"):
                if n.get(field + "FieldType") != "env":
                    fail(f"{path.name}: postgreSQLConfig.{field} must read an environment variable")
        if n.get("type") == "e-mail":
            if not str(n.get("server", "")).startswith("${"):
                fail(f"{path.name}: e-mail server must be an environment variable like ${{SMTP_HOST}}")
            for key in ("userid", "password"):
                if n.get(key):
                    fail(f"{path.name}: e-mail node must not store {key}")

# 4. dashboards --------------------------------------------------------------
for path in (ROOT / "grafana" / "dashboards").glob("*.json"):
    d = parsed.get(path)
    if not d:
        continue
    if d.get("id") is not None:
        fail(f"{path.name}: dashboard 'id' must be null")
    text = path.read_text(encoding="utf-8")
    uids = set(re.findall(r'"uid": "([^"]+)"', text)) - {"-- Grafana --", d.get("uid")}
    if uids != {"fire-pump-postgres"}:
        fail(f"{path.name}: unexpected datasource uids {sorted(uids)}")
    if "localhost" in text:
        fail(f"{path.name}: contains a localhost link")

if errors:
    print("CHECKS FAILED")
    for e in errors:
        print(" -", e)
    sys.exit(1)
print(f"all checks passed ({len(json_files)} JSON files)")
