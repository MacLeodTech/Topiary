#!/bin/sh
# Creates the security team's governance repo: org `security-team`, public repo `aac-governance`,
# seeded from /opt/workshop-content/governance-repo/ (the read-only content mount), with `main` protected.
# The engine's bootstrap.sh gives team `students` write access to every repo in FORGEJO_ORG only, so a
# separate org that students are not members of is what makes the controls read-only for them.
# Idempotent (./dojo restart runs it again): "already exists" (409/422) counts as success, content is
# pushed only into an empty repo. Prints no secrets. Never fails the container: bounded waits, warnings.
# Same curl+netrc idiom as engine/git-server/bootstrap.sh and ctf-defend's 90-ctf-defend.sh.
set -u

admin_user="${FORGEJO_ADMIN_USER:-}"
admin_password="${FORGEJO_ADMIN_PASSWORD:-}"
if [ -z "$admin_user" ] || [ -z "$admin_password" ]; then
  echo "[aac-governance] FORGEJO_ADMIN_USER/PASSWORD not set, skipping" >&2
  exit 0
fi

api="http://git-server:3000/api/v1"
org="security-team"
repo="aac-governance"
src="/opt/workshop-content/governance-repo"

log() { printf '[aac-governance] %s\n' "$1"; }

if [ ! -d "$src" ]; then
  log "no content at $src; skipping"
  exit 0
fi

netrc="$(mktemp)"
askpass="$(mktemp)"
work=""
cleanup() { rm -f "$netrc" "$askpass"; [ -n "$work" ] && rm -rf "$work"; }
trap cleanup EXIT
chmod 600 "$netrc"
printf 'machine git-server\n\tlogin %s\n\tpassword %s\n' "$admin_user" "$admin_password" > "$netrc"
chmod 700 "$askpass"
printf '#!/bin/sh\necho "$AAC_GIT_PASSWORD"\n' > "$askpass"

api_curl() { curl --netrc-file "$netrc" "$@"; }
http_status() { api_curl -s -o /dev/null -w '%{http_code}' "$@"; }
# POST a JSON body; success is 2xx, or 409/422 (already exists).
post_json() {
  code="$(api_curl -s -o /dev/null -w '%{http_code}' -X POST "$1" -H 'Content-Type: application/json' -d "$2")"
  case "$code" in 2??|409|422) return 0 ;; *) log "warning: POST ${1#$api} returned $code"; return 1 ;; esac
}

# --- wait for the admin API (bounded: ~5 minutes) --------------------------
i=0
until [ "$(http_status "$api/user")" = "200" ]; do
  i=$((i + 1))
  if [ "$i" -ge 60 ]; then
    log "Forgejo admin API never became ready; skipping"
    exit 0
  fi
  sleep 5
done

# --- org and repo ------------------------------------------------------------
if [ "$(http_status "$api/orgs/$org")" = "200" ]; then
  log "org '$org' already exists"
else
  log "creating org '$org'"
  post_json "$api/orgs" "{\"username\":\"$org\",\"visibility\":\"public\"}"
fi

if [ "$(http_status "$api/repos/$org/$repo")" = "200" ]; then
  log "repo '$org/$repo' already exists"
else
  log "creating repo '$org/$repo'"
  post_json "$api/orgs/$org/repos" \
    "{\"name\":\"$repo\",\"private\":false,\"auto_init\":false,\"default_branch\":\"main\",\"description\":\"Security-owned controls and patterns (read-only)\"}"
fi

# --- seed content, only if the repo has no commits yet -----------------------
empty="$(api_curl -sf "$api/repos/$org/$repo" 2>/dev/null | grep -o '"empty":[a-z]*' | cut -d: -f2)"
if [ "$empty" = "true" ]; then
  log "pushing governance content"
  work="$(mktemp -d)"
  cp -R "$src"/. "$work/"
  git -C "$work" init -q -b main
  git -C "$work" config user.name "$admin_user"
  git -C "$work" config user.email "security-team@example.com"
  git -C "$work" add -A
  git -C "$work" commit -q -m "Initial governance content"
  AAC_GIT_PASSWORD="$admin_password" GIT_ASKPASS="$askpass" \
    git -C "$work" push -q "http://$admin_user@git-server:3000/$org/$repo.git" main \
    || log "warning: could not push governance content"
else
  log "repo already has content; leaving it"
fi

# --- protect main: only the admin may push -----------------------------------
# Students are not org members, so a public repo is already read-only for them; this is a second lock
# (and stops a force-push). A repeat POST answers 403/409/422 once the rule exists; that is fine.
code="$(api_curl -s -o /dev/null -w '%{http_code}' -X POST "$api/repos/$org/$repo/branch_protections" \
  -H 'Content-Type: application/json' \
  -d "{\"branch_name\":\"main\",\"rule_name\":\"main\",\"enable_push\":true,\"enable_push_whitelist\":true,\"push_whitelist_usernames\":[\"$admin_user\"],\"enable_force_push\":false}")"
case "$code" in
  2??|403|409|422) log "branch protection on main in place" ;;
  *) log "warning: branch protection returned $code" ;;
esac

log "done"
exit 0
