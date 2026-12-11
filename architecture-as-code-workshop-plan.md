# Architecture-as-Code workshop: plan

Status: **plan, reviewed and ready to hand off.** First written 2026-12-11. Revised the same day after a review against the
code (section 1). Only AC-S1's Dockerfile change exists (branch `feat/aac-calm-runner-image`, **not built yet**). Nothing
under `engine/` is touched, and nothing below needs an `engine/` change. IDs: decisions AC-D*, spikes AC-S*, work packages
AC-WP*, phases AC-P*. When the workshop ships, freeze this file in `docs/archive/` like the other plans and put leftover
work in `ROADMAP.md` under **RV39** (the next free number; RV38 is the highest in `ROADMAP.md`/`RELEASES.md` on 2026-12-11).

How to use this file: section 9 is the hand-off. Each work package names its inputs, the files it owns, the steps, and an
acceptance check you can run. Do them in the order of section 8. A package is done only when its acceptance check has been
**run**. Say what was and wasn't tested.

## 0. Sources

| What | Where |
|---|---|
| **Guide, tools, control library, templates** (Apache-2.0, independent of FINOS). Pinned commit **`b2c8283ec2f70cd848c25a1e8cb5a997af8cab25`** | https://github.com/fiddler110/architecture-as-code-guide |
| **Upstream: FINOS Architecture-as-Code (CALM) and its CLI** (Apache-2.0) | https://github.com/finos/architecture-as-code |

CALM facts come from upstream and were tested with `@finos/calm-cli` **1.74.4** (schema release 1.2, Node 22.18 or later).
Things described as "ours" (`enforce.py`, `drift.py`, `paths.py`, `add_control.py`, the control library, the starter) live in
the guide repo. Its pages 1 to 8 and 12 are the source for the slides, and `docs/10-limits-and-gotchas.md` is the source for
the Sensei error table. The guide repo is public and this repo is private. Link to the guide; don't copy Topiary internals
into it.

To fetch the guide at the pinned commit (build machine only; student terminals and jobs never have internet):
`git clone https://github.com/fiddler110/architecture-as-code-guide <scratch>/guide && git -C <scratch>/guide checkout b2c8283`.

## 1. What the review changed (2026-12-11)

These fix the first draft. Each was checked against the code. Sub-agents: trust this table over older wording anywhere else.

| # | First draft said | The code says | Effect on the plan |
|---|---|---|---|
| R1 | Governance repo `platform-team/aac-governance`, read-only for students | `engine/git-server/bootstrap.sh` seeds **one** repo per workshop and gives team `students` **write** on **every** repo in `FORGEJO_ORG` (`includes_all_repositories:true`). A second repo in `platform-team` would be writable by students | Governance goes in a **separate org, `security-team`**, created by a pack start hook (precedent: `workshops/ctf-defend/compose/terminal/start.d/90-ctf-defend.sh`, which creates repos with the admin API). Public repo, so every login can read it. Students are not members, so they can't push. No engine change (AC-D3, AC-WP3) |
| R2 | Sample app of 6 to 10 nodes on Dojo Cloud container groups | `modules/dojo-cloud/cloud-api/policy.py:14-30,223-304`: **at most 2 container groups per subscription**; image `dojo/hello:1.0` or `:2.0` only; port 80 only; one container; names `^ci-`; tags `owner` and `env` required; `dnsNameLabel` required and unique across the class | The **model** may have 6 to 8 nodes, but only **two** are deployed: `web` and `api`. The others (user, IdP, database, log sink, WAF) are modelled but carry no `runtime` metadata, so drift skips them (AC-D4, AC-S4) |
| R3 | "One storage-account path" in Dojo Cloud | There is **no** `Microsoft.Storage` handler (router `server.py:636-654`; anything else gets 404) | Never promise storage attributes. Don't use the guide's `fixture.tfshow.json` (storage, postgres, web app) as is |
| R4 | Controls such as "database not publicly reachable" map to stored attributes | cloud-api stores the **whole PUT body** (`server.py:953`) and returns it on GET, so `ipAddress.type` (`Public`/`Private`), tags and env vars round-trip. Only image, env, cpu, memory and dnsNameLabel reach Docker. `ipAddress.type` is not validated. The policy engine has an alias for it (`policy_engine.py:39-58`) | Lab attributes: `ip_address_type`, `tags`, `container.image`, env var names. Whether azurerm 5.6.0 accepts `ip_address_type = "Private"` **without `subnet_ids`** is **unknown**; AC-S3 decides it, with a tag-based fallback |
| R5 | Drift = `tofu show -json` | `tofu show -json` of **state** reflects the last apply, not an out-of-band change | Lab 9 uses `tofu plan -refresh-only -out=r.tfplan && tofu show -json r.tfplan`, whose `planned_values` hold the refreshed cloud values. `enforce.py`/`drift.py` already fall back from `values` to `planned_values`; AC-S3 must prove this on real output |
| R6 | `MODULES="dojo-cloud runner-pool sensei"` | cloud-policy-as-code uses `MODULES="lab-prep dojo-cloud runner-pool sensei feedback"`. `dojo prep N` comes from `lab-prep` | `MODULES="lab-prep dojo-cloud runner-pool sensei feedback"`. Achievements: cloud-policy-as-code has `achievements/` without listing the module. AC-WP1 confirms how it is enabled (read `modules/achievements/README.md` and `engine/dojo`) and copies that |
| R7 | "The terminal already has Node" (implied) | The base terminal has **no** Node. Only code-server's private copy (VS Code flavour) | The pack's terminal Dockerfile adds Node (AC-WP2) |
| R8 | Mermaid works via a `.vsix` | `engine/web-terminal-vscode/Dockerfile:73` deletes the built-in `mermaid-markdown-features`. The supported route is `bierner.markdown-mermaid` from open-vsx (example in `engine/web-terminal-vscode/vscode-extensions.md` ~109-125), guarded by `command -v code-server` because the Zellij flavour has no editor | AC-S2 as planned; pack README states "diagram previews need `[terminal] flavor = "code-server"`" |
| R9 | `./dojo test architecture-as-code` runs the pack's tests | `./dojo test <ws>` runs `--test N --fast` bots and counts `~/.dojo-bot-done` (`engine/dojo/testrun.py`); a pack's `tests/` run by hand against a stack (tofu-basics) | Definition of done is bot-based. Pack `tests/` holds the control regression (`run.sh`) and fixture tests |
| R10 | Students can't weaken the gate | Students own their fork, **including `.forgejo/workflows/`**. cloud-policy-as-code has the same gap and says so in its speaker notes (`presentation.md:637`) | Controls can't be weakened (they live in `security-team`); the **workflow** can be edited by the fork's owner. Say this honestly on a slide and in FACILITATOR.md. Not fixed in this workshop |
| R11 | `JOB_TOOLS` hash might miss the new args | `engine/dojo/build.py:84-110` hashes **every** resolved build arg plus the context's files | `NODE_IMAGE`/`CALM_CLI` are covered. The new `calm/` dir and Dockerfile lines change the context hash for **every** pack, so each pack's runner rebuilds once (contents identical). Plan wording "byte-for-byte unchanged" is replaced by "contents unchanged; one rebuild" |
| R12 | `enforce.py` needs PyYAML | It imports `yaml` lazily, only for `compose-*` checks; same in `drift.py` | Don't use compose checks or the compose adapter (the sample app has no compose file). Then neither terminal nor runner needs PyYAML |

## 2. The idea in one paragraph

Cloud-policy-as-code (workshop 6) teaches: *catch a bad change in the plan, enforce it in the cloud.* This workshop is the
layer **above** it: *write down what we intend to build, put the security rules inside that document, and let the pipeline
prove the code still matches.* Students write a small architecture as JSON (CALM: nodes, relationships, flows), attach
**controls** (security-owned requirement schemas), and gate a pull request three ways. First, the **design** is valid:
`calm validate` against a pattern. Second, the **repository** obeys the design: `enforce.py` checks forbidden patterns, who may
hold a privilege and who may import what. Third, the **cloud code** matches the design: an OpenTofu plan is checked by the
same controls, and a refresh-only plan exposes out-of-band changes. The takeaway: *the architecture is a reviewed file, the
team that owns the code can't weaken the controls, and drift fails the build.*

It is deliberately honest about the limit: CALM checks that the *document* is well-formed and complete; our checks bind it to
code. It is not a scanner and not an auto-diagram tool. Guide page 1 ("what it is not") opens the talk.

## 3. Where it sits

| Setting | Value | Reason |
|---|---|---|
| Pack | `workshops/architecture-as-code/` | Matches naming |
| `WORKSHOP_NAME` | `"Architecture-as-Code"` | Same style as `"Cloud-Policy-as-Code"` |
| `WORKSHOP_TRACK` | `education` | Same track as tofu-basics and cloud-policy-as-code |
| `WORKSHOP_ORDER` | `8` | Next free slot after netlab-ansible (7). Decided (Q5) |
| `WORKSHOP_DURATION` | `"~3½ h"` | Talk 30 min, labs about 3 h. Keep it in step with README.md |
| `MODULES` | `"lab-prep dojo-cloud runner-pool sensei feedback"` | R6 |
| `FORGEJO_ORG` / `FORGEJO_REPO` | `platform-team` / `architecture-as-code` | Fork workflow like cloud-policy-as-code |
| `FORGEJO_FORK_WORKFLOW` | `1` | Each student forks; `dojo prep 0` sets secrets and protects `main` on the fork |
| `COMPOSE_OVERLAY` | `../workshops/architecture-as-code/compose/docker-compose.override.yml` | Paths are relative to `engine/` |
| `WEB_TERMINAL_MEM_LIMIT` | start at `6g`, measure in AC-WP10 | Node plus tofu per student. cloud-policy-as-code uses 6g |
| Prerequisites | git-fundamentals, tofu-basics; cloud-policy-as-code recommended | PR workflow, plan JSON fluency |

Scaffold: `./dojo new-workshop architecture-as-code --title "Architecture-as-Code" --modules "lab-prep dojo-cloud runner-pool sensei feedback" --track education --order 8 --duration "~3½ h" --org platform-team --repo architecture-as-code --terminal`
(flags from `engine/dojo/cli.py:437-450`; template `workshops/assets/template/`). Then compare `workshop.env` line by line with
`workshops/cloud-policy-as-code/workshop.env` and add what the scaffold left out (`FORGEJO_FORK_WORKFLOW`, `COMPOSE_OVERLAY`,
limits).

## 4. Decisions

| ID | Decision | Why |
|---|---|---|
| AC-D1 | **Use the upstream CALM CLI as is** for `validate`, `generate`, `docify`. Don't fork it | Students learn the real tool |
| AC-D2 | **The enforcement layer stays Python** (`enforce.py`, `drift.py`, `paths.py`, `add_control.py`), stdlib only, no compose checks (R12) | Terminal and runner already have `python3` |
| AC-D3 | **Governance lives in `security-team/aac-governance`**, a public repo in an org students aren't members of, created and seeded by the pack's terminal start hook `90-aac-governance.sh` (R1). Branch protection on its `main`. CI and `dojo prep 0` clone it read-only into `governance/` (git-ignored in the sample repo) | Students *can't* weaken a control: the lesson of labs 4 and 7 |
| AC-D4 | **Deployed footprint: exactly two container groups per student**, `ci-<user>-web` and `ci-<user>-api`, image `dojo/hello:2.0`, port 80, tags `owner`, `env`, plus `data-class`/`exposure` tags used by controls. The model's other nodes are logical only (R2) | Dojo Cloud's hard limits. "Database" is a modelled node, not deployed |
| AC-D5 | **Pin everything**: CLI 1.74.4 via the guide's lockfile (integrity hashes, `npm ci`); Node from digest-pinned images; the Mermaid `.vsix` sha256-verified; the guide at commit `b2c8283` | No internet at run time; the CLI changes often |
| AC-D6 | **Control URLs resolve through a url-map**, never the network. Keep the guide's `https://controls.example.invalid/...` IDs (`.invalid` can never resolve) | `calm validate` is proven offline with `-u`. Map paths are relative to the **map file** (guide page 10) |
| AC-D7 | **No answers in labs.** Answers live in `content/solutions/labN/` (used by `dojo prep N`) and `achievements/` | Topiary rule |
| AC-D8 | **Nothing under `engine/` is edited.** The only shared change is AC-S1 in `modules/runner-pool/` (default off) | Topiary rule |
| AC-D9 | **Same Node major in terminal and runner: 26.** Runner: copy from `node:26-alpine3.24@sha256:6f08a5...` (same pin as `engine/presentation/Dockerfile`; the runner base is Alpine **3.24.2**, checked). Terminal: copy from a digest-pinned `node:26-bookworm-slim` stage (glibc, like the Debian terminal). Both `npm ci` the **same** lockfile | One CLI version, two libcs. `check-pins.sh` sees both FROMs. A pack `check-pins-sync.sh` keeps the two lockfile copies identical |
| AC-D10 | **Vendor the guide's files at the pinned commit** into the pack (`content/sample-repo/tools/`, `content/governance-repo/`), with commit and licence recorded in the pack README. Not a Topiary module | Q3; a module can come later if a second workshop needs it |
| AC-D11 | **The CI gate runs `check.sh`**, the same script students run locally. CI and terminal must not diverge | One implementation |

## 5. Spikes

### AC-S1: `calm` in the CI runners (implemented on the branch, not built)

Option A was chosen: a per-workshop runner image (`topiary/runner-pool:<slug>`, the normal mechanism) with Node and the
locked CLI. What is on `feat/aac-calm-runner-image`:

- `modules/runner-pool/pool/Dockerfile`: `ARG NODE_IMAGE=scratch` / `FROM ${NODE_IMAGE} AS node` before the runner base.
  After `JOB_TOOLS`: `ARG CALM_CLI=""`, `COPY calm /tmp/calm-src`, then a `RUN --mount=from=node`. If `CALM_CLI` is set,
  it adds `libstdc++`, copies `node` and `node_modules` (npm) into `/opt/node`, runs `npm ci --omit=dev --ignore-scripts`
  in `/opt/calm`, links `node`, `npm` and `calm` into `/usr/local/bin`, and runs `calm --version` (fails the build on
  error). Otherwise it does nothing.
- `modules/runner-pool/pool/calm/{package.json,package-lock.json,README.md}`: copied from guide `cli/` at `b2c8283`.

Exit criteria (all must be **run**; AC-WP0):
1. The default build succeeds, and `podman run --rm <img> sh -c 'command -v node calm'` finds nothing.
2. The build with `--build-arg NODE_IMAGE=docker.io/library/node:26-alpine3.24@sha256:6f08a523443ddedf52941874c203475b0ad503e859ad70cb26ab8be9a517dbd5 --build-arg CALM_CLI=1` succeeds, and `calm --version` prints `1.74.4`.
3. With `--network none`, `calm validate -p <pattern> -a <arch> -u <url-map> --strict` exits 0 on the guide's
   `controls/tests/fixture` sample and non-zero on a planted violation. Copy `controls/tests/run.sh`'s first two
   `expect_invalid` cases.
4. `--ignore-scripts` doesn't break anything: `calm generate` and `calm docify` both run offline (docify may log loader
   errors for `calm.finos.org`, R-known; output must still be produced).
5. Record the size added (`podman image inspect --format '{{.Size}}'`, default vs calm) and the cold start of `calm validate`
   (`time`, 3 runs). Write the results into this section.
6. `./dojo cloud-policy-as-code --dry-run` reports that the runner image would build once because of the context change
   (R11) and nothing else.
7. `sh engine/scripts/check-pins.sh` and `sh .github/scripts/lint-repo.sh` pass.

**Results (2026-12-11, locally, podman; throwaway tags `aac-spike:*`, removed afterwards):**
- Two Dockerfile bugs found and fixed: `ARG NODE_IMAGE` sat after the first `FROM`, so `FROM ${NODE_IMAGE}` was empty
  ("no FROM statement found"); moved above the first `FROM`. The Node binary also needs `libatomic` (added next to `libstdc++`).
- 1 pass: default build ok; `command -v node calm` prints nothing (`sh` exit 127 from the missing `command -v`).
- 2 pass: `calm --version` prints `1.74.4`.
- 3 pass (`--network none`): `calm validate -a sample.architecture.json -u controls/url-map.json --strict` exits 0 on the
  fixture; exits 1 with retention-days set to 30. Not run with `-p` against a matching pattern (the starter baseline
  pattern does not fit the fixture, exit 1; the fixture has no pattern of its own).
- 4 pass: `calm generate -p baseline.pattern.json` exit 0 (file written); `calm docify` exit 0 offline, site written.
- 5: image size 104,827,187 B default, 618,667,335 B with node and calm (+514 MB). `podman run --network none calm validate`
  wall time 4.48, 4.61, 4.28 s, against 3.54 s for `podman run true` on the same image: about 1 s for calm itself.
- 6: `./dojo cloud-policy-as-code --dry-run` exits 0 and lists "overlay images: changed, would build", but also the
  terminal chain, allocator and gateway as changed. The branch changes nothing under `engine/`, so that is stale local build
  state, not this change; the dry run can't isolate the runner image. Re-check on a freshly built machine.
- 7 pass: `check-pins.sh` exit 0; `lint-repo.sh` exit 0.

Fallback if criterion 2 or 3 fails and can't be fixed: **option C**. The terminal keeps real `calm`; CI runs a Python
`jsonschema` check over the same schemas plus `enforce.py`. This is weaker; tell the user before switching.

### AC-S2: Mermaid previews offline

Install `bierner.markdown-mermaid` from a pinned, sha256-verified open-vsx `.vsix` in the pack's terminal Dockerfile.
Copy the OpenTofu `.vsix` block in `workshops/cloud-policy-as-code/compose/terminal/Dockerfile:81-94` (per-arch
`ext_sha256` only if open-vsx ships per-arch builds; the Mermaid one is universal) and the `command -v code-server` guard.
Exit: on a live stack (code-server flavour), open the output of `calm docify` (or a hand-written fenced `mermaid` block)
in the editor's Markdown preview, and a Playwright screenshot shows the diagram rendered (CLAUDE.md "No browser on this
machine" recipe). Fallback: pre-rendered SVGs from `calm docify` committed under `content/lab/img/` and shown in the lab
reader.

**Result (2026-12-11, local, code-server flavour): pass.** `bierner.markdown-mermaid-1.32.1` is in `/opt/code-server-extensions`
(`code-server --extensions-dir /opt/code-server-extensions --list-extensions` shows it; a bare `--list-extensions` as the
student shows nothing, because the extensions dir is set by the launcher). Playwright opened `out/views/output.md`
(from `calm docify` on the lab 2 starting model, Lab 6's `review.md` template) in the `/ide/` editor, ran Markdown: Open
Preview (Ctrl+Shift+V), and the screenshot shows the rendered flowchart (Customer, Web application firewall, Orders
platform boundary, Web tier, Orders API) rather than source. The pre-rendered SVG fallback was not needed. Note: `out/`
is git-ignored, so Quick Open skips it; type the full path or use the Explorer.

### AC-S3: OpenTofu shapes against real Dojo Cloud

Write `content/sample-repo/infra/` (azurerm `~> 5.6`, same mirror and `tofurc` as tofu-basics) with two
`azurerm_container_group`s per AC-D4. On a live stack, as a test student:
1. `tofu apply`, then `tofu show -json > state.json`, then `tofu plan -out=p.tfplan && tofu show -json p.tfplan > plan.json`.
2. Out of band: change a tag and the image (ARM PUT with the student's `ARM_*` creds; copy the token and request shape from
   `workshops/tofu-basics/content/bots/steps.sh:145-177`). Then run `tofu plan -refresh-only -out=r.tfplan && tofu show -json r.tfplan > refresh.json`.
3. Try `ip_address_type = "Private"` with no `subnet_ids`. Record whether `plan`, then `apply`, succeed and what GET
   returns.
4. Run `drift.py --terraform <each>` and `enforce.py --tfshow <each>`, and fix them for the real shape (module nesting,
   `values` vs `planned_values`, sensitive values, `resource_changes` vs values).

Exit: `content/sample-repo/tests/fixtures/{plan-pass,plan-fail,refresh-drift}.json` checked in, real output with
subscription IDs replaced by `00000000-...`. The decision on R4 (Private, or fall back to an `exposure = "internal"`
tag) written here. Then tear down (`tofu destroy`, `./dojo stop`).

**AC-S3 results (2026-12-11, run locally on `./dojo cloud-policy-as-code --test 1 --fast`, as `admin`; stack stopped after).**
Files: `content/sample-repo/infra/`, `tools/`, `tests/fixtures/{plan-pass,plan-fail,refresh-drift}.json` (subscription ID replaced by `00000000-...`).
- Step 1: `init`, `apply` (3 added), `show -json`, `plan -out` and `show -json p.tfplan` all exit 0, and the second plan is a no-op. The
  http state backend needs `TF_HTTP_USERNAME=$ARM_CLIENT_ID TF_HTTP_PASSWORD=$ARM_CLIENT_SECRET` (cloud-policy-as-code sets them in
  `/etc/zsh/zshenv`; the pack's terminal Dockerfile must do the same).
- Step 2: ARM **PUT** (GET body, edited, read-only fields removed) changing tag `exposure` and the image to `dojo/hello:1.0` returns 200 and round-trips.
  R5 confirmed: `tofu show -json` of state still shows the old values. `plan -refresh-only` exits 0. **R5 correction:** in a
  refresh-only plan `planned_values.root_module` is **empty**; the refreshed cloud values are in `prior_state.values`
  (`resource_drift` has before/after). A normal plan's `planned_values` is the *desired* config (image changes force replace), so it is right for `enforce.py`
  and wrong for `drift.py`. Even a clean plan carries `resource_drift` entries (provider normalisation of computed fields): ignore it.
- Real shapes: `container` is a **list** of objects (`container[0].image`); `tags` is a map; `subnet_ids`/`zones` are `[]`. Sensitive values
  (`secure_environment_variables`) stay in `values`, flagged in `sensitive_values`.
- Step 3, **R4 decision: use `ip_address_type = "Private"` on `api`, no `subnet_ids`.** `plan` exits 0 (replace), `apply` succeeds, and GET returns
  `ipAddress.type = "Private"` (Dojo Cloud does not validate it). Real Azure would require `subnet_ids`: say so in the lab. Controls also use the
  `exposure` tag (`public`/`internal`), which round-trips too, so no fallback is needed.
- Step 4 tool fixes: `enforce.py` and `drift.py` pick the resource tree by shape (`enforce`: values, planned_values, prior_state;
  `drift`: values, prior_state, planned_values); `tf-attribute` and runtime keys accept dotted paths over lists (`container.image`, `tags.exposure`);
  `drift.py` flags UNMODELLED only for resource types the model maps (the resource group is plumbing); `add_control.py` defaults to `governance/controls/examples`.
  Checked: plan-pass and state pass, plan-fail fails SEC-PIN-01 (web on 1.0), refresh-drift reports image and exposure DRIFT.
  Not done: `paths.py` is unchanged; the control examples are not yet re-bound (AC-WP5); the compose adapter is untouched and unused (R12).

### AC-S4: the sample app model (paper; no stack)

Nodes (6 to 8): `customer` (actor), `idp` (system, logical), `waf` (logical), `web` (service, **deployed**), `api`
(service, **deployed**), `orders-db` (database, logical), `audit-log` (data-asset or service, logical). Relationships use
only protocols from the closed list (HTTPS, JDBC, TLS, TCP). One flow: "place order". `web` and `api` carry
`metadata: [{"runtime": {"terraform-address": "azurerm_container_group.web", ...}}]` with exactly the attributes AC-S3
proved round-trip. Controls in use (from the guide's 8): SEC-TLS-01, SEC-DATA-01 (`api`/db not public: `ip_address_type`
or tag), SEC-SECRET-01, SEC-PIN-01 (re-bound to `container.image` in the plan, `tf-attribute ... in ["dojo/hello:2.0"]`),
SEC-NET-01 (capstone), SEC-LAYER-01 (repo imports). SEC-AUTHN-01 and SEC-LOG-01 stay as repo `require-pattern` checks on
the sample source.

### AC-WP10 results (2026-12-11, locally, podman)

- `-n 5` fast bots: PASS, 5/5 bots, 0 skipped steps, 6.0 min.
- `-n 30` fast bots: FAIL. 18/30 bots done at the 15 min timeout; 5 bots skipped `step_aac_lab9_run` (failed 3 times).
  Cause not diagnosed (stack torn down by `test` before logs were read). Suspect the Dojo Cloud side: 30 students x 2
  container groups on `cloud-host` (`CLOUD_HOST_MEM_LIMIT` 3g, not sampled), plus runner queue (`RUNNER_MAX` defaults to 10).
- Peaks sampled every 20 s: `workshop_terminal` 1.70 GB of 6.44 GB, 444 pids; `workshop_runner_pool` 76 MB of 2 GB.
  Limits kept: `WEB_TERMINAL_MEM_LIMIT=6g`, `WEB_TERMINAL_PIDS_PER_STUDENT=70`, runner pool default 2g.
- Second `-n 30` (logs kept): 30/30 bots finished in 24.4 min, 20 skipped `step_aac_lab9_run`. Cause found in the bot log and
  cloud-api log: `tools/portal.sh` got HTTP 409 ("Another operation on this container group is in progress") because the
  terminal container was CPU-bound (170%, 8 cores shared by 30 `tofu`/`calm` users) and the cloud finished the create slowly.
  Fix: `portal.sh` waits and retries on 409 (up to 12 x 5 s). cloud-host peaked at about 250 MB and 700 pids, cloud-api 22 MB.
- After the fix, `-n 10` fast bots: PASS, 10/10, 0 skipped, 10.5 min. A third `-n 30` was not run (user decision); `-n 30` with
  the fix is untested.

## 6. Learning objectives

By the end a student can:
1. Read a CALM model and its diagram, and say what is trusted and what is not.
2. Write a model of a small system (nodes, relationships, a flow) that validates.
3. Write a control with a requirement schema, and watch a non-compliant design fail with an exact JSON path.
4. Start a design from a pattern and check one against it.
5. Gate a pull request on `validate`, then on repository checks, then on drift against OpenTofu output.
6. Explain what CALM can't check, and what has to complement it.

## 7. Labs

Each lab follows Topiary's format: goal, numbered steps, expected output (fences tagged `text`), checkpoints, and a
"You see | Cause / fix" table whose first cell is the backticked message (Sensei derives its table from those). Students use
`dojo prep N`, `dojo challenge start cN`, `dojo check cN`, `dojo sensei ...`, never the old names. No Start/Reset buttons.
Timings are estimates.

| Lab | Title | What students do | Needs | Min |
|---|---|---|---|---|
| 0 | Setup | Fork, clone, `dojo prep 0` (secrets, protect `main`, clone `governance/`), `calm --version` | WP3, WP4 | 10 |
| 1 | Read the room | Open the pre-rendered Topiary lab-stack model; find the trust boundaries and the nodes carrying "no internet, no docker.sock" | WP5 | 15 |
| 2 | Your first model | Nodes and relationships for the sample app (AC-S4). Validate and render | WP5 | 20 |
| 3 | Break it on purpose | Missing name, dangling relationship, a protocol outside the list. Read the error **path** | WP5 | 15 |
| 4 | Controls | Write a requirement schema; add its config; fail it; fix it. Then try to weaken a `security-team` schema and see why you can't push | WP3 | 20 |
| 5 | Patterns | `calm generate` from `governance/` pattern; fill placeholders; delete a required component; read the failure | WP3 | 20 |
| 6 | Views | A flow sequence diagram; highlight trust boundaries; a custom palette | S2 | 15 |
| 7 | The PR gate | `.forgejo/workflows/architecture.yml` runs `check.sh`; open a PR that violates a control; watch it fail; fix | WP0, WP6 | 25 |
| 8 | Enforcement in the repo | Bind a control to repo checks (forbidden pattern, layer import); plant a violation; CI reports file and line | WP6 | 25 |
| 9 | Drift against the cloud | Apply `infra/`; the model's `runtime` metadata must match the plan; a bot or the facilitator changes a tag or image out of band; the refresh-only plan (R5) fails the drift check | S3, WP7 | 25 |
| 10 | Capstone | "Find the uninspected path": internet, WAF, firewall, app, db with one bypass; write the `paths-must-traverse` rule; find and fix the bypass | WP8 | 25 |

Achievement challenges: c1 after lab 5 (fix a generated skeleton), c2 after lab 8 (find the planted secret), c3 after lab 9
(explain a drift), c4 after lab 10 (bypass hunt). **Live hook:** the guide's `models/topiary.architecture.json` models this
lab stack. Re-check it against `engine/docker-compose.yml` before lab 1 uses it; if it has drifted, regenerate it or drop it.
Don't let it become a second source of truth.

## 8. Phases and order

| Phase | Work packages | Gate |
|---|---|---|
| AC-P0 | Maintainer answers section 11 | **Done 2026-12-11**; waits only on the Q6 permission rule |
| AC-P1 | WP0 (S1 verify), WP1 (scaffold), then **in parallel** WP2 (terminal), WP3 (governance + hook), AC-S3 | S1 criteria met; `./dojo architecture-as-code --dry-run` passes; S3 fixtures in |
| AC-P2 | WP4 (prep), WP5 (labs 0-6), S2 | Labs 0-6 walk on a live stack by hand |
| AC-P3 | WP6 (CI + labs 7-8), WP7 (drift + lab 9) | Bot `--test 2 --fast` passes labs 0-9 |
| AC-P4 | WP8 (capstone + achievements), WP9 (slides, Sensei, FACILITATOR, docs) | `slide-overflow.sh` clean |
| AC-P5 | WP10 (class-sized run, browser check) | Section 10 |

Parallelism: WP2, WP3 and S3 touch different files and can run as three agents at once. Only one agent may run a **live
stack** at a time (one machine, one stack). Live-stack work is S1 criterion 6, S2, S3 and WP4 to WP10. Serialize it.

## 9. Work packages (the hand-off)

Rules for every package, and for every agent brief:
- Work on `feat/architecture-as-code-workshop` (branch it from `main` after `feat/aac-calm-runner-image` merges, or
  rebase it on that branch). Stage only your own files; never `git add -A`. Don't push or merge.
- **Don't edit `engine/`.** If a package seems to need it, stop and report.
- Build and start only through `./dojo`. Stack tests with bots use `--test N --fast` and wait on `~/.dojo-bot-done`.
- **Tear down: `./dojo stop` when the live check is done**, unless the brief says the user will check it in a browser.
- `python3 -B`; `rg`, not `grep`; tag every code fence with a language.
- Report: files changed, commands run with their exit codes, what was **not** tested. Keep it under 300 words.

### AC-WP0: verify AC-S1
Owns: `modules/runner-pool/pool/{Dockerfile,calm/}`, `modules/runner-pool/README.md` (add a "Node and CALM (optional)"
section next to the `JOB_TOOLS` text), `docs/modules.md` if it lists the runner-pool build args.
Steps: run section 5 AC-S1 criteria 1 to 7. Use plain `podman build` only for the throwaway tags `aac-spike:*` (the runner
image has no HEALTHCHECK to lose), then `podman rmi` them. Fix the Dockerfile if a criterion fails.
**Permission:** the session's auto-mode classifier blocked `podman build` on 2026-12-11. The user must allow it, or run
the build, before this package can start.
Accept: all seven criteria pass, with results recorded in section 5.

### AC-WP1: scaffold the pack
Owns: `workshops/architecture-as-code/{workshop.env,README.md,FACILITATOR.md(stub)}`, `compose/docker-compose.override.yml`,
`content/` skeleton.
Steps: run the section 3 scaffold. Copy `compose/docker-compose.override.yml` from cloud-policy-as-code (keep the
`cloud_pki`/`tofu_mirror` volumes, the `tofu-mirror-init` one-shot and the `cloud-api` runner_net aliases; read its header
comment) and set runner-pool build args:
`JOB_TOOLS: "tofu"`, `NODE_IMAGE: docker.io/library/node:26-alpine3.24@sha256:6f08a523443ddedf52941874c203475b0ad503e859ad70cb26ab8be9a517dbd5`, `CALM_CLI: "1"`.
Settle R6 (achievements). README records the guide commit, the Apache-2.0 licence, the FINOS credit (reuse the guide's
`NOTICE` wording) and "independent, not endorsed by FINOS".
Accept: `./dojo list` shows the pack; `./dojo architecture-as-code --dry-run` passes (manifests, pins).

### AC-WP2: terminal image
Owns: `workshops/architecture-as-code/compose/terminal/{Dockerfile,calm/,lab-prep(stub),tofurc,unpack-mirror.py,mirror.tf,disable-tofu-ls.py}`, `check-pins-sync.sh`.
Steps:
1. `ARG BASE=topiary/web-terminal:base` / `FROM ${BASE}`; no `ENTRYPOINT`.
2. Stage `FROM docker.io/library/node:26-bookworm-slim@sha256:<digest> AS node`. Resolve the digest once with
   `podman pull` + `podman image inspect --format '{{.Digest}}'` (the multi-arch index digest). Copy
   `/usr/local/bin/node` and `/usr/local/lib/node_modules/npm` into `/opt/node`, and link `node`/`npm`.
3. `npm ci --omit=dev --ignore-scripts` in `/opt/calm` from `calm/` (an identical copy of
   `modules/runner-pool/pool/calm/{package.json,package-lock.json}`). Link `calm`. `calm --version` must print 1.74.4.
4. OpenTofu, the provider mirror, `tofurc`, `TF_CLI_CONFIG_FILE`: copy tofu-basics/cloud-policy-as-code exactly (same
   versions; `check-tool-pins.sh` compares them repo-wide).
5. Mermaid `.vsix` (AC-S2) behind `command -v code-server`.
6. `check-pins-sync.sh`: `cmp` the two `calm/` lockfiles, and the tofu helpers against tofu-basics (copy
   cloud-policy-as-code's script).
Accept: `./dojo architecture-as-code --dry-run` passes; `sh workshops/architecture-as-code/check-pins-sync.sh` passes; on
a live stack `calm --version` and `tofu version` work in a student terminal with no network. Then `./dojo stop`.

### AC-WP3: governance repo and its start hook
Owns: `content/governance-repo/`, `compose/terminal/start.d/90-aac-governance.sh` (+ its `COPY` line in the Dockerfile; coordinate with WP2).
Steps:
1. `content/governance-repo/`: `schemas/*.requirement.json` and `schemas/enforcement.defs.json` from the guide's
   `controls/schemas/` (keep the `$id`s), `url-map.json` (adjust paths: they are relative to the map file),
   `patterns/sample-app.pattern.json` (AC-S4 nodes required, controls required with `contains`), `patterns/network.pattern.json`
   (capstone; guide `models/network/require-waf.pattern.json`), and `README.md` ("owned by security; open an issue").
   Patterns declare `nodes` **and** `relationships` (lint rule `pattern-has-nodes-relationships`). Avoid `prefixItems`
   unless order is meant (guide page 10).
2. The hook reads the content (bake it into the image under `/usr/local/share/aac/governance-repo/`). With the Forgejo admin
   login the same way `workshops/ctf-defend/compose/terminal/start.d/90-ctf-defend.sh` does (curl + netrc, admin API), it
   then: creates org `security-team` (visibility public) if missing; creates `aac-governance` (public) if missing; pushes the
   content only if the repo is empty; adds branch protection on `main` (no pushes except admins). It must be **idempotent**
   (`./dojo restart` runs it again) and must not print secrets. A failing hook stops the container, so handle "already
   exists" (409/422) as success.
3. Seed check: student `student1` can `git clone http://git-server:3000/security-team/aac-governance.git`, and `git push`
   is refused.
4. `content/governance-repo/tests/run.sh`: the guide's `controls/tests/run.sh`, adapted to these paths (16 checks).
Accept: on a live stack, step 3 holds for a student and the facilitator can push. `tests/run.sh` passes in the terminal.
Then `./dojo stop`.

### AC-WP4: `dojo prep`
Owns: `compose/terminal/lab-prep`, `content/solutions/lab0..lab10/`.
Steps: copy cloud-policy-as-code's `lab-prep` shape (`LAST_LAB`, `usage()`, source the library, `lab_arg "$@"`). `prep 0`:
save the `ARM_*` secrets on the fork, protect `main` (copy its `DELETE`+`POST branch_protections`), and clone
`security-team/aac-governance` into `governance/` (git-ignored). `prep N`: lay down `content/solutions/lab(N-1)/` so a late
student catches up. Steps are idempotent and only move forward.
Accept: on a live stack, `dojo prep 0` twice, then `dojo prep 5` and `dojo prep 9`, leave a fork that passes `./check.sh`.

### AC-WP5: sample repo and labs 0 to 6
Owns: `content/sample-repo/` (except `infra/` and `.forgejo/`), `content/lab/{README.md,lab0..lab6.md,cheat-sheet.md}`.
Steps: start from the guide's `templates/starter/` (`check.sh`, `architecture/`, `.gitignore` with `governance/`). Add
`tools/` (vendored `enforce.py`, `drift.py`, `paths.py`, `add_control.py`), a small `src/` (ui/api/db) matching the guide's
fixture style so lab 8 has real files, and `architecture/architecture.json` = lab 2's **starting** point (no answers;
AC-D7). `check.sh` points `-p`/`-u` at `governance/`. Labs per section 7, Sensei-friendly "You see | Cause / fix" tables
seeded from guide page 10.
Accept: walk labs 0 to 6 as a student on a live stack; every expected-output block matches what was printed.

### AC-WP6: CI gate, labs 7 and 8
Owns: `content/sample-repo/.forgejo/workflows/architecture.yml`, `content/lab/lab7.md`, `lab8.md`.
Steps: copy `pr.yml`'s shape from cloud-policy-as-code: `runs-on: host`, manual clone of `http://git-server:3000/${GITHUB_REPOSITORY}.git`, the `env` block (`ARM_*` from secrets, `SSL_CERT_FILE`, `TF_CLI_CONFIG_FILE: /providers/tofurc`). Add a clone
of `http://git-server:3000/security-team/aac-governance.git` into `governance/`, then `./check.sh`. On `pull_request`.
Lab 7 shows the gate; lab 8 binds repo checks. Slide and lab say plainly that the fork owner can edit the workflow (R10).
Accept: bot `--test 1 --fast` reaches a red then green PR check.

### AC-WP7: drift, lab 9
Owns: `content/sample-repo/infra/`, `tests/fixtures/` (from S3), `content/lab/lab9.md`, bot step for the out-of-band change.
Steps: use S3's results. `check.sh` gains `DRIFT=1` mode: `tofu plan -refresh-only -out=r.tfplan`, `tofu show -json`, then
`drift.py --terraform`. The out-of-band change for the bot copies tofu-basics' ARM PATCH/PUT.
Accept: bot `--test 1 --fast` sees drift fail, then pass after `tofu apply`. Then `./dojo stop`.

### AC-WP8: capstone and achievements
Owns: `content/lab/lab10.md`, `achievements/` (layout as cloud-policy-as-code: `catalog.json`, `labs/labN.json`,
`challenges/cN.json`, `seeds/`), `ACHIEVEMENTS.md`.
Steps: the network model with one bypass (guide `models/network/`). Challenges per section 7, verified with the existing
verbs (`file_contains` on `{user}/challenge-cN`; read `modules/achievements/README.md:129-150`). Answers only in
`challenges/cN.json` `answer`.
Accept: `dojo challenge start c1..c4` and `dojo check` pass for a correct answer and fail for a wrong one, on a live stack.

### AC-WP9: slides, Sensei, bots, facilitator guide, docs
Owns: `content/slides/presentation.md`, `sensei/{answers.json,patterns.json}`, `content/bots/steps.sh`, `FACILITATOR.md`,
the workshop row in `workshops/README.md`/`docs/workshops.md`, the RV39 entry in `ROADMAP.md`.
Steps: Marp deck from guide pages 1, 2, 4, 8, 12 plus the R10 honesty slide; `workshops/assets/slide-overflow.sh` clean.
Sensei patterns for `must be equal to constant`, `Mapped file does not exist`, `pattern-has-nodes-relationships`,
`must have required property`, `Direct URL loading is restricted`. Bots: `STEPS=( step_ensure_clone step_sync_main ... step_aac_lab0..10 step_wrap_round )`
like cloud-policy-as-code's `steps.sh:630-648`; mistakes in round 1 under `--fast`.
Accept: `./dojo test architecture-as-code -n 2` passes with no skips; overflow script clean; `./dojo stop`.

### AC-WP10: class-sized run
Run `./dojo test architecture-as-code -n 30`. Record runner-pool memory (`RUNNER_POOL_MEM_LIMIT` default 2g; one `calm`
Node process per job) and terminal memory, and set limits in `workshop.env`. Do a Playwright check of slides and one lab.
Then `./dojo stop`, and fill in section 10.

## 10. Definition of done

- `./dojo architecture-as-code --dry-run` and `sh .github/scripts/lint-repo.sh` pass.
- `./dojo test architecture-as-code -n 5` passes with no skipped steps, then `./dojo stop`.
- A real-stack browser check of the slides and at least one lab.
- `content/governance-repo/tests/run.sh` passes (16 checks) and the S3 fixtures' tests pass.
- `ROADMAP.md` RV39 removed and a line added to `RELEASES.md` only once verified. This plan frozen in `docs/archive/`.
- The PR says plainly what was and wasn't tested.

## 11. Maintainer decisions (answered 2026-12-11)

| # | Question | Answer |
|---|---|---|
| Q1 | AC-S1 option A: optional `NODE_IMAGE`/`CALM_CLI` in the shared runner Dockerfile | **Approved.** Merge once AC-WP0 passes |
| Q2 | Where governance lives | **Separate `security-team` org**, created and branch-protected by the pack's start hook (AC-D3) |
| Q3 | How to take the guide's tools | **Vendor at commit `b2c8283`** into the pack (AC-D10) |
| Q4 | Dojo Cloud footprint | **Two container groups (`web`, `api`)**, controls on `ip_address_type`, tags if AC-S3 shows Private needs a subnet. Cloud-api limits unchanged |
| Q5 | `WORKSHOP_ORDER` | **8**, after netlab-ansible |
| Q6 | Builds for agents | **The user adds a permission rule** for `podman build`/`./dojo`. Until it exists, WP0 and live-stack packages wait |

## 12. Risks

| Risk | Mitigation |
|---|---|
| Students bounce off JSON | Pair coders with non-coders in labs 1 to 3; ready-made snippets |
| Noisy validator messages | A Sensei pattern per known error; a "read the path, not the message" slide |
| Pre-1.0 upstream changes | Pinned lockfile; `./dojo test architecture-as-code` before each class; watch upstream releases |
| `--ignore-scripts` breaks a CLI feature | S1 criterion 4 exercises `generate` and `docify` |
| `Private` IP not accepted by the provider | S3 decides; the fallback is a tag-based control |
| Two-CG limit collides with lab experiments | Labs never create a third group; lab 9 uses exactly `web`, `api` |
| Fork owner edits the workflow | Said honestly (R10); controls are still out of reach |
| Class-size load on the runner pool | WP10 measures; raise `RUNNER_POOL_MEM_LIMIT` in `workshop.env` |
| Guide repo changes under the pack | Pinned commit, recorded in the pack README |
| Trademark or licence | Apache-2.0 both; "independent, not endorsed by FINOS"; Dojo Cloud keeps no Microsoft names |
