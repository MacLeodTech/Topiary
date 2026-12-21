# Lab 9: Drift against the cloud

**Time:** about 25 minutes. **Goal:** deploy the two container groups your model describes, prove the model and the cloud agree, change the cloud behind OpenTofu's back, and watch `./check.sh` fail and name what moved.

> **Starting here?** Run `dojo prep 9`. All commands run in `~/lab/architecture-as-code`.

## The idea

So far the checks read files. A model can still lie: someone edits a tag in the portal, a hotfix swaps an image, and the document says what nobody built. **Drift** is the gap between the model and what is really deployed. `./check.sh` closes it when you ask for it with `DRIFT=1`:

1. `tofu plan -refresh-only` asks the cloud what each resource looks like now. It changes nothing.
2. `tofu show -json` turns that plan into JSON.
3. `tools/drift.py` compares the JSON with the `runtime` metadata you put on `web` and `api` in Lab 2.

The same refreshed values feed the `tf-attribute` controls, so a drifted image also breaks `SEC-PIN-01`.

> **Plain facts about this lab's cloud.**
> - Only **two** container groups exist per student: `web` and `api`. **Never create a third**; the cloud refuses it, and the model's other nodes (`customer`, `idp`, `waf`, `orders-db`, `audit-log`) are logical only. They have no `runtime` metadata, so drift skips them.
> - `api` is `ip_address_type = "Private"` with **no subnet**. Dojo Cloud accepts that. On real Azure a Private IP needs a subnet (`subnet_ids`), and this code would be rejected there.

## 1. Deploy

```sh
cd infra
tofu init -input=false
tofu apply -auto-approve -input=false
cd ..
```

Read the plan it prints: three resources (a resource group and the two container groups). `TF_VAR_owner` and the cloud login are already in your shell.

<!-- dojo-reveal: What you see at the end -->

```text
Apply complete! Resources: 3 added, 0 changed, 0 destroyed.
```

<!-- /dojo-reveal -->

## 2. What the model claims

```sh
python3 - <<'PY'
import json
for n in json.load(open("architecture/architecture.json"))["nodes"]:
    for m in n.get("metadata", []):
        if "runtime" in m: print(n["unique-id"], json.dumps(m["runtime"]))
PY
```

Each `runtime` key is an attribute path in the Terraform resource: `container.image`, `ip_address_type`, `tags.exposure`. The `terraform-address` says which resource. Every other key must equal the deployed value.

**Your turn:** `infra/main.tf` also sets a `data-class` tag on both groups (`internal` on `web`, `confidential` on `api`). Add `"tags.data-class"` to each node's `runtime` so drift watches it too. Read the values from `infra/main.tf`. (`dojo prep 9` leaves these tags out on purpose, so the clean run below passes with or without them.)

## 3. A clean run

```sh
DRIFT=1 ./check.sh 2>&1 | rg -v info
```

<!-- dojo-reveal: What you see -->

```text
== 0/3 refresh-only plan: ask the cloud what is really deployed
== 1/3 calm validate (schema, pattern, control configs)
...
== drift: model vs deployment
No drift: deployment matches the architecture
== 2/3 repository enforcement
All 7 enforcement checks pass
== 3/3 done: design and repository agree
```

<!-- /dojo-reveal -->

If step 0 stops with `refresh-only plan failed`, run Section 1 first. Commit the model change:

```sh
git add architecture/architecture.json && git commit -qm "Watch the data-class tag for drift"
```

## 4. Change the cloud behind OpenTofu's back

`tools/portal.sh` plays someone with portal access: it edits a deployed group straight through the cloud's API, with your own login, without touching `infra/` or the model. Make `web` look internal and run an old image:

```sh
tools/portal.sh web exposure=internal image=dojo/hello:1.0
```

```text
portal edit of ci-student01-web: HTTP 200
```

**Your turn:** predict three things before you run them. Does plain `./check.sh` notice? Does `tofu show -json` (the saved state) show the new image? Does `DRIFT=1 ./check.sh`?

```sh
./check.sh > /dev/null 2>&1; echo "plain check: $?"
tofu -chdir=infra show -json | rg -o 'dojo/hello:[0-9.]+' | sort -u
DRIFT=1 ./check.sh 2>&1 | rg 'DRIFT|VIOLATION'; echo "drift check: ${pipestatus[1]}"
```

<!-- dojo-reveal: What you see -->

```text
plain check: 0
dojo/hello:2.0
DRIFT    node 'web': container.image is 'dojo/hello:1.0' deployed, model says 'dojo/hello:2.0'
DRIFT    node 'web': tags.exposure is 'internal' deployed, model says 'public'
VIOLATION SEC-PIN-01 (node 'api'): Image must be on the approved list  [azurerm_container_group.web: container.image = 'dojo/hello:1.0']
drift check: 1
```

Plain `./check.sh` reads files, so it is green. The saved state remembers the last apply, so it still says `2.0`. Only the refresh asks the cloud. Note the `VIOLATION` names `api` as the owner of the control, but the offending resource is `web`: the rule lives on `api` in the model, the value is on the group named in the brackets.

<!-- /dojo-reveal -->

## 5. Pull reality back

Who is right, the code or the portal? Here the code, which went through review. Apply it:

```sh
tofu -chdir=infra apply -auto-approve -input=false -no-color 2>&1 | rg 'must be replaced|Apply complete'
DRIFT=1 ./check.sh 2>&1 | rg 'drift|Drift|done'
```

<!-- dojo-reveal: What you see -->

```text
  # azurerm_container_group.web must be replaced
Apply complete! Resources: 1 added, 0 changed, 1 destroyed.
== drift: model vs deployment
No drift: deployment matches the architecture
== 3/3 done: design and repository agree
```

<!-- /dojo-reveal -->

The image change forces a replacement; the tag alone would have been an in-place update. If the portal had been right, you would instead change `infra/main.tf` **and** the model, in a pull request.

## 6. Why CI stays on the plain check

The pull request gate (Lab 7) runs `./check.sh` without `DRIFT`. Drift is about the deployment, which changes without a commit, so a check that runs only on pull requests would be green for weeks while the cloud moves. It also needs a cloud login and an `init`, and the gate never applies infrastructure. Drift is something you run on a schedule or on demand; here you ran it yourself.

**Your turn:** `portal.sh` changed `exposure` to `internal` on `web`. Which control, if any, would have caught that tag change, even without a drift check?

<!-- dojo-reveal: Answer -->

None. The two `tf-attribute` controls read only `container.image` (`SEC-PIN-01`) and `ip_address_type` (`SEC-DATA-01`). A tag no control reads is only visible to drift, which is why `tags.exposure` and `tags.data-class` are in `runtime`.

<!-- /dojo-reveal -->

## Checkpoint

- `DRIFT=1 ./check.sh` passed on a fresh deploy, failed after the out-of-band change with `DRIFT` lines for `web`, and passed after `tofu apply`.
- You can say why plain `./check.sh` and the saved state both missed it.
- Your model watches `tags.data-class`.

When you finish the workshop, free your two container groups: `tofu -chdir=infra destroy -auto-approve`.

## Optional challenge: Explain the drift

`dojo challenge start c3` makes `~/lab/challenge-c3` with a recorded refresh-only plan in which one container group has drifted. Run the drift check on it, say which node, attribute and deployed value in `answer.txt`, push `main`, then `dojo check c3`.

## Common mistakes

| You see | Cause / fix |
| ------- | ----------- |
| `refresh-only plan failed` | No `tofu init` or `apply` yet in `infra/`: do Section 1 |
| `MISSING  node 'web' maps to ..., not deployed` | The `terraform-address` has a typo, or `infra/` was destroyed. Addresses are `azurerm_container_group.web` and `.api` |
| `DRIFT ... is None deployed` | The `runtime` key is not an attribute path of the resource (`tags.data-class`, not `data-class`) |
| `UNMODELLED  azurerm_container_group...` | A container group exists in the plan that no node maps to. Never add a third: the cloud allows two |
| `quota` or `too many container groups` on apply | A third group exists (from another experiment). Destroy it; two is the limit |
| `Unsupported ... subnet_ids` or `Private IP needs a subnet` | You are on real Azure, not Dojo Cloud. There `api` needs a subnet |
| `portal edit ...: HTTP 401` | Your shell has no cloud login: open a fresh terminal |

**Next:** Lab 10 is the capstone.
