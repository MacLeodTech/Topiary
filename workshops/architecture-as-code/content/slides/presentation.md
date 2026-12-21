---
marp: true
theme: default
paginate: true
size: 16:9
html: true
style: |
  @import url('assets/themes/presentation.css');
footer: '[&larr; Hub](index.md) &nbsp;|&nbsp; Architecture-as-Code'
---

<!-- _class: lead -->
<!-- _paginate: false -->
<!-- _footer: "[&larr; Hub](index.md)" -->

# Architecture-as-Code

## Write the design down, put the rules inside it, and let the pipeline prove the code still matches

Builds on Git Fundamentals and OpenTofu Basics. Cloud Policy as Code is recommended first.

**Talk ~35 min · Labs 0-10 ~3 h · about 3½ hours total**

<!--
Timing. The talk is about 35 minutes: Part 1 ~9, Part 2 ~9, Part 3 ~9, Part 4 ~6, close ~3. That is my estimate from the slide count, not a measured run. Labs are about 3 hours (the lab README has the per-lab minutes).

One sentence to say out loud: "Today the architecture is a reviewed file, the rules live where the team cannot weaken them, and a pull request fails when the code stops matching."
-->

---

## Today

1. **Part 1:** What CALM is, and what it is not
2. **Part 2:** The model, controls and patterns
3. **Part 3:** The gate: design valid, repository obeys, cloud matches
4. **Part 4:** Drift, and the honest limits

By the end you can:

- Read a model and its diagram, and say what is trusted
- Write a model that validates, and a control that fails it with an exact path
- Gate a pull request on the design, the repository and the cloud code
- Explain what CALM cannot check

<!-- About 1 minute. These are the six learning objectives from the plan, compressed. The labs follow the same order as the Parts, so what they hear is what they do next. -->

---

<!-- _class: section-title -->

# Part 1

## What CALM is, and what it is not

<!-- Short. Open with the disappointment list, because the tool is easy to oversell. -->

---

## What is CALM?

**CALM** (the *Common Architecture Language Model*) is an open standard, run by FINOS, for writing an architecture as **structured text** instead of a drawing.

- You list the **parts** of a system and how they **connect**
- You attach **rules** to those parts
- A command-line tool (`calm`) reads the file and tells you, exactly, what is wrong

No CALM or cloud experience is needed today. You need to be able to edit a text file and run a command.

<!-- About 1 minute. Say it plainly: it is a file format plus a checker. FINOS is the Fintech Open Source Foundation, part of the Linux Foundation. Nothing in this workshop needs an account with them. -->

---

## Six words for the next hour

| Word | Plain meaning |
| --- | --- |
| **Node** | A box in the design: a service, a database, a person |
| **Relationship** | An arrow between two nodes, with a protocol (HTTPS, JDBC) |
| **Control** | A rule that applies to a node ("data must be private") |
| **Pattern** | A template for a whole design that yours must fit |
| **Gate** | A check that must pass before a change is accepted |
| **Drift** | The real system no longer matches what was written down |

<!-- About 1 minute. Come back to this slide whenever someone looks lost. A longer glossary is the last slide. -->

---

## What CALM is not

| It is not | Because |
| --- | --- |
| A drawing tool | You edit text. Diagrams are generated from it |
| A live scanner | `calm validate` checks the *written* design, not servers or clouds |
| A policy tool | Policy tools check real configuration. CALM says *which* control applies where |
| Finished | The CLI is 1.74; the Hub, VS Code extension and validation server are below 1.0 |

> **"CALM validated" means "the design document is compliant". It does not mean "production is compliant".**

<!-- About 2 minutes. Say this before anything else, then keep coming back to it. Source: guide page 1. CALM is an open standard run by FINOS (a Linux Foundation project); this workshop uses its real CLI, version 1.74.4. The guide we teach from is independent and is not endorsed by FINOS. -->

---

## The problem

- The diagram says the database is reachable only from the API. Someone adds a reporting tool that connects directly. Nobody updates the diagram
- The standard says "all connections use TLS". A reviewer checks that once, by eye, at design time
- A new joiner cannot tell which diagram is current

Architecture documents describe what someone *intended* two years ago.

> Write it as structured text that people **and** programs can read. That is all "Architecture-as-Code" means.

<!-- About 2 minutes. Ask who has seen a diagram that was wrong the day after it was drawn. The idea is the same as policy as code from the earlier workshop, one layer up: there the thing in git was a rule, here the thing in git is the design. -->

---

## Three questions, three artefacts

| Question | CALM's answer | Analogy |
| --- | --- | --- |
| **What is the system?** | The **model**: nodes, relationships, flows | The floor plan |
| **What must be true of it?** | The **rules**: controls and patterns | The building code |
| **Is it true?** | The **checks**: validate, enforce, drift | The inspector |

- Most teams already have a floor plan. CALM adds the code and the inspector, in a form a computer applies on every change
- Today you build all three, and wire the inspector into a pull request

<!-- About 1 minute. This is the table from guide page 1. The rest of the talk fills in the third row. -->

---

## The system you will model

```text
Customer --HTTPS--> WAF --HTTPS--> Web --HTTPS--> API --JDBC--> Orders DB
                                                   |--HTTPS--> Identity provider
                                                   `--TLS----> Audit log
```

- You start with just *Customer* and *API*, and grow it lab by lab
- A **WAF** (web application firewall) filters web traffic before it reaches the app
- Only **Web** and **API** are really deployed; the rest are modelled only
- Every arrow is a **relationship**; every box a **node**

<!-- About 1 minute. This is the finished model from lab 9. Students begin lab 1 with three nodes (the system itself, a customer and the API) and add the rest. JDBC is the protocol applications use to talk to a SQL database. Keep this on screen while you explain the three questions. -->

---

<!-- _class: section-title -->

# Part 2

## The model, controls and patterns

<!-- Labs 1 to 6. This is the vocabulary part. Every later slide uses these words. -->

---

## One file: nodes and relationships

```json
{
  "nodes": [
    { "unique-id": "web", "node-type": "service",
      "name": "Web", "description": "Public front end" },
    { "unique-id": "api", "node-type": "service",
      "name": "API", "description": "Order API" }
  ],
  "relationships": [
    { "unique-id": "web-to-api",
      "relationship-type": { "connects": {
        "source": { "node": "web" },
        "destination": { "node": "api" } } },
      "protocol": "HTTPS" }
  ]
}
```

<!-- About 2 minutes. Nodes are the boxes, relationships the arrows, a flow is an ordered story over relationships (place an order). In the labs the model has about seven nodes, but only web and api are deployed: the others (customer, identity provider, WAF, database, audit log) are modelled and carry no runtime metadata, so the drift check skips them. The protocol must come from a closed list; that is lab 3. -->

---

## Five layers, one question each

| Layer | Question | Today |
| --- | --- | --- |
| **Describe** | What is the system? | Labs 1, 2 |
| **Constrain** | What must be true? | Labs 4, 5 |
| **Check** | Is it right, has it moved? | Labs 7 to 9 |
| **Show** | How do people see it? | Lab 6 |
| **Share** | Where is it kept? | The Hub: not today |

- You can use the lower layers without the upper ones
- *Architecture* = one system. *Governance* = what any system must satisfy. Different owners

<!-- About 1 minute. From guide page 2. The two kinds of document matter for the rest of the talk: the project team writes the architecture, the security team writes governance, and they should not live in the same repo. -->

---

## Controls: two halves, two owners

```json
{
  "properties": {
    "control-id":     { "const": "SEC-TLS-01" },
    "min-tls-version": { "enum": ["1.2", "1.3"] }
  },
  "required": ["control-id", "min-tls-version"]
}
```

- **Requirement schema**: what must be stated. Owned by **security**
- **Config**: how this node meets it. Owned by **the project team**
- `calm validate` checks the config against the schema
- `const` = exact value, `enum` = one of a list, `required` = must exist

<!-- About 2 minutes. The schema shown is a trimmed requirement. A schema uses const to pin a value, enum to list allowed ones, required to demand a field. Make the control id const so a typo fails instead of silently citing nothing. Lab 4 has them write one. -->

---

## Read the path, not the message

```text
ERROR control-requirement-validation: must be equal to constant
  path: /nodes/api/controls/tls/requirements/0/config/min-tls-version
```

- The message text is noisy and repeats. **The path is the answer**
- It names the node, the control and the field
- Exit code 1, so a pipeline can fail on it

<!-- About 2 minutes. Lab 3 is "break it on purpose" and lab 4 repeats it with a control. Other messages they will meet: "Mapped file does not exist" (a url-map path is wrong; paths are relative to the map file) and "Direct URL loading is restricted" (the CLI refuses the network, which is right: control URLs end in .invalid and resolve only through the url-map). Sensei knows all of these: dojo sensei. -->

---

## Patterns: a shape to start from

```text
calm generate -p governance/patterns/sample-app.pattern.json
```

- A pattern is a schema for a whole architecture: required nodes, wiring and controls
- `generate` writes a skeleton full of `[[ PLACEHOLDERS ]]`. It fails validation until you fill them in. That is intended
- `validate -p pattern -a architecture` checks yours against it

| A pattern can | A pattern cannot |
| --- | --- |
| Require parts and controls | **Forbid** things ("no direct route to the database") |

<!-- About 2 minutes. Lab 5. The "cannot forbid" row is the reason Part 3 has an enforcement layer: forbidden things need a different check. Mention that prefixItems is positional, so patterns that fix many ids become naming standards. -->

---

<!-- _class: section-title -->

# Part 3

## The gate: three checks, one script

<!-- Labs 7 and 8. This is the centre of the workshop. -->

---

## Three claims, three checks

| Claim | Check | Tool |
| --- | --- | --- |
| The **design** is valid | Schema, pattern, control configs | `calm validate` |
| The **repository** obeys the design | Forbidden patterns, who holds a privilege, layer imports | `enforce.py` |
| The **cloud code** matches the design | The plan satisfies the same controls; refreshed state matches the model | `enforce.py`, `drift.py` |

- `./check.sh` runs all of it: locally and in CI
- **`check.sh` is the one gate.** The pipeline runs the same script you run, so they cannot disagree

<!-- About 2 minutes. The names "enforce.py" and "drift.py" are Python scripts from the guide, not part of CALM. They use only the standard library. The CALM CLI is pinned at 1.74.4 and is in the student terminal and the CI runner image, so nothing needs the internet. -->

---

## Controls that check the code

```json
"enforcement": [
  { "check": "forbid-pattern",
    "paths": ["src/ui/**/*.py"],
    "regex": "^\\s*(from|import)\\s+db\\b",
    "message": "UI must not import the database layer" }
]
```

- The binding sits **inside the control config**, so it is part of the design
- A violation reports the control ID, **file and line**
- Good for invariants: layer boundaries, forbidden imports, who may hold a secret
- Not a code analyser. It matches text

<!-- About 2 minutes. Lab 8: plant a violation, watch CI name the file and line. Checks: forbid-pattern, require-pattern, and the plan checks. For deeper rules bind the control to a real analyser instead (Semgrep, import-linter, Conftest); that is a design suggestion, not something we run. -->

---

## Who can weaken a control?

```text
 platform-team/architecture-as-code   <- your fork: you can edit everything
 security-team/aac-governance         <- schemas, patterns, url-map: you can read, not push
```

- The security team's requirement schema pins the **mandatory** checks
- Edit your config to weaken one and `calm validate` fails
- Edit the schema itself and you cannot: **you are not a member of `security-team`**
- `dojo prep 0` clones it read-only into `governance/`

<!-- About 2 minutes. Lab 4 ends with them trying to push a weakened schema and seeing it refused. The separate org is deliberate: this lab platform gives every student write access to the workshop's own org, so governance had to live elsewhere. -->

---

## The PR gate

```yaml
name: architecture
on: [pull_request]
jobs:
  check:
    runs-on: host
    steps:
      - uses: actions/checkout@v4
      - run: ./check.sh
```

- Workflow `architecture`, job `check`; make it a **required status** on `main`
- Lab 7: open a PR that violates a control, watch it fail, fix it, watch it pass
- Rollout in real life: report only, then block on validate, then block on drift

<!-- About 2 minutes. Real rollout advice from the guide: month 1 report only, month 2 block on validate, month 3 block on drift, so teams learn what fails before it blocks them. -->

---

## One change, start to finish

1. You **fork** the project repository and edit the model on a branch
2. You open a **pull request** (a request to merge your change into `main`)
3. The pipeline runs `./check.sh`, the same script you ran locally
4. It fails with a **file, line and control ID**, or it passes
5. You fix it and push; the check runs again. A reviewer merges when green

> The same check in three places: your terminal, the pull request, and the cloud code.

<!-- About 1 minute. For anyone new to pull requests: this is the ordinary Git review flow from the Git Fundamentals workshop, with one new step, an automatic check. A fork is your own copy of a repository. -->

---

## The honest limit: the workflow is yours

- You own your fork, **including `.forgejo/workflows/`**
- You can edit the workflow, or delete the gate step, and open a PR anyway
- What you **cannot** change is the controls: they live in `security-team`

| Out of the team's reach | Within the team's reach |
| --- | --- |
| Requirement schemas, patterns, url-map | The workflow file |

> A gate is only as strong as who may change it. In production, run the gate from a protected, central workflow.

<!-- About 2 minutes. Be plain about it: this is a known gap in this workshop, the same one cloud-policy-as-code has, and it is not fixed here. The controls cannot be weakened; the workflow can be edited by the fork's owner. In a real organisation you would use a required, centrally owned pipeline, or branch protection that the team cannot change. Do not let the room walk away thinking the fork is a security boundary. -->

---

<!-- _class: section-title -->

# Part 4

## Drift, and the honest limits

<!-- Lab 9, the capstone, then close. -->

---

## What is drift?

- You wrote down a design and deployed it. Weeks later, someone fixes a problem **by hand** in the cloud console
- The cloud now differs from the code and from the design. Nobody wrote it down
- That gap is **drift**. It is how "the diagram says private" becomes "it is actually public"

> To catch drift, the check has to *ask the cloud*, not just read your files.

<!-- About 1 minute. Plain-language set-up for the next two slides. State is OpenTofu's record of what it last deployed; it can be stale if someone changes the cloud afterwards. -->

---

## Binding the model to the cloud

```json
"metadata": [ { "runtime": {
  "terraform-address": "azurerm_container_group.web",
  "container.image": "dojo/hello:2.0",
  "tags.exposure": "public" } } ]
```

- Only `web` and `api` are deployed, so only they carry `runtime`. Logical nodes carry none, and drift skips them
- `drift.py` compares the model with OpenTofu output and reports `MISSING`, `UNMODELLED`, `DRIFT`
- It checks a short list of attributes you chose. An untracked property cannot drift-alert

<!-- About 2 minutes. The attributes shown round-trip in Dojo Cloud: image, tags and ip_address_type. Dojo Cloud has a hard limit of two container groups per student, which is why only two nodes are deployed. -->

---

## The drift story

1. You apply `infra/`. The model, plan and cloud agree
2. Out of band, a bot or the facilitator changes a **tag** and the **image** in the cloud
3. `tofu show -json` of state still shows the **old** values. It reflects your last apply
4. Run a refresh-only plan instead:

```text
tofu plan -refresh-only -out=r.tfplan
tofu show -json r.tfplan > refresh.json
```

5. In that JSON, `planned_values` is **empty**. The refreshed cloud values are in **`prior_state.values`**
6. `drift.py` reads them, and the check fails

<!-- About 3 minutes. Lab 9. This corrects a common assumption. Show it live if you can: the plain state is stale, which is exactly why a naive check says everything is fine. The refresh-only plan is the one that reaches out to the cloud. resource_drift also has before and after, but even a clean plan lists some entries for computed fields, so drift.py reads prior_state.values rather than counting resource_drift. A normal plan's planned_values is the desired config: right for enforce.py, wrong for drift.py. -->

---

## A real-cloud caveat

```hcl
resource "azurerm_container_group" "api" {
  ip_address_type = "Private"
  # real Azure also needs subnet_ids
}
```

- The `exposure` control reads `ip_address_type`. Dojo Cloud accepts `Private` and stores it
- **Real Azure would require `subnet_ids` for a private group.** Dojo Cloud does not validate this
- So passing here does not prove the config is valid anywhere else

<!-- About 1 minute. A teaching-platform shortcut, not a recommendation. The control works on both because the attribute round-trips, but copy the pattern, not the resource, into a real subscription. -->

---

## The capstone: find the uninspected path

- A model with internet, WAF, firewall, app and database. One route skips the firewall
- Write a `paths-must-traverse` rule, find the bypass and fix it
- It is a repository check over the model's own graph, the kind of rule a pattern cannot express

Labs 0 to 10: `dojo prep N` catches you up. Stuck? `dojo sensei`. Challenges: `dojo challenge start cN`, then `dojo check cN`.

<!-- About 1 minute. Lab 10. Challenges c1 to c4 come after labs 5, 8, 9 and 10. Remind them how to catch up: dojo prep N builds the state a finished lab N leaves, including the protected main and the governance clone. -->

---

## What it does not do

- It does not see application behaviour or authorisation logic: keep your tests
- It binds the model to the properties you chose, and no others
- A team that wants to cheat can edit both the model and the deployment, and edit the workflow
- The standard is young: pin versions, expect change

**Complement it with:** policy at the cloud, scanners and analysers, branch protection you do not control, and review of `runtime` metadata.

<!-- About 1 minute. This repeats the opening on purpose. The honest summary: CALM proves the document states a compliant design; our scripts bind it to code and plans; the cloud's own policy is still the real enforcer. -->

---

## Takeaways

1. **The architecture is a reviewed file**, and the diagram is generated from it
2. **Controls live where the team cannot weaken them**: `security-team/aac-governance`
3. **One gate**, `check.sh`, checks design, repository and plan, locally and in CI
4. **Drift fails the build**: read `prior_state.values` from a refresh-only plan
5. **Be honest about the limits**: "validated" is not "secure", and the workflow is the team's

> Source: the Architecture-as-Code guide (pages 1, 2, 4, 8 and 12), pinned at commit `b2c8283`.

<!-- About 2 minutes. Pause on takeaway 5. Then start lab 0: fork, clone, dojo prep 0, and check that calm --version prints 1.74.4. Guide: https://github.com/fiddler110/architecture-as-code-guide (Apache-2.0, independent of FINOS). -->

---

## Glossary

| Term | Meaning |
| --- | --- |
| **FINOS** | The foundation that runs the CALM standard |
| **Schema** | A file describing what shape other JSON must have |
| **Requirement** | The security team's schema for a control: what must be stated |
| **Config** | The project's answer: how this node meets the control |
| **Enforcement** | A check bound to a control that scans code or plans |
| **Plan / state** | OpenTofu's proposed changes / its record of what it deployed |
| **Governance repo** | The security team's repository of schemas and patterns |
| **Fork** | Your own copy of a repository |

<!-- Leave this up during the labs for reference. -->
