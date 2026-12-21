# Lab 4: Controls

**Time:** about 20 minutes. **Goal:** attach the security team's controls to your model, watch a bad design fail with an exact path, write a control of your own, and find out why you cannot weaken the security team's.

> **Starting here?** Run `dojo prep 4`. All commands run in `~/lab/architecture-as-code`.

## The idea: two halves

A **control** is a rule, kept in two files owned by different people:

- the **requirement** says *what must be stated*. It is a JSON Schema owned by the security team (`governance/schemas/`).
- the **config** says *how this system meets it*. It sits on a node or relationship in *your* model, and `calm validate` checks it against the requirement.

Our controls go one step further: the config carries an `enforcement` list, the checks `tools/enforce.py` runs against your repository and your OpenTofu plan. The security team's schema **insists** that the mandatory check is there and cannot be changed, so a project cannot "meet" a control by writing a check that never fires.

```sh
cd ~/lab/architecture-as-code
ls governance/schemas governance/controls/examples
```

```text
governance/controls/examples:
sec-authn-01.control.json
sec-data-01.control.json
sec-layer-01.control.json
sec-log-01.control.json
sec-net-01.control.json
sec-pin-01.control.json
sec-secret-01.control.json
sec-tls-01.control.json

governance/schemas:
enforcement.defs.json
sec-authn-01.requirement.json
sec-data-01.requirement.json
sec-layer-01.requirement.json
sec-log-01.requirement.json
sec-net-01.requirement.json
sec-pin-01.requirement.json
sec-secret-01.requirement.json
sec-tls-01.requirement.json
```

## 1. Add four controls

`tools/add_control.py` copies a tested example from `governance/controls/examples` onto an element of your model. Apply:

| Control | What it says | Put it on |
| --- | --- | --- |
| `SEC-LAYER-01` | UI code never imports the database layer | `web` |
| `SEC-PIN-01` | Containers run only approved images | `api` |
| `SEC-DATA-01` | The data tier has a private address | `orders-db` |
| `SEC-TLS-01` | Traffic between web and API is encrypted and verified | `r-web-api` |

```sh
python3 tools/add_control.py --arch architecture/architecture.json --element web --control SEC-LAYER-01
```

```text
added SEC-LAYER-01 to 'web' under controls.layering
```

Do the other three the same way.

<!-- dojo-reveal: The other three commands -->

```sh
python3 tools/add_control.py --arch architecture/architecture.json --element api --control SEC-PIN-01
python3 tools/add_control.py --arch architecture/architecture.json --element orders-db --control SEC-DATA-01
python3 tools/add_control.py --arch architecture/architecture.json --element r-web-api --control SEC-TLS-01
```

```text
added SEC-PIN-01 to 'api' under controls.pinning
added SEC-DATA-01 to 'orders-db' under controls.data
added SEC-TLS-01 to 'r-web-api' under controls.transport
```

<!-- /dojo-reveal -->

Open `architecture/architecture.json` and read the `SEC-DATA-01` block under `orders-db`. Find the `enforcement` entry: it names a Terraform resource, an attribute and the value it must have. Then run everything:

```sh
./check.sh 2>&1 | rg -v info
```

```text
== 1/3 calm validate (schema, pattern, control configs)
Summary
- Errors: no (0)
- Warnings: no (0)
- Info/Hints: 0

No issues found.
== 2/3 repository enforcement
All 6 enforcement checks pass
== 3/3 done: design and repository agree
```

Six checks: two for no-secrets, and one each for the four you added. Where does the data-tier check get its facts? From `tests/fixtures/plan-pass.json`, a real `tofu show -json` of the app from Dojo Cloud that ships with the repo, until you plan your own in Lab 9.

## 2. Fail it, two ways

**The design lies.** In the `SEC-DATA-01` config under `orders-db`, change `"equals": "Private"` to `"equals": "Public"`.

```sh
calm validate -a architecture/architecture.json -u governance/url-map.json -f pretty 2>&1 | rg 'ERROR|path:'
```

<!-- dojo-reveal: The design lies -->

```text
ERROR issues:
  ERROR control-requirement-validation: must be equal to constant
    path: /nodes/orders-db/controls/data/requirements/0/config/enforcement/0/equals
  ERROR control-requirement-validation: must contain at least 1 valid item(s)
    path: /nodes/orders-db/controls/data/requirements/0/config/enforcement
```

The requirement schema pins `equals` to `"Private"`. You cannot make the control "pass" by loosening the check. Undo: `git checkout architecture/architecture.json` would also drop your four controls, so edit the value back by hand.

<!-- /dojo-reveal -->

**The deployment lies.** Leave the model alone and give the checker a bad plan. `tests/fixtures/plan-fail.json` is a real plan where the web tier runs `dojo/hello:1.0` and the API has a public address:

```sh
TFSHOW=tests/fixtures/plan-fail.json ./check.sh 2>&1 | rg 'VIOLATION'
```

<!-- dojo-reveal: The deployment lies -->

```text
VIOLATION SEC-PIN-01 (node 'api'): Image must be on the approved list  [azurerm_container_group.web: container.image = 'dojo/hello:1.0']
VIOLATION SEC-DATA-01 (node 'orders-db'): The data tier must use a private IP address  [azurerm_container_group.api: ip_address_type = 'Public']
```

Two different failures. The first stopped at `calm validate` because the *document* was wrong. This one passed validation and failed at step 2 because the *world* was wrong. Each violation names the control, the node that owns it, and the exact resource and value.

<!-- /dojo-reveal -->

Commit the four controls once `./check.sh` is green again.

```sh
git add architecture && git commit -m "Add the library controls" && git push
```

## 3. Write a control of your own

The security team owns `governance/`. Your *team* may want rules of its own, for example "every service names an owner and a cost centre". A control is just two files and a map. Work in a new folder:

```sh
mkdir -p team-controls && cd team-controls
```

Create three files there.

**`sec-own-01.requirement.json`**: a JSON Schema. Start from this and finish it. It must make `control-id` the constant `SEC-OWN-01`, `name` the constant `Named owner`, `owner` a string of lowercase letters, digits, dots and hyphens, and `cost-centre` a string matching `CC-` and four digits; all five properties required.

```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "$id": "https://controls.example.invalid/team/sec-own-01.requirement.json",
  "title": "SEC-OWN-01 Named owner",
  "type": "object",
  "allOf": [
    { "$ref": "https://calm.finos.org/release/1.2/meta/control-requirement.json" }
  ],
  "properties": {
    "control-id": { "const": "SEC-OWN-01" }
  },
  "required": ["control-id"]
}
```

Useful keywords: `const`, `type`, `pattern`, `required`.

**`url-map.json`**: maps the control's URL to the file. Paths are relative to the **map file**, not to your shell.

```json
{
  "https://controls.example.invalid/team/sec-own-01.requirement.json": "sec-own-01.requirement.json"
}
```

**`owner-demo.architecture.json`**: a tiny model (a `customer` and an `api` that it connects to) where `api` carries your control. The control sits under `controls`, in any domain key you like (`ownership`):

```json
"controls": {
  "ownership": {
    "description": "Every service has a named owner",
    "requirements": [
      {
        "requirement-url": "https://controls.example.invalid/team/sec-own-01.requirement.json",
        "config": {
          "control-id": "SEC-OWN-01",
          "name": "Named owner",
          "description": "Who to call when it breaks",
          "owner": "student01",
          "cost-centre": "CC-1234"
        }
      }
    ]
  }
}
```

Validate it with **your** map:

```sh
calm validate -a owner-demo.architecture.json -u url-map.json -f pretty 2>&1 | rg -v info
```

```text
Summary
- Errors: no (0)
- Warnings: no (0)
- Info/Hints: 0

No issues found.
```

Now make it fail twice. Change `CC-1234` to `1234`; then put it back and delete the `owner` line.

<!-- dojo-reveal: The two failures -->

```text
  ERROR control-requirement-validation: must match pattern "^CC-[0-9]{4}$"
    path: /nodes/api/controls/ownership/requirements/0/config/cost-centre
```

```text
  ERROR control-requirement-validation: must have required property 'owner'
    path: /nodes/api/controls/ownership/requirements/0/config
```

<!-- /dojo-reveal -->

Put the file back right, `cd ..`, and commit `team-controls/`.

## 4. Try to weaken the security team's control

`governance/` is a clone. Nothing stops you editing your copy. Let `SEC-PIN-01` accept the old image too: in `governance/schemas/sec-pin-01.requirement.json`, add `"dojo/hello:1.0"` to the `enum` that lists `"dojo/hello:2.0"`, then commit and push **inside `governance/`**:

```sh
cd governance
git commit -am "let 1.0 through"
git push
```

<!-- dojo-reveal: The push -->

```text
remote: Forgejo: User 'student01' is not allowed to push to branch 'main' in 'security-team/aac-governance'.
...
 ! [remote rejected] main -> main (pre-receive hook declined)
error: failed to push some refs to 'http://git-server:3000/security-team/aac-governance.git'
```

(Forgejo adds a few more `remote:` lines about pull requests.) You are not a member of the `security-team` organisation, and `main` is protected. Your local edit changed only your copy: the pipeline in Lab 7 clones the real repository, so a model that relies on your weakened copy fails there.

<!-- /dojo-reveal -->

Put the clone back as it was:

```sh
git reset --hard origin/main
cd ..
git status --short
```

## Checkpoint

- `./check.sh` is green with four library controls added.
- You saw one failure from `calm validate` (document) and one from `enforce.py` (deployment).
- `team-controls/` validates with your own map.
- You can say why the push to `governance/` was refused.

## Common mistakes

| You see | Cause / fix |
| ------- | ----------- |
| `no node or relationship 'nope' in architecture/architecture.json` | The `--element` is not an id in your model. Use a node or relationship `unique-id` |
| `unknown control SEC-XYZ-01; available: SEC-AUTHN-01, SEC-DATA-01, ...` | The `--control` is not in `governance/controls/examples`. Use one from the list |
| `must be equal to constant` | A value is pinned by the requirement schema. The `path` shows which field; set it to what the schema requires, do not argue with the schema |
| `must contain at least 1 valid item(s)` | A list must contain an entry of a required shape (here, the mandatory `enforcement` check). Restore the entry |
| `VIOLATION SEC-PIN-01 (node 'api'): ...` | The plan has an image that is not on the approved list. Fix the infrastructure, not the control |
| `[no --tfshow plan JSON given]` | `check.sh` found no plan file. `tests/fixtures/plan-pass.json` should exist; `git checkout tests` restores it |
| `Error reading url to local file mapping file: url-map.json` | The `-u` path is wrong. For your team controls run from inside `team-controls/`; for the repo use `governance/url-map.json` |
| `remote: Forgejo: User 'student01' is not allowed to push to branch 'main' in 'security-team/aac-governance'.` | Working as intended. To change a rule, ask the security team to change it (an issue or pull request), not your clone |

**Next:** [lab5.md](lab5.md)
