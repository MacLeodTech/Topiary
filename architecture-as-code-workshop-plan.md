# Architecture-as-Code workshop: plan

Status: **proposal, nothing built.** Written 2026-12-11. No file under `engine/`, `modules/` or `workshops/` has been touched,
and no spike below has been run inside Topiary yet. Decisions are numbered AC-D*, spikes AC-S*, phases AC-P*.
When the workshop ships, freeze this file in `docs/archive/` like the other plans, and add the open work to `ROADMAP.md`
under a new RV number (not allocated yet).

## 0. Sources

| What | Where |
|---|---|
| **Our guide, tools, control library and templates** (Apache-2.0, independent of FINOS) | https://github.com/fiddler110/architecture-as-code-guide |
| **Upstream project: FINOS Architecture-as-Code (CALM) and its CLI** (Apache-2.0) | https://github.com/finos/architecture-as-code |

Everything in this plan about CALM comes from the upstream repo and was tested with `@finos/calm-cli` **1.74.4** (schema release 1.2,
Node 22.18 or later). Everything described as "ours" (the enforcement runner, the control library, the starter) lives in the guide repo.
The guide repo's pages 1 to 8 and 12 are the source for the slides; its `docs/10-limits-and-gotchas.md` is the source for the Sensei error table.
The guide repo is public; this repo is private. Link to the guide from the workshop, do not copy Topiary internals into it.

## 1. The idea in one paragraph

Cloud-policy-as-code (workshop 6) teaches: *catch a bad change in the plan, enforce it in the cloud.* This workshop is the layer **above** it:
*write down what we intend to build, put the security rules inside that document, and let the pipeline prove the code still matches.*
Students write a small architecture as JSON (CALM: nodes, relationships, flows), attach **controls** (security-owned requirement schemas),
and then gate a pull request three ways: the **design** is valid (`calm validate` against a pattern), the **repository** obeys the design
(`enforce.py`: forbidden patterns, who may hold a privilege, who may import what), and the **cloud code** matches the design (a `tofu show -json` plan checked by the same controls).
The takeaway: *the architecture is a reviewed file, the controls cannot be weakened by the team that owns the code, and drift fails the build.*

It is deliberately honest about the limit: CALM checks that the *document* is well-formed and complete; our checks bind it to code.
It is not a scanner and not an auto-diagram tool. Guide page 1 ("what it is not") opens the talk.

## 2. Where it sits

Verified against `workshops/*/workshop.env` on 2026-12-11:

| Existing | Track | Order |
|---|---|---|
| git-fundamentals, dns-as-code, cert-autorenewal | education | 1, 2, 3 |
| tofu-basics | education | 4 |
| vault-fundamentals | education | 5 |
| cloud-policy-as-code | education | 6 |
| netlab-ansible | education | 7 |
| srx-terraform | technology (its own order, 1) | 1 |

| Setting | Proposed | Reason |
|---|---|---|
| Pack | `workshops/architecture-as-code/` | Matches naming |
| `WORKSHOP_TRACK` | `education` | tofu-basics and cloud-policy-as-code are both `education`. An earlier draft said `technology`; the files say otherwise |
| `WORKSHOP_ORDER` | `8` | Next free slot in `education`, after cloud-policy-as-code (its direct prerequisite in spirit) |
| `MODULES` | `dojo-cloud runner-pool sensei` | Practice cloud, CI, help (same as cloud-policy-as-code) |
| Prerequisites | git-fundamentals, tofu-basics; cloud-policy-as-code recommended | PR workflow, `tofu show -json` fluency |
| Length | about 3½ h (talk 30 min, labs about 3 h) | Between tofu-basics (about 2¼ h) and cloud-policy-as-code |
| Workflow | Fork workflow (`FORGEJO_FORK_WORKFLOW=1`) | Like tofu-basics and cloud-policy-as-code: each student forks a `platform-team` repo |
| Pack kind | Content, modules and its own terminal Dockerfile | `docs/authoring.md` |

Scaffold with `./dojo new-workshop architecture-as-code --title "Architecture as Code" --modules "dojo-cloud runner-pool sensei" --terminal`,
then `./dojo architecture-as-code --dry-run`. (Command is from `docs/authoring.md`; not run.)

## 3. Decisions

| ID | Decision | Why |
|---|---|---|
| AC-D1 | **Use the upstream CALM CLI as is** for `validate`, `generate`, `docify`. Do not fork it | Students learn the real tool; upstream is Apache-2.0 and actively developed |
| AC-D2 | **Our enforcement layer stays Python** (`tools/enforce.py`, `drift.py`, `paths.py` from the guide repo) | The terminal image already has `python3`, and the runner bakes `python3`; no new runtime for these |
| AC-D3 | **Governance (patterns, control schemas, url-map) lives in a separate repo owned by "security"** (`platform-team/aac-governance`), read-only for students | Students *cannot* weaken a control. That is the lesson of labs 4 and 7. Forgejo supports several repos and branch protection |
| AC-D4 | **The sample app runs on Dojo Cloud container groups**, not on VMs, web apps or databases | Dojo Cloud implements `Microsoft.ContainerInstance/containerGroups` and resource groups (and one storage-account path). A VM/web-app/database model would promise resources that do not exist. Model "database" as a container, as tofu-basics does |
| AC-D5 | **Pin everything**: CLI 1.74.4, schema 1.2, a lockfile with integrity hashes, a sha256-verified tarball in the Dockerfile | Student terminals have no internet and tools are pinned and sha256-verified. The CLI is pre-1.0 in behaviour and changes often |
| AC-D6 | **Control URLs resolve through a url-map**, never the network | `calm validate` is proven offline with a url-map; `docify` logs loader errors for `calm.finos.org` URLs (output still produced) |
| AC-D7 | **No answers in labs.** Challenge answers live in `achievements/` | Topiary rule |
| AC-D8 | **Nothing under `engine/` is edited.** The one shared change (an optional Node stage and build arg in the runner Dockerfile, AC-S1) is under `modules/runner-pool/` and needs the maintainer's approval before it is made | Topiary rule: ask before editing `engine/`; the runner pool is shared |

## 4. Spikes (do these before writing any lab)

Each spike says what is already known and what is not. Order matters: AC-S1 decides the shape of labs 7 to 9.

### AC-S1: getting `calm` into the terminal and the CI runners (highest risk)

Known:

| Fact | Source |
|---|---|
| The CLI needs Node 22.18 or later; our install is about 300 MB of `node_modules` | measured in the guide repo |
| The terminal image is Debian bookworm-slim, tools pinned and sha256-verified | `engine/web-terminal/Dockerfile` |
| The runner image is **Alpine**; `JOB_TOOLS` copies **static binaries** from the terminal image and fails the build if one does not run | `modules/runner-pool/pool/Dockerfile` (the `JOB_TOOLS doesn't run on Alpine` check) |
| Runners already bake `python3` and `py3-flask` | same file |
| Validation incl. pattern and control checks **works with networking disabled** | tested in a container, 2026-12-11 |

`calm` is a Node program, not a static binary, so `JOB_TOOLS` cannot carry it as it stands.

**Which CI is this about?** Only the **Forgejo runners inside the lab** (the `runner-pool` module): the CI that students trigger by opening a PR in their Forgejo fork.
Topiary's own repo CI (`.github/workflows/`, GitHub-hosted `ubuntu-24.04`) is a different system. It already has Node and needs nothing here, beyond running the pack's dry run and unit tests.

**A per-workshop runner image already exists.** `modules/runner-pool/compose.yml` tags the image `topiary/runner-pool:${WORKSHOP_SLUG}`, dojo derives the tag from the build inputs, and each overlay sets its own build args
(cloud-policy-as-code sets `JOB_TOOLS: "tofu opa conftest"`). So "a special runner image for this workshop" is the normal mechanism, not a new pool, and other workshops' runners do not change.
A second, separate runner image would mean a second pool and label (jobs run in the supervisor's own container, the `host` label), which is far more work. It is not recommended.

| Option | Pros | Cons |
|---|---|---|
| **A. Per-workshop runner image with Node copied from a digest-pinned `node:*-alpine` stage, plus the pinned CLI installed at build time** | Real `calm` in terminal and CI; same musl libc as the runner (no glibc surprises); `engine/presentation/Dockerfile` already pins `node:26-alpine3.24@sha256:...`, so the pin is reused and `check-pins` keeps it consistent; only this workshop's runner image grows | Needs one small, additive change to the shared `modules/runner-pool/pool/Dockerfile` (a new optional build arg, default empty, no effect on other packs). **Ask the maintainer first** |
| A2. `apk add nodejs` in the runner | Smallest diff | The version depends on the Alpine release under the pinned runner base, and must reach 22.18 or later: **not checked**. Less reproducible than a digest-pinned stage |
| B. Single-file executable of the CLI (Node SEA or a bundler) | Fits `JOB_TOOLS` | The CLI loads templates and widgets from disk; unproven; fragile on each upgrade |
| C. Terminal has real `calm`; CI runs Python equivalents (`jsonschema` over the same patterns and controls, plus our checks) | No runner change at all | Two implementations can disagree; loses CALM's lint rules unless reimplemented |
| D. CI runs only the Python checks; `calm validate` is a pre-push step | Smallest change | Students can skip it; weak PR-gate story |

**Recommendation: option A.** Mechanism, to confirm in the spike:
1. The runner Dockerfile gains an optional stage and arg (for example `ARG EXTRA_IMAGE=` with the node pin supplied by this workshop's overlay) that copies the `node` binary and its libraries, plus a prebuilt `/opt/calm` (from `npm ci` against the guide repo's `cli/package-lock.json`, integrity hashes verified), and puts a `calm` wrapper on `PATH`.
   The default must be a no-op so every other pack's image is byte-for-byte unchanged.
2. The workshop overlay sets the arg, exactly as cloud-policy-as-code sets `JOB_TOOLS`.
3. The terminal image installs the same Node and the same locked CLI, so both run identical versions.
4. Runtime stays offline: the build has internet (like every other pin); students and jobs do not.

Fallback: **option C** if the maintainer refuses any change to the shared Dockerfile.

Exit criteria: in a runner container with no network, `calm validate -p <pattern> -a <arch> -u <url-map> --strict` exits 0 on the sample and non-zero on a planted violation;
the other packs' runner image hashes are unchanged (dojo's `--dry-run` reports "unchanged"); the added image size and per-validate start-up time are recorded.
Already tested in the guide repo: validation with networking disabled (Node 26).

### AC-S2: seeing diagrams without a browser tool

The base VS Code image deliberately omits Mermaid. `docs/authoring.md` and `engine/web-terminal-vscode/vscode-extensions.md` describe the supported route:
a per-workshop terminal Dockerfile installs `bierner.markdown-mermaid` from a pinned, sha256-verified `.vsix` (the Dockerfile's example block has `<version>` and `<sha256>` placeholders to fill).
That leaves the base image alone. Plan: CALM's docify and `calm generate` emit Mermaid in markdown, which previews in the editor. Fallbacks: pre-rendered PNGs in the lab content, or serve docify output through the presentation server.
**Not tested.** Exit criterion: a student opens a model's rendered page in the terminal's editor and sees the diagram with no internet.

### AC-S3: the Terraform drift adapter against real `tofu show -json`

`tools/drift.py` and the `tf-attribute` check have only been run against a **hand-written fixture** (the guide repo has no `tofu`). Dojo Cloud is the ideal place to test them.
Write a small tofu config for the sample app, apply it to Dojo Cloud (as tofu-basics does), run `tofu show -json`, run the adapter, and fix it for the real shape
(module nesting, `values` versus `planned_values`, sensitive values). Exit criterion: one passing and one failing real plan checked in `content/sample-repo/tests/`.

### AC-S4: the sample app model

Six to ten nodes, all expressible as Dojo Cloud container groups behind a resource group (AC-D4). Check `modules/dojo-cloud/cloud-api` for what a container group accepts
before promising any lab attribute (for example public IP, ports, environment variables). A control such as "database not publicly reachable" must map to an attribute Dojo Cloud really stores.

## 5. Learning objectives

By the end a student can:
1. Read a CALM model and its diagram, and say what is trusted and what is not.
2. Write a model of a small system (nodes, relationships, a flow) that validates.
3. Write a control with a requirement schema, and watch a non-compliant design fail with an exact JSON path.
4. Start a design from a pattern and check one against it.
5. Gate a pull request on `validate`, then on repository checks, then on drift against OpenTofu output.
6. Explain what CALM cannot check, and what has to complement it.

## 6. Labs

Each lab follows Topiary's format: goal, numbered steps, expected output, checkpoints, and a "You see | Cause / fix" table whose first cell is the backticked message
(Sensei derives its error table from those). Timings are estimates.

| Lab | Title | What students do | Min |
|---|---|---|---|
| 0 | Setup | Fork, clone, `dojo prep 0`, `calm --version` | 10 |
| 1 | Read the room | Render the Topiary lab-stack model; find the trust boundaries; find the nodes carrying "no internet, no docker.sock" | 15 |
| 2 | Your first model | Nodes and relationships for the sample app on Dojo Cloud. Validate, render | 20 |
| 3 | Break it on purpose | Missing name, dangling relationship, a protocol outside the list; read the error path | 15 |
| 4 | Controls | Write a requirement schema (TLS minimum, or "database not public"); add a config; fail it; fix it | 20 |
| 5 | Patterns | `calm generate` a skeleton from the governance repo's pattern; fill placeholders; delete a required component; read the failure | 20 |
| 6 | Views | A flow sequence diagram; highlight trust boundaries; a custom palette | 15 |
| 7 | The PR gate | A Forgejo workflow runs `calm validate`; open a PR that violates a control; watch it fail; fix | 25 |
| 8 | Enforcement in the repo | Bind a control to repository checks (forbidden pattern, who may hold a privilege); plant a violation; CI reports file and line | 25 |
| 9 | Drift against the cloud | Model the Dojo Cloud resources; compare with `tofu show -json`; the facilitator or a bot changes a resource out of band | 25 |
| 10 | Capstone | "Find the uninspected path": a mini network (internet, WAF, firewall, app, db) with one bypass; write the path rule, find and fix the bypass | 25 |

Achievement challenges (`dojo challenge start cN` / `dojo check cN`) fit labs 5, 8, 9 and 10.

**Live hook:** `models/topiary.architecture.json` in the guide repo already models this lab stack (gateway, allocator, web-terminal, git-server, networks). It was written from the docs and compose files at one point in time, so
re-check it against `engine/docker-compose.yml` before using it in lab 1, and do not let it become a second source of truth: if it drifts, regenerate it or retire the lab.

## 7. Reusable material (all in the guide repo)

Repository: https://github.com/fiddler110/architecture-as-code-guide

| Asset (path in the guide repo) | Use in the pack |
|---|---|
| `tools/enforce.py` (7 check types: `forbid-pattern`, `require-pattern`, `forbid-file`, `compose-socket-holders`, `compose-images-pinned`, `tf-attribute`, `paths-must-traverse`) | Lab 8; CI step |
| `tools/drift.py` | Lab 9 (needs AC-S3) |
| `tools/paths.py` | Lab 10 capstone |
| `tools/add_control.py` | Labs 4 and 8 (attach a tested control to a node) |
| `controls/schemas/*.requirement.json`, `controls/url-map.json` | Seed for `platform-team/aac-governance` (8 controls: TLS, data, authn, secret, log, net, layer, pin). Security-owned schemas pin mandatory checks with JSON-Schema `contains`, so a team cannot empty them |
| `controls/tests/run.sh` | Regression test to run in the pack's tests (16 checks) |
| `templates/init.sh`, `templates/starter/` | The `content/sample-repo/` starting point, including `check.sh` and the CI workflow (adapt `.github/workflows` to `.forgejo/workflows`) |
| `docs/01` to `docs/08`, `docs/12`, `docs/10-limits-and-gotchas.md` | Slide and lab text; Sensei patterns |
| `docs/13-topiary-workshop-design.md` | The earlier design this plan supersedes (it predates the corrections in section 2 and AC-D4) |

Pull a **pinned commit** of the guide repo into the pack (copy the files you use, record the commit hash and licence in the pack's README), rather than cloning at build time: student terminals have no internet and the guide is under active change.
Credit upstream FINOS in the pack's README (the guide repo's `NOTICE` has wording to reuse).

From Topiary: Forgejo (PRs, `.forgejo/workflows`), the runner pool, Dojo Cloud and its offline provider mirror (as in tofu-basics), the conftest-in-CI pattern from cloud-policy-as-code, Sensei, achievements, and demo bots (`content/bots/steps.sh`, tested with `--test N --fast`).

## 8. Pack contents to author

| File | Content |
|---|---|
| `workshop.env` | Name, description, `education`, order 8, duration, `FORGEJO_ORG`/`REPO`, `FORGEJO_FORK_WORKFLOW=1`, `MODULES`, overlay path |
| `README.md` | Technical reference |
| `FACILITATOR.md` | Run of show, honest status, timing table, troubleshooting |
| `content/slides/presentation.md` | Marp deck (guide pages 1, 2, 4, 8, 12). Keep each slide within 16:9 and run `workshops/assets/slide-overflow.sh` |
| `content/lab/README.md`, `lab0.md` to `lab10.md`, `cheat-sheet.md` | Labs |
| `content/sample-repo/` | App source, `architecture/` model, tofu config, `.forgejo/workflows/architecture.yml`, `tests/` |
| `content/governance-repo/` | Patterns, requirement schemas, url-map (seeded into `platform-team/aac-governance`, read-only for students) |
| `compose/terminal/Dockerfile` | Pinned Node and `@finos/calm-cli`, Mermaid `.vsix`, tools |
| `compose/docker-compose.override.yml` | Runner tool wiring |
| `content/bots/steps.sh` | Bot that performs a full run for `--test` |
| `achievements/` | Challenges for labs 5, 8, 9, 10 |
| `sensei/answers.json`, `patterns.json` | Known errors: `must be equal to constant`, `Mapped file does not exist`, `pattern-has-nodes-relationships` (guide page 10) |
| `tests/` | Scripted lab tests |

## 9. Phases

| Phase | Work | Gate |
|---|---|---|
| AC-P0 | Maintainer review of this plan; answer the open questions in section 11 | Go / no-go; runner image change approved or refused |
| AC-P1 | AC-S1 (packaging) and AC-S3 (real tofu output). About half a day each | Option A or C chosen; real plan fixtures checked in |
| AC-P2 | AC-S2, AC-S4; scaffold the pack; labs 0 to 6 (no CI needed) | `./dojo architecture-as-code --dry-run` passes |
| AC-P3 | Labs 7 to 9 (CI, enforcement, drift) | Bot run `--test 9 --fast` passes |
| AC-P4 | Capstone, bots, achievements, slides, facilitator guide, Sensei patterns | `--test` full run; `slide-overflow.sh` clean |
| AC-P5 | Class-sized run; real-stack browser check of slides and one lab | Done criteria in section 10 |

## 10. Definition of done (Topiary's own rules)

- `./dojo architecture-as-code --dry-run` and `sh .github/scripts/lint-repo.sh` pass.
- A bot run `--test 5 --fast` passes, then `./dojo stop`.
- A real-stack browser check of the slides and at least one lab ("done when verified against a real stack").
- `ROADMAP.md` entry deleted and a line added to `RELEASES.md` only once verified.
- Work on a feature branch (suggested: `feat/architecture-as-code-workshop`); nothing under `engine/` edited without asking.
- Say plainly in the PR what was and was not tested.

## 11. Open questions for the maintainer

1. May `modules/runner-pool/pool/Dockerfile` gain one optional, default-off build arg and stage so this workshop's runner image can carry Node and the pinned CLI (AC-S1 option A)? If not, go straight to option C.
2. Is a separate read-only governance repo acceptable in the Forgejo seed (AC-D3), or should it stay inside the sample repo?
3. Should the pack vendor the guide's tools at a pinned commit (recommended) or should the tools move into a Topiary module?
4. Which Dojo Cloud attributes are safe to promise in labs 4 and 9 (AC-S4)?
5. Is `WORKSHOP_ORDER=8` right, or should this sit directly after cloud-policy-as-code and renumber netlab-ansible?

## 12. Risks

| Risk | Mitigation |
|---|---|
| Students bounce off JSON | Pair coders with non-coders in labs 1 to 3; ready-made snippets; schema-aware editor if it can be baked in (untested) |
| Noisy validator messages | A Sensei pattern per known error; a "read the path, not the message" slide |
| Pre-1.0 upstream changes | Pinned CLI and schema; `./dojo test architecture-as-code` before each class; watch https://github.com/finos/architecture-as-code releases |
| Two implementations disagree (option C) | One shared set of schemas and url-map; the same fixtures run through both in the pack's tests |
| Class-size load | Node start-up per validate is light; test class-sized, as other packs do |
| "Isn't this a scanner?" | Open with guide page 1; make lab 9 show exactly where the design and reality gap is |
| Guide repo changes under the pack | Vendor a pinned commit; record it in the pack README |
| Trademark / licence | The guide and CALM are Apache-2.0. Say the workshop is independent and not endorsed by FINOS. "Dojo Cloud" stays Azure-inspired (no Microsoft names) |
