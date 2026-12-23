---
marp: true
theme: default
paginate: true
size: 16:9
html: true
style: |
  @import url('assets/themes/presentation.css');
  .split { align-items: center; display: flex; gap: 48px; }
  .split > div { flex: 1; min-width: 0; }
  .split-30-70 > div:first-child { flex: 0 0 30%; }
  .split-30-70 > div:last-child { flex: 0 0 70%; }
  .mermaid .commit-label { font-size: 18px !important; }
  .mermaid foreignObject p, .mermaid foreignObject div { margin: 0 !important; line-height: 1.5 !important; }
footer: '[&larr; Hub](index.md) &nbsp;|&nbsp; Git Fundamentals | Engineering & IT Operations'
---

<!-- _class: lead -->
<!-- _paginate: false -->
<!-- _footer: "[&larr; Hub](index.md)" -->

# Git Fundamentals

## What, why, and how

Version control for Engineering & IT Operations

**Session 1: talk and Labs 1 to 2 · Session 2: recap and Labs 3 to 8**

<!--
Welcome everyone and cover logistics. The lab runs entirely in the browser, so nobody needs Git or an editor installed.
This runs as two sessions: session 1 is the talk plus Labs 1 and 2, session 2 opens with a five-minute recap and then Labs 3 to 8. The talk is about 30 minutes and the labs now run longer than the old per-lab estimates because students predict, decide and fix things; time them in a dry run before you promise an end time. Lab 1 is the core. In a short slot, do Lab 1 and pick from the rest. Labs 2 to 8 are independent of each other, and "dojo prep N" catches anyone up. Labs 7 and 8 are optional: use a third slot or let people do them at their own pace.
-->

---

## Today

1. **Part 1:** Why version control matters
2. **Part 2:** What Git is, and the words teams use for it
3. **Part 3:** The everyday workflow
4. **Part 4:** Hands-on practice
5. Appendix: stash, undo, reflog, history, tags, rebase -i, team toolkit, `.gitignore` (reference, if time allows)

> The goal: understand what Git is doing, then do it yourself.

<!-- Ask for a show of hands: who has used Git before? It tells you how fast to go through Part 2. The appendix is reference only. Skip it in the talk and point people at it afterwards. -->

---

<!-- _class: section-title -->

# Part 1

## Why version control matters

<!-- About 5 minutes for this whole part. -->

---

## Does this look familiar?

```text
dns-config.txt
dns-config-final.txt
dns-config-final-v2.txt
dns-config-REALLY-FINAL.txt
dns-config-REALLY-FINAL-fixed.txt
USE-THIS-ONE.txt
```

**Which is current? Who changed it? Why? Can we safely go back?**

<!-- Let the room react. Someone will admit to a file named "final-v2-fixed". Keep it quick: this is the problem Git solves, and the next slide says why it matters in ops. -->

---

## The operations reality

- Change tickets describe intent, but are not the changed files
- Shared drives allow accidental overwrites
- Backup dates are not a useful change history
- A bad configuration needs a fast, known rollback
- "Who changed this DNS record?" turns into incident detective work

> Scripts, runbooks, infrastructure, and DNS configuration all deserve history.

<!-- Ask the room for a real example: a change nobody could trace, or a rollback that took too long. Their stories land better than ours. This is also why the later workshops put DNS and certificates in Git. -->

---

## What Git gives us

| Capability        | Practical result                          |
| ----------------- | ----------------------------------------- |
| **Full history**  | Who changed what, when, and why           |
| **Safe branches** | Experiment away from the stable version   |
| **Collaboration** | Combine work without overwriting it       |
| **Review**        | Discuss and approve a change before merge |
| **Rollback**      | Return to a known state when needed       |

<!-- Don't read the table out. Pick two rows that fit the room. Review and rollback are the ones ops people care about most. Everything here comes back in the lab. -->

---

<!-- _class: section-title -->

# Part 2

## What Git is, and the words teams use

<!-- About 10 minutes. Vocabulary is the main thing people take away from this part, so go slowly on the mental model. -->

---

## Git is not Forgejo or Azure DevOps

| Git                          | Forgejo / Azure Repos                          |
| ---------------------------- | ---------------------------------------------- |
| Runs where you work          | Runs as a shared service                       |
| Records local history        | Hosts the team's remote copy                   |
| Creates branches and commits | Adds pull requests, review, and access control |
| Works offline                | Connects collaborators                         |

**Today:** Forgejo keeps the lab contained. The same Git commands work with Azure Repos, GitHub, or GitLab.

<!-- People mix these up all the time: "Git" gets used to mean the website. Git is the tool on your machine. Forgejo is where the team's shared copy lives. If your audience uses Azure DevOps, say so here: same Git, different host. -->

---

## Local and remote

```text
┌─────────────────────────────┐       ┌────────────────────────┐
│ Your workspace              │       │ Shared Git service     │
│                             │ push  │                        │
│ Files + complete history    │ ────► │ Team's remote copy     │
│                             │ ◄──── │                        │
└─────────────────────────────┘ pull  └────────────────────────┘
```

- **Local:** full history, branches, and commits
- **Remote:** the shared collaboration point, usually named `origin`

<!-- Stress that local has the full history, so nothing here needs the network until you push or pull. That surprises people who've only used shared drives. -->

---

## The mental model

<div class="flow">
	<span><strong>Working directory</strong><br><small>Your edits</small></span>
	<b>→</b>
	<span><strong>Staging area</strong><br><small>Selected changes</small></span>
	<b>→</b>
	<span><strong>Local repository</strong><br><small>Commits</small></span>
	<b>→</b>
	<span><strong>Remote repository</strong><br><small>Shared commits</small></span>
</div>

<!-- This is the anchor diagram. Trace a change left to right with your finger and name each arrow (add, commit, push). The staging area is where most beginners get stuck, so ask who has seen it before. Refer back to these four zones in Lab 1 and Lab 2. -->

---

## Repository and commit

### Repository
A project folder plus its complete history, stored by Git in `.git`.

### Commit
A named snapshot of selected changes, with author and time.

```text
7c13b8a  Add DNS record for api.example.com
```

**A useful message says what changed and gives future-you context.**

<!-- Keep it short here. Commit messages get a proper slide in Part 3. -->

---

## Inside a commit

```bash
git cat-file -p HEAD
```

```text
tree    9f3c2a...                       <- the snapshot: the whole project
parent  4a1b7e...                       <- the commit before this one
author  Ada <ada@example.com> 1768000000
        Add DNS record for api.example.com
```

- A commit is a **snapshot**, not a diff, pointing at its **parent**
- History is the chain of parents; a merge has **two**
- The hash is computed from all of it: change anything, get a new commit

<!-- Keep this brief: it is the idea that makes amend, rebase and cherry-pick make sense later ("they make new commits, they don't edit old ones"). Lab 1 has students run git cat-file themselves. -->

---

## Branch and main

<div class="split">
<div>

- A **branch** is an independent line of work
- `main` is the stable, shared line
- One focused change per branch makes review and rollback easier

> Branch off. Make the change. Ask for review. Merge when ready.


</div>
<div>

<div class="mermaid">
gitGraph
	commit id: "Init"
	commit id: "Add homepage"
	branch add-api-record
	commit id: "Add endpoint"
	commit id: "Add tests"
	checkout main
	branch fix-typo
	commit id: "Fix typo"
	checkout main
	merge fix-typo id: "Merged fix" tag: "merge"
	checkout main
	merge add-api-record id: "Merged feature" tag: "merge"
</div>

<div class="small">

- **Step 1:** Branch off `main`
- **Step 2:** Commit on each branch, in isolation
- **Step 3:** Merge each one back on its own
- **Step 4:** Never commit to `main` directly

</div>

</div>
</div>

<!-- Walk the graph: two branches off main, each merged back on its own. The point is isolation. Nobody's half-finished work touches main. If the mermaid graph hasn't drawn, reload the slide. -->

---

## Moving between local and remote

| Term       | Meaning                                               |
| ---------- | ----------------------------------------------------- |
| **Clone**  | Make the first full local copy                        |
| **Remote** | A named connection to a hosted repo, usually `origin` |
| **Pull**   | Bring remote commits into your current branch         |
| **Push**   | Send your local commits to the remote                 |

```bash
git clone http://git-server:3000/training/sample-training-repo.git
git pull
git push
```

<!-- Clone once, then pull and push from then on. Don't demo it. Students do it in Lab 1 in about two minutes. -->

---

## What `git pull` really does

```text
git pull   =   git fetch   +   git merge  (or  git rebase)
               download         combine
```

- `git fetch` updates your record of the server (`origin/main`). Your files do not change.
- Then git combines the server's commits with yours: a **merge**, or a **rebase**.

If only the server moved, that is a **fast-forward**: nothing to decide. If **both** moved, git asks:

```bash
git pull --rebase      # replay my commits on top of theirs
git pull --no-rebase   # merge them (a merge commit)
```

<!-- This is why "push rejected (fetch first)" happens: the server has commits you have not fetched. Lab 6 step 7 makes it happen on purpose. Many people only ever type "git pull" and never learn there are two jobs in it. -->

---

## Pull Request & Merge

### Pull request
A conversation and review **before** one branch is merged into another.

```text
branch → push → pull request → review → merge → main
```

**A pull request is a Forgejo/Azure DevOps feature, not a Git command.**

### Merge
Combine the histories of two branches.

```text
Like two rivers merging: separate currents become one flow, carrying both histories downstream
```

<!-- Say it plainly: Git has no "pull request" command. It's the hosting service's review step. People look for it in the CLI otherwise. Merge is the Git part. -->

---

## How branches combine

| | What happens | History afterwards |
| --- | --- | --- |
| **Fast-forward** | Your branch is just behind, so the label moves | A straight line, no new commit |
| **Merge commit** | Both branches moved; a new commit with **two parents** joins them | A diamond |
| **Rebase** | Your commits are replayed on the other branch as **new copies** | A straight line, new hashes |

All three give the same files. The difference is the **shape of history**, and what is safe once others have your commits.

> **Rebase your own unpushed work. Merge anything shared.**

<!-- Draw the three shapes on the board if you can. Rebase "rewrites history": the commits get new hashes because their parent changed, so never do it to commits a teammate may have pulled (that is the same reason Lab 5 uses revert, not reset). Lab 6 has everyone do all three. -->

---

## Conflict: Git needs a decision

Two branches changed the same line. Git can't guess which one you want, so it pauses the merge and marks the file:

<div class="split split-30-70">
<div>


```text
<<<<<<< HEAD
ttl: 600
=======
ttl: 300
>>>>>>> feature-branch
```
</div>
<div>

1. Open the file and decide: keep `600`, keep `300`, pick a new value, or combine them
2. Delete the `<<<<<<<`, `=======`, and `>>>>>>>` marker lines
3. `git add dns-config.txt`: tell Git this file is resolved
4. `git commit`: completes the merge with your resolution

</div>
</div>

**Conflicts are normal. Git stops instead of guessing.**

<!-- Conflicts scare people, so show the markers calmly: the top half is yours, the bottom half is theirs, and you decide. Lab 5 has everyone resolve one, and it opens by letting them try BEFORE any explanation. If the class has not done lab 5 yet, skip this slide here and show it after the opener, as the explanation of what they just saw. If time is short, make the point and move on. -->

---

<!-- _class: section-title -->

# Part 3

## The everyday workflow

<!-- About 10 minutes. Five steps, one loop. Tell people the labs repeat these exact commands, so they don't need to memorize them now. -->

---

## 0. One-time setup

```bash
git config --global user.name  "Your Name"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
```

Without a name and email, `git commit` stops: **Please tell me who you are**.

Starting a repo from nothing, instead of cloning one:

```bash
git init
git remote add origin <repository-url>    # `origin` is just a name for a URL
```

<!-- The lab environment has done this for every student, so it is invisible in the labs. People will hit it on day one on their own laptop. Lab 1 ends with a short section that has them look at their config and run git init in a scratch folder. -->

---

## 1. Clone once

```bash
git clone <repository-url>
cd sample-training-repo
```

You now have:

- The project files
- The complete Git history
- A remote named `origin`
- A checked-out default branch, usually `main`

<!-- Quick. Everyone does this in Lab 1. -->

---

## 2. Start from current `main`

```bash
git switch main
git pull
git switch -c add-yourname
```

- Move to the stable branch
- Get teammates' latest commits
- Create a branch for one focused change

> A current starting point means fewer surprises later.

**`switch` or `checkout`?** `git switch` is the branch command. Older docs use `git checkout`: same result.

<!-- switch vs checkout: checkout is the classic do-everything command (branches, single commits, restoring files). git switch and git restore split that up, so `git switch main` / `git switch -c add-yourname` say what they do. The labs use switch; students will still meet checkout in older docs and scripts, so name it once. -->

---

## 3. Edit, inspect, select

```bash
# Edit roster/team.yaml

git status
git diff
git add roster/team.yaml
git status
```

- `status`: what state is my workspace in?
- `diff`: what did I actually change?
- `add`: which changes belong in the next commit?

**Use `git status` constantly.**

<!-- If you have a terminal handy, run status, diff and add once on a real file so people see the output change. Status is the command that gets people unstuck, so say so out loud. Staging lets you commit part of your work, but don't go deep on that today. -->

---

## 4. Commit a useful snapshot

```bash
git commit -m "Add Morgan to the team roster"
```

| Weak      | Useful                                  |
| --------- | --------------------------------------- |
| `updates` | `Add Morgan to the team roster`         |
| `fix`     | `Correct API record TTL to 300 seconds` |
| `stuff`   | `Document DNS rollback procedure`       |

**Describe the outcome, not the act of editing.**

<!-- Ask the room which column they'd rather find in a log at 2 a.m. during an incident. Keep the first line short and say what changed. -->

---

## 5. Push and request review

```bash
git push -u origin add-yourname
```

Then in the Git service:

1. Open a pull request into `main`
2. Explain the change
3. Review and discuss
4. Approve and merge
5. Delete the completed branch

`-u` connects the local branch to its remote counterpart.

<!-- The push is Git. The pull request is Forgejo. Lab 1 ends with students opening one into main. Branch deletion after merge is housekeeping, not a safety step. -->

---

## The whole loop

<div class="mermaid">
flowchart LR
	clone["clone once"] --> pull["pull"]
	pull --> branch["branch"]
	branch --> edit["edit"]
	edit --> status["status/diff"]
	status --> add["add"]
	add --> commit["commit"]
	commit --> push["push"]
	push --> merge["PR + merge"]
	merge -- "next focused change" --> pull
</div>

```bash
git status   # Where am I and what changed?
git log -1   # What did I most recently commit?
```

<!-- This is the recap. Trace the loop once, including the arrow back to pull. -->

---

<!-- _class: section-title -->

# Part 4

## Hands-on practice

<!-- Short pacing note: hand over to the labs here. -->

---

## Ready to practice?

In the browser you'll:
<div class="small">

1. Open your terminal
2. Clone the shared repository
3. Create a personal branch
4. Add yourself to `roster/team.yaml`
5. Inspect, stage, commit, and push
6. Open a pull request in Forgejo

</div>

Next: [labs.md](labs.md) for what each lab covers. 
Help: [cheat-sheet.md](cheat-sheet.md) is available here as well as within the lab environment.

> Questions before we put hands on keyboards?

<!-- Lab 1 covers everything on this slide. Labs 2 to 8 are shorter and independent; Labs 7 and 8 are optional. Tell people where to find the facilitator, and that stuck for more than a couple of minutes means ask. -->

---

## These labs ask you to think

<div class="small">

1. **Predict** before you run: say what you expect, then check
2. **Hints open one at a time**: try first, then hint 1, then 2, then 3
3. **Decide** between options and say why: there is often more than one good answer
4. **Fix something broken** on purpose, near the end of each lab

</div>

> Getting it wrong costs nothing. Skipping the prediction is the only way to waste a lab.

<!-- Say this out loud before the labs start. The usual failure is students pasting the revealed command without trying. Walk the room and ask "what did you expect?" rather than "what did you type?". Lab 5 opens with a conflict BEFORE any explanation: let them struggle for about five minutes. -->

---

## Stuck? Sensei is in your terminal

```bash
dojo sensei ask "how do I undo git add"   # a how-to answer
dojo sensei explain git rebase -i HEAD~3  # what a command does, and its undo
dojo sensei why                           # paste an error, get cause and fix
dojo sensei hint                          # a nudge, not the answer
dojo sensei topics                        # everything it can answer
```

> Try it before you raise a hand. If it can't help, `dojo sensei hand` asks the facilitator, and your question helps us improve the answers.

<!-- Last slide before the labs, on purpose: students meet Sensei at the moment they are about to need it, not before they know why git matters. Do not demo all five. Show `ask` once with a question someone shouted out earlier, then tell them Lab 1 has a short warm-up that tries each. -->

---

## Session 2 opener: what do you remember?

No notes. Talk to the person next to you:

1. Name the four places a change can live between your editor and the shared repo
2. You edited a file and want it back as it was. Which command, and is it reversible?
3. You staged the wrong file. How do you unstage it without losing the edit?
4. Why do we open a pull request instead of pushing to `main`?

<!-- Use this at the start of the second session, for about five minutes. Cold recall after a break is the point: let them struggle, then ask two or three pairs to answer. Gaps here tell you what to revisit before Lab 3. Skip it if you run everything in one sitting. -->

---

## Before you go: recall and transfer

Close the tab. Without looking, answer:

1. Where does your work live after `git add`? After `git commit`? After `git push`?
2. A commit is already pushed and wrong. Which undo, and why not the other?
3. Switching branches mid-edit: stash, WIP commit or branch? Why?
4. Both your branch and the server's have new commits. What does `git pull` do?
5. You rebased a pushed branch. Why is `git push` rejected, and which force?

**Transfer:** a teammate committed an API key and pushed it. What do you do first, and what do you tell them?

<!-- Show this after the last lab, as the recap. Take two or three answers aloud. There is no single right answer to the transfer question: look for "rotate the key" before "rewrite history". -->

---

<!-- _class: lead -->
<!-- _paginate: false -->
<!-- _footer: "[&larr; Hub](index.md)" -->

# Appendix

## When something happens

Optional demonstrations and reference slides

<!-- Reference only. Skip it in the talk. Stash, undo and history each have a lab (3, 2 and 4), so use these slides to answer questions. -->

---

## Pause unfinished work: stash

```bash
git stash          # Set uncommitted work aside
git switch main    # Handle the interruption
git switch -       # Return to the previous branch
git stash pop      # Restore the work
```

Useful when you need to switch context but are not ready to commit.

```bash
git stash list     # See saved stashes
```

**A stash is temporary local storage, not a backup or shared commit.**

<!-- Matches Lab 3. People forget stashes exist, so mention "git stash list". -->

---

## Undo at the right level

| Situation                     | Command                       |
| ----------------------------- | ----------------------------- |
| Uncommitted edit              | `git restore <file>`          |
| Staged, not committed         | `git restore --staged <file>` |
| Committed, not pushed         | `git reset HEAD~1`            |
| Fix your latest local commit  | `git commit --amend`          |
| Undo an already shared commit | `git revert <commit>`         |

> Once history is pushed and shared, prefer `revert`: it records the undo without rewriting history.

<!-- Matches Labs 2 and 5. Read the table by situation, not by command. The rule of thumb: rewrite only what hasn't left your machine. `reset HEAD~1` keeps the edits unstaged; `--hard` throws them away. -->

---

## Investigate history

```bash
git log --oneline --graph --all     # Every branch, drawn
git log --author=Bob --since=<date> # Filter by who and when
git show <commit>                   # One commit's changes
git blame <file>                    # Last commit for each line
git log -p <file>                   # Every change to one file
git log -S"text"                    # Commits that added or removed text
gitleaks git                        # Scan every commit for secrets
```

Use history to answer:

- What changed, when and why?
- Who has useful context?
- Did a secret ever get committed?

<!-- Lab 4 has students find a leaked secret in a practice repo. The point worth making: history keeps everything, so deleting the line later doesn't remove it. -->

---

## Keep local files local

`.gitignore` contains patterns Git should not track:

```gitignore
.DS_Store
.env
*.log
dist/
```

- Keeps `git status` focused on intentional work
- Does not stop tracking a file already committed
- <u>*Does not remove a secret from history*</u>

**If a secret is committed, rotate it immediately.** Find it: `git log -S`, `gitleaks`.

<!-- Rotate first, clean up history second. Rewriting history doesn't help if someone already cloned it. -->

---

## Shape a commit: `add -p` and `amend`

```bash
git add -p <file>                 # stage some hunks, skip others
git diff --staged                 # what the commit will hold
git commit --amend -m "Better message"
git commit --amend --no-edit      # add a forgotten file
```

One commit, one idea. `amend` makes a **new** commit, so only before you push.

<!-- Matches Lab 2. "git add -p" lets you split an edit that mixes two ideas. Amend is rewriting history, so the rule is the same as reset: only what has not left your machine. -->

---

## Tags and detached HEAD

```bash
git tag v1.0                 # a label that never moves
git tag -a v1.1 -m "Release 1.1"
git push origin v1.0         # tags are local until pushed
git switch --detach v1.0     # look at the project as it was
git switch main              # back to a branch
```

In a **detached HEAD** no branch moves with you. Made a commit there? `git switch -c <name>` before you leave.

<!-- Matches Lab 4. A branch label moves; a tag does not, which is why releases use tags. Detached HEAD scares people because of the long warning, but it only means HEAD points at a commit rather than a branch. -->

---

## Copy one commit, find the bad one

```bash
git cherry-pick <commit>              # copy one commit onto this branch
git bisect start
git bisect bad                        # this commit is broken
git bisect good <old-commit>          # this one worked
git bisect run <test-command>         # git halves the range until it finds it
git bisect reset
```

`cherry-pick` makes a copy with a new hash. `bisect` takes about six steps for 50 commits.

<!-- Cherry-pick is Lab 6, bisect is Lab 4. Use cherry-pick to back-port a hotfix; use bisect when a test started failing and nobody knows when. -->

---

## Lost a commit? `git reflog`

```bash
git reflog                    # every place HEAD has been, newest first
git show HEAD@{1}             # where HEAD was one move ago
git switch -c rescued HEAD@{1}  # give that commit a branch again
```

After a `reset --hard` or a deleted branch the commits are **not gone**: only the label moved. The reflog is local and expires (about 90 days).

<!-- Matches Lab 5. Say it before anyone panics: "git reflog first, then decide". It only covers your own machine, so it cannot rescue what was never committed. -->

---

## Tidy history: `git rebase -i`

| Verb | What it does to that commit |
| --- | --- |
| `pick` | keep it as it is |
| `reword` | keep it, change the message |
| `squash` / `fixup` | fold it into the one above (`fixup` drops its message) |
| `drop` | delete it |
| `edit` | stop here so you can change it |

```bash
git commit --fixup <hash>           # mark a fix for an earlier commit
git rebase -i --autosquash main     # git orders the fixups for you
git reset --hard ORIG_HEAD          # changed your mind? back to before
```

<!-- Matches Lab 7. Same rule as any rebase: only commits nobody else has pulled. ORIG_HEAD is where HEAD was before the rebase started, so it is the undo button. -->

---

## Share a rewrite safely

After a rebase or amend, a plain `git push` is rejected: your history and the server's have diverged on purpose.

```bash
git push --force-with-lease     # only if the server is still what I last saw
git push --force                # overwrites whatever is there. Avoid.
```

The **lease** fails if a teammate pushed since your last fetch, so you cannot silently erase their work.

> Force-push only branches that are yours alone. Never `main`.

<!-- Matches Lab 7, which makes the lease fail on purpose with a teammate clone. If the lease refuses, fetch and look at what they added before you try again. -->

---

## The team toolkit

```bash
git worktree add ../hotfix main      # a second checkout, no stash needed
git submodule add <url> libs/tools   # a repo inside a repo
git submodule update --init          # fill in an empty submodule folder
git config core.hooksPath .githooks  # share a pre-commit hook
git clone --depth 1 <url>            # shallow: latest commit only
git sparse-checkout set <folder>     # only some folders on disk
git clean -n                         # preview untracked files to delete
```

Also worth knowing: LFS, `.gitattributes`, signed commits, `describe`, `archive`, `rerere`.

<!-- Matches Lab 8, with a "know it exists" table for the last line. Always run git clean -n before git clean -fd: it cannot be undone. -->

---

## What to learn next

- `git bisect run` with your own tests, and `git notes`
- Git LFS and `.gitattributes` for large files and line endings
- Signed commits and tags; `git maintenance` for big repos
- Hooks and CI: run checks on every push (the next workshops)
- Branching strategies: trunk-based development and short-lived branches

<!-- A pointer, not a lesson: rebase -i, reflog, worktree and submodule are now Labs 5, 7 and 8. Ask the room which of these they have already run into. -->

---

## Quick reference

```bash
git status                    # Inspect current state
git switch -c <branch>        # Create and enter a branch
git diff                      # Review unstaged changes
git add <file>                # Stage selected changes
git commit -m "<message>"     # Save a snapshot
git push -u origin <branch>   # Publish the branch
git log --oneline --graph     # Inspect history
git restore <file>            # Discard an uncommitted edit
git revert <commit>           # Safely undo shared history
git pull --rebase             # Update your branch, keep history straight
git merge <branch>            # Combine a branch into this one
git reflog                    # Find a commit you lost
git rebase -i <base>          # Tidy local commits
git push --force-with-lease   # Safe push after a rewrite
```

<!-- Same list as the cheat sheet. Leave it up while people ask questions. -->

---

<!-- _class: lead -->
<!-- _paginate: false -->
<!-- _footer: "[&larr; Hub](index.md)" -->

# Let's go

## Next: [labs.md](labs.md) for what each lab covers, then your terminal

Keep [cheat-sheet.md](cheat-sheet.md) open in another tab. Ask for help any time. This is a lab, not a test.

<script type="module">
	import mermaid from "https://cdn.jsdelivr.net/npm/mermaid@11/dist/mermaid.esm.min.mjs"
	mermaid.initialize({
		startOnLoad: false,
		theme: "dark",
		themeVariables: {
			background: "#18242e",
			primaryColor: "#21313c",
			primaryTextColor: "#e8f0f2",
			primaryBorderColor: "#3dd6c3",
			lineColor: "#a9bac2",
			git0: "#69aee8",
			git1: "#3dd6c3",
			gitBranchLabel0: "#111820",
			gitBranchLabel1: "#111820",
			commitLabelColor: "#e8f0f2",
			commitLabelBackground: "#111820",
			tagLabelColor: "#111820",
			tagLabelBackground: "#f0b95b",
		},
	})
	// Mermaid sizes each box from the text it measures, so it must measure
	// unscaled, in the real font. Drawing in place (startOnLoad) measures
	// inside the slide, which Marp scales to the window: a window smaller than
	// 1280x720 got boxes too small and labels cut off. mermaid.render() draws
	// in a scratch element on <body> instead; the SVG then goes into the slide.
	async function draw() {
		const decode = document.createElement("textarea")
		let n = 0
		for (const el of document.querySelectorAll(".mermaid:not([data-processed])")) {
			decode.innerHTML = el.innerHTML
			const src = decode.value.replace(/<br\s*\/?>/gi, "<br/>").trim()
			const { svg, bindFunctions } = await mermaid.render(`mermaid-${n++}`, src)
			el.innerHTML = svg
			bindFunctions?.(el)
			el.setAttribute("data-processed", "true")
		}
	}
	document.fonts.ready.then(draw)
</script>
