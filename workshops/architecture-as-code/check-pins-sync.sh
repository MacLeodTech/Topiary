#!/bin/sh
# This pack's terminal image copies OpenTofu helpers from tofu-basics and the
# CALM CLI lockfile from the runner-pool module. Fails if a copy here no longer
# matches its source. `mirror.tf` is compared with cloud-policy-as-code's (same
# provider set: azurerm only).
#
# Tool versions and checksums are NOT checked here: a shared `ARG
# <TOOL>_VERSION` is checked across the whole repo by
# engine/scripts/check-tool-pins.sh, which every `--dry-run` runs (RV25).
#
# Usage: workshops/architecture-as-code/check-pins-sync.sh  (CI: .github/scripts/dry-runs.sh)
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
ws="$here/.."
rc=0

for f in unpack-mirror.py tofurc disable-tofu-ls.py; do
  cmp -s "$ws/tofu-basics/compose/terminal/$f" "$here/compose/terminal/$f" \
    || { echo "copy drift: compose/terminal/$f differs from tofu-basics'"; rc=1; }
done

cmp -s "$ws/cloud-policy-as-code/compose/terminal/mirror.tf" "$here/compose/terminal/mirror.tf" \
  || { echo "copy drift: compose/terminal/mirror.tf differs from cloud-policy-as-code's"; rc=1; }

# The terminal and the CI runner must install the same CALM CLI.
for f in package.json package-lock.json; do
  cmp -s "$here/../../modules/runner-pool/pool/calm/$f" "$here/compose/terminal/calm/$f" \
    || { echo "copy drift: compose/terminal/calm/$f differs from modules/runner-pool/pool/calm/$f"; rc=1; }
done

[ "$rc" = 0 ] && echo "architecture-as-code: copied terminal files match their sources"
exit "$rc"
