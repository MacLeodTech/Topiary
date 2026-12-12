# Architecture-as-Code cheat sheet

All commands run in `~/lab/architecture-as-code`.

## Catch up

| Command | What it does |
| --- | --- |
| `dojo prep 0` | After forking: CI secrets, protect `main`, clone your fork and `governance/` |
| `dojo prep N` | Bring your files to where lab N starts (safe to repeat) |

## Validate and check

| Command | What it does |
| --- | --- |
| `./check.sh` | Validate the model, check it against the baseline pattern (from Lab 5), run the repository checks |
| `TFSHOW=plan.json ./check.sh` | Check tf-attribute controls against a `tofu show -json` file |
| `calm validate -a architecture/architecture.json -u governance/url-map.json -f pretty` | Validate one model (the `-u` map resolves control URLs offline) |
| `... -p governance/patterns/sample-app.pattern.json` | Also check the model against a pattern |
| `... --strict` | Warnings fail too (placeholders, unreferenced nodes) |
| `python3 tools/enforce.py --arch architecture/architecture.json --repo . --tfshow plan.json` | Only the enforcement step |

Read errors by their `path:` line, not by the message.

## Controls and patterns

| Command | What it does |
| --- | --- |
| `python3 tools/add_control.py --arch architecture/architecture.json --element web --control SEC-LAYER-01` | Copy a library control onto a node or relationship |
| `calm generate -p governance/patterns/sample-app.skeleton.pattern.json -o generated.json` | Skeleton with `[[ PLACEHOLDERS ]]` from a pattern |

| Control | Rule | Goes on |
| --- | --- | --- |
| `SEC-LAYER-01` | UI never imports the db layer | `web` |
| `SEC-PIN-01` | Approved images only | `api` |
| `SEC-DATA-01` | Data tier has a private address | `orders-db` |
| `SEC-TLS-01` | Encrypted, verified traffic | `r-web-api` |
| `SEC-SECRET-01` | No secrets in source | `orders-platform` |

## Views

| Command | What it does |
| --- | --- |
| `calm docify -a architecture/architecture.json -u governance/url-map.json -o out/site` | Documentation pages for every node, relationship and flow |
| `calm docify -a ... -u ... -t views/review.md -o out/views` | One Markdown file from your template (`out/views/output.md`) |

| Widget | Produces |
| --- | --- |
| `{{block-architecture this}}` | Flowchart of the whole model |
| `{{block-architecture this highlight-nodes="waf,idp"}}` | Same, emphasising nodes |
| `{{block-architecture this focus-nodes="web,api"}}` | Only these nodes |
| `{{flow-sequence this flow-id="place-order"}}` | Sequence diagram of one flow |

## Model shapes

```json
{ "unique-id": "id", "node-type": "service", "name": "Name", "description": "Sentence" }
```

```json
{ "unique-id": "r-a-b", "protocol": "HTTPS",
  "relationship-type": { "connects": { "source": { "node": "a" }, "destination": { "node": "b" } } } }
```

Protocols: `HTTP HTTPS FTP SFTP JDBC WebSocket SocketIO LDAP AMQP TLS mTLS TCP`.

## Common errors

| You see | Cause / fix |
| --- | --- |
| `must have required property 'name'` | The node at `path:` lacks a required field |
| `'x' does not refer to the unique-id of an existing node.` | A typo in a relationship's `node` |
| `must be equal to constant` | A value is pinned by a requirement schema: set what it requires |
| `String placeholder detected in architecture.` | A `[[ NAME ]]` is left in the file |
| `User 'student01' is not allowed to push to branch 'main' in 'security-team/aac-governance'.` | `governance/` is read-only for you, by design |

## The pull request gate (Labs 7-8)

| Command | What it does |
| --- | --- |
| `cat .forgejo/workflows/architecture.yml` | The gate: checkout, fetch `governance/`, run `./check.sh` |
| `curl -s --netrc http://git-server:3000/api/v1/repos/$USER/architecture-as-code/commits/BRANCH/status` | The check's state on a branch (`pending`, `success`, `failure`) |
| `./check.sh 2>&1 \| rg VIOLATION` | Only the violations: control, element, message, `[file:line]` |

The status is named `architecture / check (pull_request)`. The workflow is in your fork, so you can edit it; the controls in `governance/` you can't.

## Drift (Lab 9)

| Command | What it does |
| --- | --- |
| `tofu -chdir=infra apply -auto-approve -input=false` | Deploy (or pull the cloud back to the code): `web` and `api`, never a third |
| `DRIFT=1 ./check.sh` | Also asks the cloud (`plan -refresh-only`) and compares it with each node's `runtime` metadata |
| `tools/portal.sh web exposure=internal image=dojo/hello:1.0` | Play the portal: change a tag and the image behind OpenTofu's back |
| `tofu -chdir=infra destroy -auto-approve` | Free your two container groups when you are done |

`runtime` keys are attribute paths of the resource (`container.image`, `ip_address_type`, `tags.exposure`). Plain `./check.sh` and the saved state can't see drift; only the refresh can. A Private IP needs a subnet on real Azure (not here).

## The capstone and challenges (Lab 10)

| Command | What it does |
| --- | --- |
| `python3 -B tools/paths.py --arch FILE --from A --to B` | List every route from node A to node B (fails on none) |
| `... --must-pass-type net:waf --must-pass-type net:firewall` | Fail if any route skips a node of that type (repeatable); `--must-pass-id ID` for one node |
| `network/paths-rule.sh; echo $?` | Your rule: `1` and the route printed when a path skips an inspection, `0` when all are covered |
| `dojo challenge start c1` .. `c4` | Make your own challenge repo `~/lab/challenge-cN` (c1 after Lab 5, c2 after Lab 8, c3 after Lab 9, c4 after Lab 10) |
| `dojo check c1` .. `c4`, `dojo check capstone` | Ask the achievements service whether the end state on your `main` is right (free to repeat) |

A rule that finds `0 path(s)` passes silently: check the node ids and the count.
