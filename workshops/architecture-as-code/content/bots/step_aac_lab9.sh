# architecture-as-code bot, lab 9 (drift). WP9 sources this file from bots/steps.sh and puts step_aac_lab9 in STEPS
# after the lab 8 step; step_aac_lab9_cleanup belongs in the cleanup/wrap-up step.
# Needs: the fork cloned at $REPO_DIR with `dojo prep 9` done (governance/ cloned, runtime metadata on web and api),
# and bot-runner.sh's narrate/run_cmd. The out-of-band change is tools/portal.sh (ARM PUT with the bot's own ARM_* login,
# same request shape as tofu-basics' step_tb_drift). Expected: DRIFT=1 passes, fails after the portal edit, passes after apply.
aac_creds() {
  if [ -z "${ARM_CLIENT_ID:-}" ] && [ -x /usr/local/bin/dojo-env ]; then
    eval "$(/usr/local/bin/dojo-env 2>/dev/null)"
  fi
  [ -n "${ARM_CLIENT_ID:-}" ] || { narrate "no Dojo Cloud credentials for $BOT_USER yet -- skipping"; return 1; }
  export TF_HTTP_USERNAME="$ARM_CLIENT_ID" TF_HTTP_PASSWORD="$ARM_CLIENT_SECRET"
}

step_aac_lab9() {
  cd "$REPO_DIR" || return 1
  aac_creds || return 0
  local tf="-no-color -input=false -auto-approve -lock-timeout=120s"
  narrate "Lab 9 -- deploy the two container groups the model describes"
  run_cmd "tofu -chdir=infra init -no-color -input=false >/dev/null && tofu -chdir=infra apply $tf | tail -2"
  narrate "Lab 9 -- the model and the cloud agree"
  run_cmd "DRIFT=1 ./check.sh 2>&1 | rg -v info | tail -6"
  DRIFT=1 ./check.sh >/dev/null 2>&1 || { narrate "Lab 9 -- clean DRIFT check failed unexpectedly"; return 1; }
  narrate "Lab 9 -- someone edits the cloud behind OpenTofu's back: a tag and the image"
  run_cmd "tools/portal.sh web exposure=internal image=dojo/hello:1.0"
  run_cmd "DRIFT=1 ./check.sh 2>&1 | rg 'DRIFT|VIOLATION'"
  if DRIFT=1 ./check.sh >/dev/null 2>&1; then narrate "Lab 9 -- drift went unnoticed, it should have failed"; return 1; fi
  narrate "right -- the refresh-only plan saw what the saved state and the files could not. Code wins: apply."
  run_cmd "tofu -chdir=infra apply $tf | tail -2"
  run_cmd "DRIFT=1 ./check.sh 2>&1 | rg 'drift|Drift|done'"
  DRIFT=1 ./check.sh >/dev/null 2>&1
}

step_aac_lab9_cleanup() {   # frees the two container groups (the cloud allows only two per student)
  cd "$REPO_DIR" || return 0
  aac_creds || return 0
  run_cmd "tofu -chdir=infra destroy -no-color -input=false -auto-approve -lock-timeout=120s | tail -2"
}
