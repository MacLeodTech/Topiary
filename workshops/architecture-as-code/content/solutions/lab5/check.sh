#!/usr/bin/env bash
# One command for you and for CI: is the document valid, does it meet the pattern, does the repository obey the controls?
#   ./check.sh                              checks architecture/architecture.json
#   PATTERN=other.pattern.json ./check.sh      checks against a different pattern (the baseline pattern is the default)
#                                           also checks the model against a pattern (lab 5)
#   TFSHOW=plan.json ./check.sh             checks tf-attribute controls against `tofu show -json` output
#   DRIFT=1 ./check.sh                      also compares the model with what is deployed (lab 9): needs `tofu init` in infra/
#                                           (a refresh-only plan reads the cloud; its values are also what the tf-attribute controls see)
# governance/ is the security team's repo (dojo prep 0 clones it). It is git-ignored: you read it, never edit it.
set -eu
cd "$(dirname "$0")"
CALM="${CALM:-calm}"; ARCH="${ARCH:-architecture/architecture.json}"
GOV="${GOV:-governance}"
# Until you run `tofu plan` yourself (lab 9), tf-attribute controls read a canned plan that ships with the repo.
[ -z "${TFSHOW:-}" ] && [ -f tests/fixtures/plan-pass.json ] && TFSHOW=tests/fixtures/plan-pass.json
if [ "${DRIFT:-}" = 1 ]; then
  command -v tofu >/dev/null || { echo "DRIFT=1 needs tofu" >&2; exit 2; }
  echo "== 0/3 refresh-only plan: ask the cloud what is really deployed"
  tofu -chdir=infra plan -refresh-only -input=false -no-color -out=r.tfplan > infra/refresh.log 2>&1 ||
    { cat infra/refresh.log >&2; echo "refresh-only plan failed: run 'tofu -chdir=infra init' and 'apply' first" >&2; exit 2; }
  tofu -chdir=infra show -json r.tfplan > infra/refresh.json
  TFSHOW=infra/refresh.json
fi
[ -d "$GOV" ] || { echo "no governance/ here: run dojo prep 0" >&2; exit 2; }
echo "== 1/3 calm validate (schema, pattern, control configs)"
"$CALM" validate -p "${PATTERN:-governance/patterns/sample-app.pattern.json}" -a "$ARCH" -u "$GOV/url-map.json" --strict -f pretty
drift_rc=0
if [ "${DRIFT:-}" = 1 ]; then
  echo "== drift: model vs deployment"
  python3 -B tools/drift.py --arch "$ARCH" --terraform infra/refresh.json || drift_rc=$?
fi
echo "== 2/3 repository enforcement"
python3 -B tools/enforce.py --arch "$ARCH" --repo . ${TFSHOW:+--tfshow "$TFSHOW"}
[ "$drift_rc" = 0 ] || exit "$drift_rc"
echo "== 3/3 done: design and repository agree"
