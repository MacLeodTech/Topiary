#!/usr/bin/env bash
# One command for developers and CI: document valid? pattern met (PATTERN=...)? repository obeys the controls?
#   ./check.sh                       uses architecture/architecture.json
#   TFSHOW=plan.json ./check.sh      also checks tf-attribute controls against `tofu show -json` output
# governance/ is the security team's repo (dojo prep 0 clones it). It is git-ignored: you read it, never edit it.
# Starter from the guide's templates/starter; WP5 owns the final version of this file.
set -eu
cd "$(dirname "$0")"
CALM="${CALM:-calm}"; ARCH="${ARCH:-architecture/architecture.json}"
GOV="${GOV:-governance}"
# PATTERN=governance/patterns/sample-app.pattern.json adds the baseline pattern (labs 5 on, once the full 7-node model exists).
# Until the real infra plan arrives (lab 9), the lab-2 stand-in model is checked against a canned plan, if present.
[ -z "${TFSHOW:-}" ] && [ -f tests/fixtures/orders-plan.json ] && TFSHOW=tests/fixtures/orders-plan.json
[ -d "$GOV" ] || { echo "no governance/ here: run dojo prep 0" >&2; exit 2; }
echo "== 1/3 calm validate (schema, pattern, control configs)"
"$CALM" validate ${PATTERN:+-p "$PATTERN"} -a "$ARCH" -u "$GOV/url-map.json" --strict -f pretty
echo "== 2/3 repository enforcement"
python3 -B tools/enforce.py --arch "$ARCH" --repo . ${COMPOSE:+--compose "$COMPOSE"} ${TFSHOW:+--tfshow "$TFSHOW"}
echo "== 3/3 done: design and repository agree"
