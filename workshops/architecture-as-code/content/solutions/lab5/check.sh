#!/usr/bin/env bash
# One command for you and for CI: is the document valid, does it meet the pattern, does the repository obey the controls?
#   ./check.sh                              checks architecture/architecture.json
#   PATTERN=other.pattern.json ./check.sh      checks against a different pattern (the baseline pattern is the default)
#                                           also checks the model against a pattern (lab 5)
#   TFSHOW=plan.json ./check.sh             checks tf-attribute controls against `tofu show -json` output
# governance/ is the security team's repo (dojo prep 0 clones it). It is git-ignored: you read it, never edit it.
set -eu
cd "$(dirname "$0")"
CALM="${CALM:-calm}"; ARCH="${ARCH:-architecture/architecture.json}"
GOV="${GOV:-governance}"
# Until you run `tofu plan` yourself (lab 9), tf-attribute controls read a canned plan that ships with the repo.
[ -z "${TFSHOW:-}" ] && [ -f tests/fixtures/plan-pass.json ] && TFSHOW=tests/fixtures/plan-pass.json
[ -d "$GOV" ] || { echo "no governance/ here: run dojo prep 0" >&2; exit 2; }
echo "== 1/3 calm validate (schema, pattern, control configs)"
"$CALM" validate -p "${PATTERN:-governance/patterns/sample-app.pattern.json}" -a "$ARCH" -u "$GOV/url-map.json" --strict -f pretty
echo "== 2/3 repository enforcement"
python3 -B tools/enforce.py --arch "$ARCH" --repo . ${TFSHOW:+--tfshow "$TFSHOW"}
echo "== 3/3 done: design and repository agree"
