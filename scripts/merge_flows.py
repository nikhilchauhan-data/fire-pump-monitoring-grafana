#!/usr/bin/env python3
"""Build node-red/flows.json (both flows in one file) from the importable files in node-red/flows/.

Run after editing any file in node-red/flows/:
    python3 scripts/merge_flows.py          # rewrite node-red/flows.json
    python3 scripts/merge_flows.py --check  # exit 1 if flows.json is out of date (used by CI)
"""
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SOURCES = ["simulator.json", "alerts-and-reports.json"]
TARGET = ROOT / "node-red" / "flows.json"


def merged():
    seen, out = set(), []
    for name in SOURCES:
        for node in json.loads((ROOT / "node-red" / "flows" / name).read_text(encoding="utf-8")):
            if node["id"] in seen:          # the shared database config node appears in both files
                continue
            seen.add(node["id"])
            out.append(node)
    # Node-RED allows only one global-config node: keep the last one (it lists every module used)
    cfgs = [n for n in out if n["type"] == "global-config"]
    out = [n for n in out if n["type"] != "global-config"] + cfgs[-1:]
    return json.dumps(out, indent=4, ensure_ascii=False) + "\n"


if __name__ == "__main__":
    text = merged()
    if "--check" in sys.argv:
        if not TARGET.exists() or TARGET.read_text(encoding="utf-8") != text:
            sys.exit("node-red/flows.json is out of date - run: python3 scripts/merge_flows.py")
        print("flows.json is up to date")
    else:
        TARGET.write_text(text, encoding="utf-8")
        print("wrote", TARGET)
