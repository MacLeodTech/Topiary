# Git Fundamentals

A two-session lunch-and-learn: version control fundamentals + eight hands-on labs, for engineering and IT operations staff with mixed git experience.
Session 1 is a talk and Labs 1 to 2 (about 80 minutes); session 2 is a recap and Labs 3 to 6 (about 90), with Labs 7 and 8 optional. Times are estimates until a dry run.

Every lab asks students to predict, decide or modify before it shows the answer. Around the labs: **Sensei** (the class helper: `dojo sensei ask`, `explain`, `why`, `hint`, `hand`), **achievements** (27 core milestones, a leaderboard, and a certificate at 80%), a pre/post **quiz**, and a feedback form. The facilitator's guide is [`FACILITATOR.md`](FACILITATOR.md).

## Two delivery modes

| Mode | Where | Status | Use when |
| ---- | ----- | ------ | -------- |
| **Local lab (Forgejo)** | this folder's `content/` + `docs/`, run via [`engine/`](../../engine/) | Primary, tested end-to-end | You control the host: runs entirely offline, self-hosted, zero external accounts needed |
| **Azure DevOps** | [`delivery-azure-devops/`](delivery-azure-devops/) | Doc-only, not wired to any automation | Your org standardizes on Azure Repos and attendees already have accounts there |

The two are independent, so pick one per session. They share the same
teaching content (branching, PRs, the everyday workflow) but different
lab mechanics and facilitator setup.

## Running the local lab

```sh
./dojo setup                 # first time only
./dojo git-fundamentals      # from the repository root
./dojo stop                  # when you are done
```

`dojo` picks this workshop's identity (content dir, Forgejo org/repo) from
[`workshop.env`](workshop.env) (which also lists the modules it uses: `lab-prep sensei feedback quiz`; achievements come from the pack's own `achievements/`). See [`workshops/README.md`](../README.md)
for how workshop selection works, and how to run a different workshop
(e.g. `./dojo dns-as-code`) instead.

Full facilitator setup, account provisioning, and troubleshooting:
[`engine/README.md`](../../engine/README.md). Student-facing walkthrough:
[`docs/student-workflow.md`](docs/student-workflow.md).

Workshop content you can edit per-session, with no script changes required:

- [`content/slides/presentation.md`](content/slides/presentation.md): the deck
- [`content/lab/README.md`](content/lab/README.md): instructions seeded into every student's `~/lab`
- [`content/sample-repo/`](content/sample-repo/): seeded into Forgejo as `training/sample-training-repo` by the `bootstrap` service

## Running the Azure DevOps edition

See [`delivery-azure-devops/README.md`](delivery-azure-devops/README.md) for
the full checklist. That path predates the local-lab engine and needs a
manually created Azure Repos project. Nothing in `engine/` applies to it.

## Session Roadmap

| # | Session | Format | Status |
| - | ------- | ------ | ------ |
| 1 | Git Fundamentals: What/Why/How + Hands-on Labs (this workshop, run as two sessions) | ~80 + ~90 min | This workshop |
| 2 | Branching Workflows & Pull Requests in Practice | 45-60 min | Future |
| 3 | Team Git Conventions + DNS-as-Code Repo Walkthrough | 45-60 min | [`workshops/dns-as-code/`](../dns-as-code/) |
| 4 | Handling Conflicts, Rebasing, and "Oh No" Recovery | 45-60 min | Future |
| 5 | Automating Checks: Pre-commit Hooks & CI Pipelines | 45-60 min | Future |

## Delivery notes

- Keep the talk conceptual and light on typed commands, and save typing for the lab.
- Provide a printed/shared cheat sheet: [`content/lab/cheat-sheet.md`](content/lab/cheat-sheet.md) (every command from the eight labs, with a line on how each works) or the one-page deck [`content/slides/cheat-sheet.md`](content/slides/cheat-sheet.md). The Azure edition has [its own](delivery-azure-devops/cheat-sheet.md).
- Record the session if possible.
