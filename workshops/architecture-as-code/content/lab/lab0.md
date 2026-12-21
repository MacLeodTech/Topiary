# Lab 0: Fork the repo and meet the rules

**Time:** about 10 minutes. **Goal:** get your own copy of the team repository, give your fork what its CI will need later, protect `main`, and pull in the security team's rules. By the end, `./check.sh` runs green in your clone.

> **Starting here?** This is the first lab, so there is nothing to catch up on. `dojo prep 0` is safe to run again.

## The idea of the whole workshop

An architecture diagram in a slide deck is a picture of what someone believed once. **Architecture as code** keeps the description of a system in a file in git: reviewed in pull requests, validated by a tool, and compared with what is really deployed. The format used here is **CALM**, the Common Architecture Language Model (an open FINOS project). You will:

1. **Read and write** a CALM model (Labs 1-3).
2. **Attach controls** from the security team, and check designs against patterns (Labs 4-5).
3. **See** the model as diagrams (Lab 6).

Everything runs offline in your terminal. Nothing here proves a system is secure: it proves the *description* follows the rules. The later labs close that gap.

---

## 1. Fork the team repo

The team's repository is `platform-team/architecture-as-code`. You work in your own **fork**, a server-side copy under your name.

**Your turn:** before you do it, predict: whose name will the new repository be under?

In Forgejo (the **Forgejo** tab or the landing page), open `platform-team/architecture-as-code` and press **Fork**. Or, from the terminal:

```sh
curl -s --netrc -o /dev/null -w '%{http_code}\n' -H 'Content-Type: application/json' -d '{}' \
  http://git-server:3000/api/v1/repos/platform-team/architecture-as-code/forks
```

<!-- dojo-reveal: Result of the fork -->

```text
202
```

The new repository is `student01/architecture-as-code` (your own name). `202` means the fork was accepted.

<!-- /dojo-reveal -->

## 2. `dojo prep 0`

One command does the setup chores that are not the point of the workshop: it saves your Dojo Cloud login as Actions secrets on your fork (used by CI in Lab 7), protects `main`, clones your fork to `~/lab/architecture-as-code`, and clones the security team's rules into `governance/`.

```sh
dojo prep 0
```

Expected (abridged, without colours):

```text
==> Lab 0: your fork student01/architecture-as-code
    already done: fork exists

==> Lab 0: save your Dojo Cloud login as Actions secrets on student01/architecture-as-code
    secret ARM_CLIENT_ID saved
    secret ARM_CLIENT_SECRET saved
    secret ARM_SUBSCRIPTION_ID saved
    secret ARM_TENANT_ID saved

==> Lab 0: protect main on student01/architecture-as-code (merging needs the 'architecture / check (pull_request)' check)
    main protected

==> Lab 0: clone the fork to ~/lab/architecture-as-code
    $ git clone http://git-server:3000/student01/architecture-as-code.git

==> Lab 0: clone the security team's rules into governance/ (read-only)
    $ git clone -q http://git-server:3000/security-team/aac-governance.git /home/student01/lab/architecture-as-code/governance

    Lab 0 is set up: open lab0.md and carry on.
```

## 3. What is in the repo

```sh
cd ~/lab/architecture-as-code
ls
```

```text
README.md
architecture
check.sh
governance
infra
reference
src
tests
tools
```

| Folder | What it is |
| --- | --- |
| `architecture/` | The model you will build. It starts as a small skeleton |
| `governance/` | The **security team's** rules: control schemas, patterns, and a map from control URLs to files. A separate repository that you can read but never push to |
| `tools/` | The checks the security team wrote: `enforce.py`, `drift.py`, `paths.py`, `add_control.py` |
| `src/` | A tiny application the controls will inspect |
| `infra/` | OpenTofu for the two parts of the model that really run on Dojo Cloud (Labs 7-9) |
| `reference/` | A finished model of this lab stack, to read in Lab 1 |
| `check.sh` | The one command CI also runs |

`governance/` is not part of your repository: it is git-ignored, so `git status` shows nothing for it.

## 4. Run the check

```sh
calm --version
./check.sh
```

Expected (the `info` lines about loading files are left out here):

```text
1.74.4
== 1/3 calm validate (schema, pattern, control configs)
Summary
- Errors: no (0)
- Warnings: no (0)
- Info/Hints: 0

No issues found.
== 2/3 repository enforcement
All 2 enforcement checks pass
== 3/3 done: design and repository agree
```

`check.sh` does three things: `calm validate` the model against the control schemas, run the controls' repository checks, and say so. You will watch each of the three fail on purpose in later labs.

## Checkpoint

- `~/lab/architecture-as-code` exists and `./check.sh` ends with `3/3 done`.
- `git remote -v` shows your fork (`student01/architecture-as-code`), not the team repo.
- `ls governance` shows `schemas`, `patterns`, `url-map.json`.

## Common mistakes

| You see | Cause / fix |
| ------- | ----------- |
| `no fork yet. In Forgejo, open platform-team/architecture-as-code and press Fork (Lab 0 step 1), then run dojo prep 0 again.` | `dojo prep 0` needs your fork first. Do step 1, then run it again |
| `no governance/ here: run dojo prep 0` | You ran `./check.sh` in a folder without the rules clone. `cd ~/lab/architecture-as-code` and run `dojo prep 0` |
| `no Dojo Cloud credentials for student01 yet. Wait a minute and try again, or ask the facilitator.` | Your cloud login is still being created. Wait a minute and run `dojo prep 0` again |
| `calm: command not found` | You are not in the workshop terminal. Use the Terminal tab |

**Next:** [lab1.md](lab1.md)
