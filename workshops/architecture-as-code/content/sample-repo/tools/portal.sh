#!/usr/bin/env bash
# Play "someone with portal access": change a deployed container group behind OpenTofu's back (lab 9).
#   tools/portal.sh web exposure=internal image=dojo/hello:1.0
# Sets tag KEY=VALUE or image=IMAGE on ci-<you>-<web|api>, straight against the cloud's ARM API with your own
# ARM_* login. Never touches infra/ or the model. `tofu apply` in infra/ puts things back.
set -eu
[ $# -ge 2 ] || { echo "usage: $0 web|api key=value [key=value ...]   (key: image, or a tag name)" >&2; exit 2; }
which="$1"; shift
: "${ARM_CLIENT_ID:?no Dojo Cloud login in this shell}" "${TF_VAR_owner:?no TF_VAR_owner}"
api="${ARM_API:-http://cloud-api:8080}"
url="$api/subscriptions/$ARM_SUBSCRIPTION_ID/resourceGroups/rg-$TF_VAR_owner-aac/providers/Microsoft.ContainerInstance/containerGroups/ci-$TF_VAR_owner-$which?api-version=2025-09-01"
token=$(curl -s -m 10 "$api/$ARM_TENANT_ID/oauth2/v2.0/token" \
  --data-urlencode "client_id=$ARM_CLIENT_ID" --data-urlencode "client_secret=$ARM_CLIENT_SECRET" \
  --data-urlencode "grant_type=client_credentials" --data-urlencode "scope=https://management.azure.com/.default" |
  python3 -c 'import json,sys; print(json.load(sys.stdin)["access_token"])')
body=$(mktemp); trap 'rm -f "$body"' EXIT
curl -s -m 15 -H "Authorization: Bearer $token" "$url" |
  python3 -c '
import json, sys
d = json.load(sys.stdin)
for k in ("id", "name", "type", "systemData"): d.pop(k, None)
p = d.setdefault("properties", {})
for k in ("provisioningState", "instanceView"): p.pop(k, None)
for a in sys.argv[1:]:
    k, v = a.split("=", 1)
    if k == "image":
        for c in p["containers"]: c["properties"]["image"] = v
    else:
        d.setdefault("tags", {})[k] = v
json.dump(d, sys.stdout)' "$@" > "$body"
# 409 means the cloud is still finishing the previous operation on this group (slow on a busy class): wait and retry.
for _ in 1 2 3 4 5 6 7 8 9 10 11 12; do
  code=$(curl -s -m 30 -o /dev/null -w '%{http_code}' -X PUT -H "Authorization: Bearer $token" -H 'Content-Type: application/json' -d @"$body" "$url")
  [ "$code" = 409 ] || break
  sleep 5
done
echo "portal edit of ci-$TF_VAR_owner-$which: HTTP $code"
[ "$code" = 200 ] || [ "$code" = 201 ]
