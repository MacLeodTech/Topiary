# Architecture-as-Code Lab

Welcome. This is your personal workspace for the **Architecture-as-Code** session. You will describe a small system as a CALM model, attach the security team's controls to it, check it against a pattern, draw it, and (in the later labs) gate pull requests on it and catch drift against the cloud.

You are working in your own student account. Keep all lab work under this `~/lab` folder. Every lab works in your own fork of the team repo, made in Lab 0. If you fall behind or join late, run `dojo prep N` to bring your workspace to the start of lab N.

## The labs

| Lab | Topic | Minutes (estimate) |
| --- | ----- | ------------------ |
| [Lab 0](lab0.md) | Setup: fork, `dojo prep 0`, the first `./check.sh` | 10 |
| [Lab 1](lab1.md) | Read the room: a finished model of the lab stack | 15 |
| [Lab 2](lab2.md) | Your first model: nodes, relationships, a flow | 20 |
| [Lab 3](lab3.md) | Break it on purpose: read the error path | 15 |
| [Lab 4](lab4.md) | Controls: attach, fail, write your own, try to weaken | 20 |
| [Lab 5](lab5.md) | Patterns: generate a skeleton, check the baseline | 20 |
| [Lab 6](lab6.md) | Views: whole system, security view, flow diagram | 15 |
| [Lab 7](lab7.md) | The pull request gate: a red check, a fix, who owns the workflow | 25 |
| [Lab 8](lab8.md) | Enforcement in the repo: bind a control to the code, CI names file and line | 25 |
| [Lab 9](lab9.md) | Drift against the cloud: deploy, change it behind OpenTofu's back, watch the check fail | 25 |
| [Lab 10](lab10.md) | The uninspected path (capstone): write a graph rule, find the bypass, close it | 25 |

**The timings are estimates.** Everything in Labs 0-6 and Lab 10 runs offline in your terminal and takes seconds.

## How the labs fit

**Read and write (Labs 0-3).** A **model** is a JSON file: nodes (things), relationships (who talks to whom, over which protocol) and flows (stories over relationships). You read a finished one, write your own, and learn to read the error `path` when it is wrong.

**Rules (Labs 4-5).** A **control** is a rule in two halves: a requirement schema the security team owns, and a config on your model that proves you meet it. A **pattern** is a rule for the whole model. The security team's rules live in `governance/`, which you can read and never push to.

**Views (Lab 6).** Diagrams are generated from the model, never drawn.

**The gate (Labs 7-8).** The same `./check.sh` runs on every pull request, so a change that breaks a control can't merge, and the failure names the file and line. The workflow is in your own fork, so you can edit it: the controls are the security team's, the gate that runs them is yours.

**Drift (Lab 9).** The model says what is deployed; `DRIFT=1 ./check.sh` asks the cloud and fails when they differ. Only two container groups exist per student, `web` and `api`.

**The capstone (Lab 10).** A pattern can only require things, so it cannot prove there is no way around the firewall. A graph rule can: `tools/paths.py` walks every route from the internet to the database and fails if one skips the WAF or the firewall. You write the rule, find the bypass and close it.

One command ties it together, and CI runs the same one:

```sh
./check.sh
```

## Cheat sheet

[cheat-sheet.md](cheat-sheet.md) lists every command used here.

## Open a lab

```sh
glow lab0.md   # or: nano lab0.md, batcat lab0.md
```

The same files are in the browser too: the Labs tab, or the Slides hub's "Labs" page.
