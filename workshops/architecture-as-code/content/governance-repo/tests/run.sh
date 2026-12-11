#!/usr/bin/env bash
# Library tests: every control must pass on the clean sample, and each must fail when violated.
# Usage: sh tests/run.sh  (bash)   env: CALM=calm CLI (default: calm on PATH), PY=python3,
#   ENF=path to enforce.py (default: ../tools/enforce.py, then the pack's sample-repo/tools/enforce.py,
#   then ~/aac-tools/enforce.py). enforce.py comes from the sample repo's tools/ directory.
# Adapted from the guide's controls/tests/run.sh (commit b2c8283). SEC-PIN-01's check reads compose.yaml, so
# this needs PyYAML (python3 -c "import yaml").
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"; ROOT="$(cd "$HERE/.." && pwd)"
CALM="${CALM:-calm}"; PY="${PY:-python3}"
MAP="$ROOT/url-map.json"
if [ -z "${ENF:-}" ]; then
  for c in "$ROOT/tools/enforce.py" "$ROOT/../sample-repo/tools/enforce.py" "$HOME/aac-tools/enforce.py"; do
    [ -f "$c" ] && ENF="$c" && break
  done
fi
[ -f "${ENF:-}" ] || { echo "enforce.py not found: set ENF=path/to/enforce.py" >&2; exit 2; }
command -v "$CALM" >/dev/null 2>&1 || [ -x "$CALM" ] || { echo "calm CLI not found: set CALM=path" >&2; exit 2; }
"$PY" -c 'import yaml' 2>/dev/null || { echo "PyYAML missing (SEC-PIN-01 reads compose.yaml)" >&2; exit 2; }
FIX="$HERE/fixture"; TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
pass=0; fail=0
ok()  { printf '  PASS  %s\n' "$1"; pass=$((pass+1)); }
bad() { printf '  FAIL  %s\n' "$1"; fail=$((fail+1)); }
fresh() { rm -rf "$TMP/w"; cp -r "$FIX/repo" "$TMP/w"; cp "$FIX/plan.json" "$TMP/plan.json"; }
enforce() { "$PY" -B "$ENF" --arch "$TMP/w/architecture/sample.architecture.json" --repo "$TMP/w" --tfshow "$TMP/plan.json" 2>&1; }
expect_violation() {  # $1 label  $2 control id
  local out; out="$(enforce)"; local rc=$?
  if [ $rc -ne 0 ] && grep -q "VIOLATION $2" <<<"$out"; then ok "$1 -> caught by $2"; else bad "$1 -> expected $2, got rc=$rc: $out"; fi; }
expect_invalid() {    # $1 label  (document must fail calm validate)
  if "$CALM" validate -a "$TMP/w/architecture/sample.architecture.json" -u "$MAP" >/dev/null 2>&1; then bad "$1 -> document unexpectedly valid"; else ok "$1 -> rejected by calm validate"; fi; }
edit() { "$PY" -B - "$@"; }

echo "Baseline"
fresh
"$CALM" validate -a "$TMP/w/architecture/sample.architecture.json" -u "$MAP" >/dev/null 2>&1 && ok "document validates against all 8 requirement schemas" || bad "document does not validate"
out="$(enforce)"; [ $? -eq 0 ] && ok "$out" || bad "baseline enforcement: $out"

echo "Repository violations (enforce.py)"
fresh; echo 'requests.get(url, verify=False)' >> "$TMP/w/src/ui/views.py";                       expect_violation "TLS verification disabled" SEC-TLS-01
fresh; sed -i 's/false,"version"/true,"version"/' "$TMP/plan.json";                              expect_violation "database made public in plan" SEC-DATA-01
fresh; sed -i 's/^@require_auth$//' "$TMP/w/src/api/handlers.py";                                expect_violation "auth decorator removed" SEC-AUTHN-01
fresh; printf 'KEY=1\n' > "$TMP/w/.env";                                                         expect_violation ".env committed" SEC-SECRET-01
fresh; echo 'AWS = "AKIAABCDEFGHIJKLMNOP"' >> "$TMP/w/src/api/handlers.py";                      expect_violation "cloud access key committed" SEC-SECRET-01
fresh; sed -i 's/audit_log(/log_it(/' "$TMP/w/src/api/handlers.py";                              expect_violation "audit calls removed" SEC-LOG-01
fresh; echo 'from src.db import models' >> "$TMP/w/src/ui/views.py";                             expect_violation "UI imports db layer" SEC-LAYER-01
fresh; sed -i 's#orders-api:1.4.2@sha256:[0-9a-f]*#orders-api:latest#' "$TMP/w/compose.yaml";                     expect_violation "image uses :latest" SEC-PIN-01
fresh; edit "$TMP/w/architecture/sample.architecture.json" <<'PY'
import json,sys; p=sys.argv[1]; d=json.load(open(p))
d["relationships"].append({"unique-id":"r-bypass","protocol":"HTTPS","relationship-type":{"connects":{"source":{"node":"user"},"destination":{"node":"web"}}}})
json.dump(d,open(p,"w"))
PY
expect_violation "route that bypasses the WAF" SEC-NET-01

echo "Document-level protections (calm validate)"
fresh; edit "$TMP/w/architecture/sample.architecture.json" <<'PY'
import json,sys; p=sys.argv[1]; d=json.load(open(p))
api=[n for n in d["nodes"] if n["unique-id"]=="api"][0]
api["controls"]["audit"]["requirements"][0]["config"]["retention-days"]=30
json.dump(d,open(p,"w"))
PY
expect_invalid "retention below 90 days"
fresh; edit "$TMP/w/architecture/sample.architecture.json" <<'PY'
import json,sys; p=sys.argv[1]; d=json.load(open(p))
r=[x for x in d["relationships"] if x["unique-id"]=="r-web-api"][0]
r["controls"]["transport"]["requirements"][0]["config"]["minimum-tls-version"]="1.0"
json.dump(d,open(p,"w"))
PY
expect_invalid "TLS minimum set to 1.0"
fresh; edit "$TMP/w/architecture/sample.architecture.json" <<'PY'
import json,sys; p=sys.argv[1]; d=json.load(open(p))
r=[x for x in d["relationships"] if x["unique-id"]=="r-web-api"][0]
r["controls"]["transport"]["requirements"][0]["config"]["enforcement"][0]["regex"]="^never$"
json.dump(d,open(p,"w"))
PY
expect_invalid "mandatory TLS check weakened"
fresh; edit "$TMP/w/architecture/sample.architecture.json" <<'PY'
import json,sys; p=sys.argv[1]; d=json.load(open(p))
db=[n for n in d["nodes"] if n["unique-id"]=="db"][0]
db["controls"]["data"]["requirements"][0]["config"]["enforcement"]=[]
json.dump(d,open(p,"w"))
PY
expect_invalid "database enforcement removed"
fresh; edit "$TMP/w/architecture/sample.architecture.json" <<'PY'
import json,sys; p=sys.argv[1]; d=json.load(open(p))
s=[n for n in d["nodes"] if n["unique-id"]=="orders-system"][0]
s["controls"]["secrets"]["requirements"][0]["config"]["enforcement"][0]["check"]="forbid-patern"
json.dump(d,open(p,"w"))
PY
expect_invalid "typo in a check name"

echo; echo "Result: $pass passed, $fail failed"; [ $fail -eq 0 ]
