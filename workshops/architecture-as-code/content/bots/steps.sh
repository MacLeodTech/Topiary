# architecture-as-code demo bot steps (see engine/web-terminal/bot-runner.sh's BOT_STEPS_FILE): replaces the
# git-fundamentals default with Labs 0-10, run the way a student would with the commands the lab pages give.
# Every persona walks every lab. To keep a run short, a lab's *authoring* (writing the model, the view template,
# the rule script) is the lab's own solution copied from /opt/workshop-content/solutions, the files `dojo prep N`
# lays down; everything the lab *checks* is run for real. The mistakes the labs teach are made on purpose, in
# every round (so in round 1 under --fast): a missing name, a dangling relationship and a bad protocol (Lab 3),
# a public data tier (Lab 4 and the failing pull request of Lab 7), planted code violations (Lab 8), a cloud edit
# behind OpenTofu's back (Lab 9) and a bypass of the firewall (Lab 10).
#
# Each lab starts from a clean tree on main (aac_ready), then `dojo prep N`, so a step that is retried, or a
# second round, always begins at the same state. The two container groups of Lab 9 are destroyed in step_aac_cleanup
# (the cloud allows only two per student). CI waits are bounded loops.

AAC_SOL=/opt/workshop-content/solutions
AAC_FORK="$BOT_USER/$FORGEJO_REPO"
AAC_BOTS_DIR="$(dirname "${BASH_SOURCE[0]:-/opt/workshop-content/bots/steps.sh}")"
# shellcheck disable=SC1091
. "$AAC_BOTS_DIR/step_aac_lab9.sh"

# aac_ready N: clean tree on main, then dojo prep N (a bot has only its own netrc; dojo prep calls the API with --netrc).
aac_ready() {
  [ -e "$HOME/.netrc" ] || install -m 600 "$HOME/.dojo-bot-netrc" "$HOME/.netrc"
  cd "$REPO_DIR" || return 1
  git checkout -q -f main 2>/dev/null; git reset -q --hard; git clean -fdq
  run_cmd "dojo prep $1 2>&1 | tail -4" ; [ "${PIPESTATUS[0]}" = 0 ] || return 1
  cd "$REPO_DIR" || return 1
}

# aac_expect TEXT PATTERN: TEXT (captured output) must contain PATTERN, else the step fails (and is retried).
aac_expect() { printf '%s' "$1" | grep -qE "$2" || { narrate "expected to see: $2"; return 1; }; }

# aac_run CMD: run CMD, show the tail, keep the whole output in AAC_OUT and its status in AAC_RC.
aac_run() {
  AAC_OUT="$(eval "$1" 2>&1)"; AAC_RC=$?
  printf '%s@bot:~$ %s\n%s\n' "$BOT_USER" "$1" "$(printf '%s\n' "$AAC_OUT" | grep -v 'info' | tail -${2:-8})"
}

aac_model() { printf '%s' "architecture/architecture.json"; }

# aac_commit_main MSG: commit the laid-down files to the fork's main (pushes to main stay open; only merging is gated).
aac_commit_main() {
  git add -A && git -c user.name="$BOT_USER" -c user.email="$BOT_USER@example.com" commit -qm "$1" 2>/dev/null
  git push -q origin main 2>&1 | tail -1
  return 0
}

# aac_pr BRANCH TITLE: open a pull request inside the fork; sets AAC_PR.
aac_pr() {
  AAC_PR="$(api_curl -X POST "$API/repos/$AAC_FORK/pulls" -H 'Content-Type: application/json' \
    -d "{\"head\":\"$1\",\"base\":\"main\",\"title\":\"$2\"}" | grep -o '"number":[0-9]*' | head -1 | cut -d: -f2)"
  if [ -z "$AAC_PR" ]; then
    AAC_PR="$(api_curl "$API/repos/$AAC_FORK/pulls?state=open" | python3 -c '
import json, sys
b = sys.argv[1]
try:
    print(next(p["number"] for p in json.load(sys.stdin) if p["head"]["ref"] == b))
except Exception:
    pass' "$1")"
  fi
  narrate "pull request #$AAC_PR on $AAC_FORK"
  [ -n "$AAC_PR" ]
}

# aac_status REF SECONDS: wait (bounded) for the combined status of REF to leave pending; sets AAC_STATE.
aac_status() {
  local end=$(( SECONDS + $2 ))
  AAC_STATE=timeout
  while [ "$SECONDS" -lt "$end" ]; do
    st="$(api_curl "$API/repos/$AAC_FORK/commits/$1/status" | python3 -c '
import json, sys
try:
    d = json.load(sys.stdin)
    print(d["state"] if d.get("statuses") else "")
except Exception:
    print("")')"
    case "$st" in success|failure|error) AAC_STATE="$st"; break ;; esac
    sleep 5
  done
  narrate "architecture / check on $1: $AAC_STATE"
  [ "$AAC_STATE" != timeout ]
}

# aac_drop_branch BRANCH: close its pull request and delete it locally and on the fork (round 2 starts clean).
aac_drop_branch() {
  local n
  n="$(api_curl "$API/repos/$AAC_FORK/pulls?state=open" | python3 -c '
import json, sys
b = sys.argv[1]
try:
    print(next(p["number"] for p in json.load(sys.stdin) if p["head"]["ref"] == b))
except Exception:
    pass' "$1")"
  [ -n "$n" ] && api_curl -X PATCH "$API/repos/$AAC_FORK/pulls/$n" -H 'Content-Type: application/json' -d '{"state":"closed"}' >/dev/null
  git checkout -q -f main 2>/dev/null
  git branch -D "$1" >/dev/null 2>&1; git push -q origin --delete "$1" >/dev/null 2>&1
  return 0
}

# Lab 0: the fork exists (step_ensure_clone), dojo prep 0, then the first green check.
step_aac_lab0() {
  aac_ready 0 || return 1
  run_cmd "git remote -v | head -2"
  run_cmd "ls"
  aac_run "calm --version && ./check.sh" 6
  aac_expect "$AAC_OUT" '3/3 done'
}

# Lab 1: read a finished model (reading only).
step_aac_lab1() {
  aac_ready 1 || return 1
  run_cmd "rg -n '\"node-type\": \"network\"' reference/topiary.architecture.json | head -5"
  aac_run "rg -n 'No internet|docker.sock' reference/topiary.architecture.json" 3
  aac_expect "$AAC_OUT" 'No internet'
  run_cmd "rg -n '\"unique-id\": \"(b-gw|gw-al|gw-wt)\"' reference/topiary.architecture.json"
}

# Lab 2: the orders model (the lab's finished model), checked and drawn.
step_aac_lab2() {
  aac_ready 2 || return 1
  narrate "Lab 2 -- the skeleton validates even with CHANGE ME texts: valid is not good"
  run_cmd "./check.sh 2>&1 | rg -v info | tail -2"
  narrate "Lab 2 -- writing the eight nodes, six connections and the place-order flow"
  run_cmd "cp $AAC_SOL/lab2/architecture/architecture.json $(aac_model)"
  aac_run "./check.sh" 4
  aac_expect "$AAC_OUT" '3/3 done' || return 1
  run_cmd "calm docify -a $(aac_model) -u governance/url-map.json -o out/site > /dev/null 2>&1; ls out/site/docs/nodes | wc -l"
  [ "$(ls out/site/docs/nodes 2>/dev/null | wc -l)" = 8 ] && [ -f out/site/docs/flows/place-order.md ] || return 1
  run_cmd "git add architecture && git -c user.name=$BOT_USER -c user.email=$BOT_USER@example.com commit -qm 'Model the orders platform'; git push -q origin main 2>&1 | tail -1; true"
}

# Lab 3: break the model three ways, read the path.
step_aac_lab3() {
  aac_ready 3 || return 1
  local f; f="$(aac_model)"
  v() { calm validate -a "$f" -u governance/url-map.json -f pretty 2>&1 | grep -vE 'info|^$|at line|^ +[0-9]+ \||^ +\|' | head -${1:-8}; }
  narrate "Lab 3 -- mistake 1: a node without a name"
  run_cmd "sed -i '/\"name\": \"Web tier\",/d' $f"
  aac_run "v" ; aac_expect "$AAC_OUT" "must have required property 'name'" || return 1
  aac_expect "$AAC_OUT" 'path: /nodes/web' || return 1
  run_cmd "cp $AAC_SOL/lab2/architecture/architecture.json $f"
  narrate "Lab 3 -- mistake 2: a typo in a relationship's destination"
  python3 - "$f" <<'PY'
import json, sys
p = sys.argv[1]; d = json.load(open(p))
for r in d["relationships"]:
    if r["unique-id"] == "r-web-api":
        r["relationship-type"]["connects"]["destination"]["node"] = "apii"
json.dump(d, open(p, "w"), indent=2)
PY
  aac_run "v" ; aac_expect "$AAC_OUT" "'apii' does not refer" || return 1
  run_cmd "./check.sh >/dev/null 2>&1; echo \"check.sh stops at step 1: exit \$?\""
  run_cmd "cp $AAC_SOL/lab2/architecture/architecture.json $f"
  narrate "Lab 3 -- mistake 3: a protocol outside the closed list"
  run_cmd "sed -i 's/\"JDBC\"/\"SQLNET\"/' $f"
  aac_run "v 10" ; aac_expect "$AAC_OUT" 'must be equal to one of the allowed values' || return 1
  run_cmd "cp $AAC_SOL/lab2/architecture/architecture.json $f"
  aac_run "./check.sh" 3
  aac_expect "$AAC_OUT" '3/3 done'
}

# Lab 4: the library controls, a lie about the data tier, a deployment violation, and the refused push to governance/.
step_aac_lab4() {
  aac_ready 4 || return 1
  local f; f="$(aac_model)"
  run_cmd "ls governance/schemas governance/controls/examples | head -8"
  run_cmd "python3 tools/add_control.py --arch $f --element web --control SEC-LAYER-01"
  run_cmd "python3 tools/add_control.py --arch $f --element api --control SEC-PIN-01"
  run_cmd "python3 tools/add_control.py --arch $f --element orders-db --control SEC-DATA-01"
  run_cmd "python3 tools/add_control.py --arch $f --element r-web-api --control SEC-TLS-01"
  aac_run "./check.sh" 4
  aac_expect "$AAC_OUT" '3/3 done' || return 1
  narrate "Lab 4 -- the lie: the data tier is public"
  run_cmd "sed -i 's/\"equals\": \"Private\"/\"equals\": \"Public\"/' $f"
  aac_run "calm validate -a $f -u governance/url-map.json -f pretty 2>&1 | grep -E 'ERROR|path:'" 4
  aac_expect "$AAC_OUT" 'must be equal to constant' || return 1
  run_cmd "sed -i 's/\"equals\": \"Public\"/\"equals\": \"Private\"/' $f"
  narrate "Lab 4 -- a plan that deploys what the control forbids"
  aac_run "TFSHOW=tests/fixtures/plan-fail.json ./check.sh 2>&1 | grep VIOLATION" 3
  aac_expect "$AAC_OUT" 'VIOLATION' || return 1
  narrate "Lab 4 -- try to weaken the security team's rules: the push is refused"
  aac_run "cd governance && git -c user.name=$BOT_USER -c user.email=$BOT_USER@example.com commit --allow-empty -qm 'let 1.0 through' && git push 2>&1 | tail -3" 4
  aac_expect "$AAC_OUT" 'not allowed|declined|rejected' || return 1
  run_cmd "cd $REPO_DIR/governance && git reset -q --hard origin/main && cd .. && git status --short | head -3"
}

# Lab 5: patterns: generate a skeleton, see placeholders fail strict, and make check.sh always check the baseline pattern.
step_aac_lab5() {
  aac_ready 5 || return 1
  local pat=governance/patterns
  run_cmd "ls $pat"
  run_cmd "calm generate -p $pat/sample-app.skeleton.pattern.json -o generated.json > /dev/null 2>&1; rg -c '\\[\\[' generated.json"
  aac_run "calm validate -p $pat/sample-app.skeleton.pattern.json -a generated.json --strict -f pretty 2>&1 | grep -E 'Errors|ERROR|path:' | head -8" 8
  aac_expect "$AAC_OUT" 'path: /nodes/' || return 1
  narrate "Lab 5 -- the real model against the baseline pattern"
  aac_run "calm validate -p $pat/sample-app.pattern.json -a $(aac_model) -u governance/url-map.json --strict -f pretty 2>&1 | grep -E 'Errors|No issues'" 3
  aac_expect "$AAC_OUT" 'No issues|Errors: no' || return 1
  narrate "Lab 5 -- check.sh always checks the baseline pattern"
  run_cmd "cp $AAC_SOL/lab5/check.sh check.sh"
  aac_run "./check.sh 2>&1 | grep -E 'Errors|enforcement|done'" 4
  aac_expect "$AAC_OUT" 'done'
}

# Lab 6: views from a template.
step_aac_lab6() {
  aac_ready 6 || return 1
  run_cmd "mkdir -p views && cp $AAC_SOL/lab6/views/review.md views/review.md"
  run_cmd "calm docify -a $(aac_model) -u governance/url-map.json -t views/review.md -o out/views > /dev/null 2>&1; ls out/views"
  aac_run "grep -c '^\`\`\`mermaid' out/views/output.md" 2
  aac_expect "$AAC_OUT" '^[1-9]' || return 1
  run_cmd "grep -n 'classDef highlight\\|^sequenceDiagram' out/views/output.md | head -3"
}

# Lab 7: the pull request gate: a control broken in a branch goes red (and cannot be merged), then green after the fix.
step_aac_lab7() {
  aac_ready 7 || return 1
  aac_commit_main "Model through lab 6"
  run_cmd "head -12 .forgejo/workflows/architecture.yml"
  aac_drop_branch data-public
  run_cmd "git checkout -q main && git pull -q origin main; git checkout -q -b data-public"
  run_cmd "sed -i 's/\"equals\": \"Private\"/\"equals\": \"Public\"/' $(aac_model)"
  aac_run "./check.sh 2>&1" 40
  aac_expect "$AAC_OUT" 'must be equal to constant' || return 1
  run_cmd "git -c user.name=$BOT_USER -c user.email=$BOT_USER@example.com commit -qam 'Make the data tier public' && git push -q -u origin data-public 2>&1 | tail -1; true"
  aac_pr data-public "Make the data tier public" || return 1
  aac_status data-public 300 || return 1
  [ "$AAC_STATE" = failure ] || { narrate "the gate should be red, it is $AAC_STATE"; return 1; }
  narrate "go round the gate through the API: refused while the check is red"
  run_cmd "curl -s --netrc-file ~/.dojo-bot-netrc -o /dev/null -w 'merge: HTTP %{http_code}\\n' -X POST -H 'Content-Type: application/json' -d '{\"Do\":\"merge\"}' $API/repos/$AAC_FORK/pulls/$AAC_PR/merge | tee /tmp/aac-merge.\$\$ ; ! grep -q 'HTTP 200' /tmp/aac-merge.\$\$; rc=\$?; rm -f /tmp/aac-merge.\$\$; [ \$rc = 0 ]" || return 1
  narrate "put the value back on the same branch: the check goes green"
  run_cmd "sed -i 's/\"equals\": \"Public\"/\"equals\": \"Private\"/' $(aac_model)"
  run_cmd "git -c user.name=$BOT_USER -c user.email=$BOT_USER@example.com commit -qam 'Data tier stays private' && git push -q origin data-public 2>&1 | tail -1; true"
  aac_status data-public 300 || return 1
  [ "$AAC_STATE" = success ] || return 1
  run_cmd "curl -s --netrc-file ~/.dojo-bot-netrc -o /dev/null -w 'merge: HTTP %{http_code}\\n' -X POST -H 'Content-Type: application/json' -d '{\"Do\":\"merge\"}' $API/repos/$AAC_FORK/pulls/$AAC_PR/merge"
  run_cmd "git checkout -q main && git pull -q origin main; git branch -D data-public >/dev/null 2>&1; true"
}

# Lab 8: enforcement bound to the code: planted violations are named by file and line, locally and in CI.
step_aac_lab8() {
  aac_ready 8 || return 1
  aac_commit_main "Model through lab 7"
  aac_drop_branch enforce
  run_cmd "git checkout -q main && git pull -q origin main; git checkout -q -b enforce"
  run_cmd "cp $AAC_SOL/lab8/architecture/architecture.json $(aac_model)"
  run_cmd "git -c user.name=$BOT_USER -c user.email=$BOT_USER@example.com commit -qam 'Enforce the layer rule in the API'"
  narrate "Lab 8 -- plant three violations: a layer import, a committed key, a switched-off TLS check"
  run_cmd "sed -i '2i from src.ui import views' src/api/handlers.py"
  run_cmd "sed -i '1i AWS_KEY = \"AKIAIOSFODNN7EXAMPLE\"' src/api/handlers.py"
  run_cmd "sed -i 's/timeout=5)   # TLS verification stays on/timeout=5, verify=False)/' src/api/handlers.py"
  aac_run "./check.sh 2>&1 | grep VIOLATION" 6
  aac_expect "$AAC_OUT" 'VIOLATION' || return 1
  run_cmd "git -c user.name=$BOT_USER -c user.email=$BOT_USER@example.com commit -qam 'Plant violations (do not merge)' && git push -q -u origin enforce 2>&1 | tail -1; true"
  aac_pr enforce "Enforce the layer rule" || return 1
  aac_status enforce 300 || return 1
  [ "$AAC_STATE" = failure ] || { narrate "the gate should be red, it is $AAC_STATE"; return 1; }
  narrate "never merge it: close the pull request and go back to main"
  aac_drop_branch enforce
}

# Lab 9: drift (WP7's step: apply, change the cloud behind OpenTofu's back, DRIFT=1 fails, apply again).
step_aac_lab9_run() {
  aac_ready 9 || return 1
  run_cmd "cp $AAC_SOL/lab9/architecture/architecture.json $(aac_model)"
  step_aac_lab9
}

# Lab 10: the capstone: the documented flow passes, but a bypass route exists; the rule script finds it.
step_aac_lab10() {
  aac_ready 10 || return 1
  aac_run "PATTERN=governance/patterns/network.pattern.json ARCH=network/network.architecture.json ./check.sh 2>&1 | grep -E 'Errors|enforcement|done'" 4
  aac_expect "$AAC_OUT" 'done' || return 1
  aac_run "python3 -B tools/paths.py --arch network/network.architecture.json --from internet --to orders-db" 3
  aac_expect "$AAC_OUT" '2 path' || return 1
  narrate "Lab 10 -- the rule: every route must pass a WAF and a firewall"
  run_cmd "mkdir -p network && cp $AAC_SOL/lab10/network/paths-rule.sh network/paths-rule.sh && chmod +x network/paths-rule.sh"
  aac_run "network/paths-rule.sh" 4
  [ "$AAC_RC" != 0 ] && aac_expect "$AAC_OUT" 'VIOLATION' || { narrate "the bypass was not found"; return 1; }
  narrate "Lab 10 -- close the bypass in the model"
  run_cmd "cp $AAC_SOL/lab10/network/network.architecture.json network/network.architecture.json"
  aac_run "network/paths-rule.sh" 3
  [ "$AAC_RC" = 0 ] || return 1
}

# Free the two container groups (and leave the tree clean for round 2).
step_aac_cleanup() {
  cd "$REPO_DIR" || return 0
  git checkout -q -f main 2>/dev/null; git reset -q --hard; git clean -fdq
  step_aac_lab9_cleanup
  return 0
}

STEPS=(
  step_ensure_clone
  step_sync_main
  step_aac_lab0
  step_aac_lab1
  step_aac_lab2
  step_aac_lab3
  step_aac_lab4
  step_aac_lab5
  step_aac_lab6
  step_aac_lab7
  step_aac_lab8
  step_aac_lab9_run
  step_aac_lab10
  step_aac_cleanup
  step_wrap_round
)
