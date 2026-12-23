---
marp: true
theme: default
paginate: true
size: 16:9
html: true
style: |
  @import url('assets/themes/labs.css');
footer: '[&larr; Labs](lab-index.md) &nbsp;|&nbsp; Git Fundamentals | Lab Overview'
---

<!-- _class: lead -->
<!-- _paginate: false -->
<!-- _footer: "[&larr; Labs](lab-index.md)" -->

# Lab Overview

## What each lab covers, before you dive in

Eight short, self-contained labs. Lab 1 is the whole
workflow end to end. Labs 2-6 go deeper on one topic each; Labs 7-8 are optional. Do them in order.

<p class="nav">Keep <code>cheat-sheet.md</code> open in another tab while you work.</p>

---

## Before you start

```sh
whoami
git --version
git config --global user.name
git config --global user.email
```

Your Git identity is pre-configured to match your student account.
Nothing to set up yourself.

> Full detail lives in `~/lab/README.md` once you're in the terminal.

---

## The eight labs

| Lab | Topic | Time |
| --- | ----- | ---- |
| **1** | Core workflow: clone → branch → commit → push → PR, wrong-branch rescue | ~30 min |
| 2 | Reviewing changes, undoing mistakes, `add -p`, `--amend` | ~16 min |
| 3 | Stashing: switching gears without committing | ~12 min |
| 4 | History: log, blame, show, a leaked secret, tags, bisect | ~25 min |
| 5 | Merge conflicts, undoing a shared change, finding a lost commit with `reflog` | ~20 min |
| 6 | Combining branches: merge, rebase, cherry-pick, `pull` | ~20 min |
| 7 | Tidy history with `rebase -i`, then `--force-with-lease` (optional) | ~25 min |
| 8 | Team toolkit: alias, worktree, submodule, hooks, shallow clones (optional) | ~25 min |

---

<!-- _class: section-title -->

# Lab 1

## The core workflow, end to end

<div class="flow">
<span><b>1</b><br>clone</span>
<span>→</span>
<span><b>2</b><br>branch</span>
<span>→</span>
<span><b>3</b><br>edit</span>
<span>→</span>
<span><b>4</b><br>status/diff</span>
<span>→</span>
<span><b>5</b><br>add + commit</span>
<span>→</span>
<span><b>6</b><br>push → PR</span>
</div>

Predict what each command will do, then run it. Clone the repo, branch, edit a file, review with `status`/`diff`, stage
and commit, push, and open a pull request into `main`. Then the mistake
everyone makes once: committing on `main` and moving it to a branch.

---

## Labs 2-4: in order

<div class="cards">
<div>
<h3>Lab 2: Review &amp; Undo</h3>
<p>Choose the right undo, stage part of a file, amend a commit, then ignore a secret file and fix a tracked one.</p>
</div>
<div>
<h3>Lab 3: Stashing</h3>
<p>Find out why Git refuses to switch, then pick between stash, a WIP commit and a new branch.</p>
</div>
<div>
<h3>Lab 4: History</h3>
<p><code>log</code>, <code>blame</code>, <code>show</code>, <code>gitleaks</code>, work a support ticket (INC-204) from a real-looking history: who, when, why and a leaked secret. Then tags, detached HEAD and bisect.</p>
</div>
</div>

---

## Labs 5-6: in order

<div class="cards">
<div>
<h3>Lab 5: Merge Conflicts</h3>
<p>Try a conflict before it's explained, choose reset or revert, undo a pushed change, and rescue a lost commit with <code>reflog</code>.</p>
</div>
<div>
<h3>Lab 6: Combining Branches</h3>
<p>Fast-forward, merge commit and rebase side by side, copy one commit with cherry-pick, and see what <code>git pull</code> really does.</p>
</div>
</div>

---

## Labs 7-8: optional

<div class="cards">
<div>
<h3>Lab 7: Tidy &amp; Share</h3>
<p><code>rebase -i</code> to squash, reword and drop, <code>--fixup</code> with <code>--autosquash</code>, undo with <code>ORIG_HEAD</code>, then <code>--force-with-lease</code>.</p>
</div>
<div>
<h3>Lab 8: Team Toolkit</h3>
<p>Aliases, <code>worktree</code>, <code>submodule</code>, a pre-commit hook, shallow and sparse clones, and <code>git clean</code>.</p>
</div>
</div>

---

## Getting unstuck

- `git status` is your best friend: it always tells you where you are
  and what to do next.
- Nothing here can break the shared `main` branch: your changes reach it only
  through a reviewed pull request.
- Stuck more than a minute or two? Ask the facilitator.

---

<!-- _class: lead -->
<!-- _paginate: false -->
<!-- _footer: "[&larr; Labs](lab-index.md)" -->

# Ready

## Open `~/lab/README.md` in your terminal and start with `lab1.md`

<p class="nav">Next: <a href="cheat-sheet.md">Cheat sheet &rarr;</a> &middot; <a href="lab-index.md">&larr; Back to labs</a></p>
