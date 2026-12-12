---
marp: true
theme: default
paginate: true
size: 16:9
html: true
style: |
  @import url('assets/themes/labs.css');
footer: '[&larr; Labs](lab-index.md) &nbsp;|&nbsp; Architecture-as-Code | Lab Overview'
---

<!-- _class: lead -->
<!-- _paginate: false -->
<!-- _footer: "[&larr; Labs](lab-index.md)" -->

# Lab Overview

## What each lab covers, before you dive in

Read and write a model, add the security team's controls, check it against a pattern, draw it, gate pull requests, catch drift, and prove a network rule.

<p class="nav">Keep <a href="cheat-sheet.md">the cheat sheet</a> open in another tab while you work.</p>

---

## The labs

| Lab | Topic | Time |
| --- | ----- | ---- |
| **0** | Setup: fork, `dojo prep 0` | ~10 min |
| **1** | Read the room | ~15 min |
| **2** | Your first model | ~20 min |
| **3** | Break it on purpose | ~15 min |
| **4** | Controls | ~20 min |
| **5** | Patterns | ~20 min |

---

## The labs, continued

| Lab | Topic | Time |
| --- | ----- | ---- |
| **6** | Views | ~15 min |
| **7** | The pull request gate | ~25 min |
| **8** | Enforcement in the repo | ~25 min |
| **9** | Drift against the cloud | ~25 min |
| **10** | The uninspected path (capstone) | ~25 min |


---

## Lab 7: who owns the gate?

The pull request gate is a workflow file in **your fork**, and **the fork's owner can edit it**.

- The controls in `security-team` can't be weakened by a pull request.
- The workflow that runs them can: add `|| true` to the last step and a broken control goes green.
- So a green check here means "your own gate passed", not "security signed off". Real teams require a review from someone else for changes to `.forgejo/`.

---

<!-- _class: lead -->
<!-- _paginate: false -->
<!-- _footer: "[&larr; Labs](lab-index.md)" -->

# Ready

## Open `~/lab/README.md` in your terminal and start with `lab0.md`

<p class="nav"><a href="lab-index.md">&larr; Back to labs</a></p>
