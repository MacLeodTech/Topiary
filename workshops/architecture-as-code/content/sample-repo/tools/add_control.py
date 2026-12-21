#!/usr/bin/env python3
"""Add a control from the library to a node or relationship of an architecture file.
  add_control.py --arch architecture/a.json --element api --control SEC-AUTHN-01 [--domain authn]   (the domain key defaults to the one the baseline pattern expects)
Copies the tested example config from governance/controls/examples; edit paths and parameters afterwards, then run check.sh."""
import argparse, json, sys
from pathlib import Path
ap = argparse.ArgumentParser()
ap.add_argument("--arch", required=True); ap.add_argument("--element", required=True); ap.add_argument("--control", required=True)
ap.add_argument("--domain"); ap.add_argument("--examples", default=str(Path(__file__).resolve().parent.parent / "governance" / "controls" / "examples"),
                help="control examples; default is the read-only governance/ clone (dojo prep 0)")
a = ap.parse_args()
src = Path(a.examples) / f"{a.control.lower()}.control.json"
if not src.exists(): sys.exit(f"unknown control {a.control}; available: " + ", ".join(sorted(p.name.split('.')[0].upper() for p in Path(a.examples).glob('*.control.json'))))
snippet = json.loads(src.read_text())
d = json.loads(Path(a.arch).read_text())
el = next((e for k in ("nodes", "relationships") for e in d.get(k, []) if e["unique-id"] == a.element), None)
if el is None: sys.exit(f"no node or relationship '{a.element}' in {a.arch}")
# The domain keys the baseline pattern expects (governance/patterns/sample-app.pattern.json).
DOMAINS = {"SEC-LAYER-01": "layering", "SEC-PIN-01": "pinning", "SEC-DATA-01": "data", "SEC-TLS-01": "transport",
           "SEC-SECRET-01": "secrets", "SEC-AUTHN-01": "authn", "SEC-LOG-01": "audit", "SEC-NET-01": "network"}
domain = a.domain or DOMAINS.get(a.control.upper()) or a.control.lower().replace("sec-", "").rsplit("-", 1)[0]
el.setdefault("controls", {}).setdefault(domain, {"description": f"{a.control} controls", "requirements": []})["requirements"].append(snippet)
Path(a.arch).write_text(json.dumps(d, indent=2) + "\n")
print(f"added {a.control} to '{a.element}' under controls.{domain}")
