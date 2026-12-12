# Lab 4: Investigating History

**Goal:** by the end of this lab you will answer "who changed this, when and why?" from a repository alone, by working a case from a ticket instead of following steps.

**Skills you build:** read the log and graph · filter · read one commit · attribute a line · search history for text · compare branches

**Level:** L1 for each new command, then the case is mostly your own (hints sit under each question). The branch comparison is L2.

> **Starting here?** Run `dojo prep 4`. It builds the practice repo below, and it's safe to run even if you did the earlier labs.

> **Fast lane.** Know `log`, `blame` and `-S`? Open the case file and answer the five questions without the hints. When `dojo sensei check` shows *Log*, *Show* and *Blame* as earned, jump to [Decide: which command?](#decide-which-command).

---

## Warm-up

From Lab 3, no notes. Answers are below.

1. How would you undo an edit you haven't staged?
2. A change is committed but not pushed. Does anyone else have it?
3. What does `git stash pop` do that `git stash apply` doesn't?

<!-- dojo-reveal: Show the answers -->

1. `git restore <file>`: it copies the index over the working tree.
2. No. A commit is local until you push.
3. It removes the entry from the stack after re-applying it.

<!-- /dojo-reveal -->

---

## The case

The shared sample repo has only a couple of commits, which isn't much to investigate. This command builds a practice repo in your terminal instead. It's yours alone and is never pushed:

```sh
lab-history
cd ~/lab/history-repo
glow CASE.md
```

It makes `~/lab/history-repo`: fifteen commits by two people (Alice and Bob) in a small `shop-config` project, with two feature branches that were merged. `CASE.md` is your ticket, **INC-204**. It isn't a commit; git hides it from `git status`. Run every command in this lab from that folder. If you break something, `lab-history --reset` rebuilds it from scratch.

**Your job:** answer the five questions in the ticket, one line each, in `~/lab/case-notes.txt`. The sections below don't walk you through; each one is a question with **predictions and hints**. Try the question first, and open a hint only when you're stuck. Tier 1 names the idea, tier 2 the command, tier 3 an example.

---

## The idea: history is a chain of snapshots

A commit is a snapshot of the whole project plus three pieces of metadata: an author, a message and a pointer to its **parent** (a merge has two). Each commit is named by a hash, a long fingerprint of its contents, which `git log` shows shortened.

```mermaid
flowchart RL
  C3["C3<br/>Alice"] --> C2["C2<br/>Bob"] --> C1["C1<br/>Alice"]
  F1["F1<br/>Bob (branch)"] --> C2
  M["M<br/>merge"] --> C3
  M --> F1
```

History isn't a list of files that changed. It's a chain you walk backwards from your current commit, one parent at a time, and a merge has two arrows back. **Every command in this lab is a different way of walking that chain.**

---

## In this lab

| Command | What it does |
|---|---|
| `git log` | Browse history, one commit at a time, full detail |
| `git log --oneline` | One line per commit: short hash and message |
| `git log --oneline --graph --all` | The same, drawn as a graph of every branch |
| `git log --author=<name>` / `--since=<date>` | Only one person's commits, or only recent ones |
| `git shortlog -sn --no-merges` | Commit counts per author |
| `git show <commit>` | Show one commit's message and exactly what it changed |
| `git blame <file>` | Show which commit and author last changed each line |
| `git log -p <file>` | Show every change ever made to one file |
| `git log -S<text>` | Find the commits that added or removed some text |
| `gitleaks git` | Scan every commit for anything that looks like a credential |
| `git diff <a>..<b>` | Show everything that differs between two branches |

---

## Stage: See what changed

### Ticket question 1: which features were merged, and in what order?

**Predict first:** two branches, `feature/logging` and `feature/healthcheck`. Which one do you expect was merged first, and why?

```sh
git log --oneline --graph --all
```

<!-- dojo-reveal: Hint 1: a nudge -->

You need a picture of branches, not a list. Where do the graph lines join?

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the command to use -->

`git log` has a flag that draws branches and one that includes every branch, not just the one you're on.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact commands -->

```sh
git log
git log --oneline
git log --oneline --graph --all
git log --merges --oneline
```

<!-- /dojo-reveal -->

<!-- dojo-reveal: Answer and reading the graph -->

There are two merge commits, where the graph lines join, and **`feature/healthcheck` was merged first**, even though `feature/logging` was started first. Alice started `feature/logging` early, right after "Add database settings", and kept working on it. Bob started `feature/healthcheck` later, after "Remove client secret", but finished it sooner. Both branch names are gone (deleted after merging), but their commits are still in the history, and the graph shows where each one forked and rejoined.

<!-- /dojo-reveal -->

### Ticket question 2: who lowered the timeout, and in which commit?

Filtering turns hundreds of commits into ten lines. `git log` takes `--author`, `--since` and `--stat` (the files each commit touched).

**Your turn:** find Bob's commits, then the ones that touched `config/app.yaml`. How many commits did Bob make? Which of them changed that file, and which one lowered the timeout?

<!-- dojo-reveal: Hint 1: a nudge -->

Two filters: by person, and by file. A path goes after `--`.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the command to use -->

`git log --oneline --author=<name>`, and add `-- config/app.yaml` to limit it to one file.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact commands -->

```sh
git log --oneline --author=Bob
git log --oneline --author=Bob -- config/app.yaml
git log --oneline --since=2026-08-07
git log --stat --oneline
```

<!-- /dojo-reveal -->

<!-- dojo-reveal: Answer -->

Bob made 7 commits, and four of them touched `config/app.yaml`: *Add database settings*, *Add Azure client secret…*, *Remove client secret…* and **"Lower request timeout to 5 seconds"**. That last one is the answer to ticket question 2.

<!-- /dojo-reveal -->

**Modify:** change the command to answer the same question for Alice instead (`--author=Alice`). Predict first: will she have more or fewer commits touching that file?

### Read the commit: what did it change, exactly?

`git show <commit>` prints a commit's message and the diff it introduced.

**Predict first:** `git show` on the "Lower request timeout" commit: will it print the whole `config/app.yaml`, or only that commit's change?

```sh
git show <commit-hash>
```

<!-- dojo-reveal: What you should see -->

Only that commit's change: the removed and added lines, with a few unchanged lines around them for context. A commit stores a full snapshot, but `show` displays it as a diff against its parent, which is the part you care about.

<!-- /dojo-reveal -->

Take the hash from your ticket question 2 output. Add it to your notes: `echo "2: Bob, <hash>" >> ~/lab/case-notes.txt`.

---

## Stage: Find the cause

### Ticket question 3: who owns the `timeout` line today, and is it the same person?

`git blame <file>` annotates every line with the commit, author and date that last touched it.

**Predict first:** will `blame` show you the person who first set the timeout?

```sh
git blame config/app.yaml
```

<!-- dojo-reveal: What you should see -->

The `timeout` line belongs to **Alice's** "Revert timeout to 30 seconds" commit, even though it reads exactly as it did originally. `blame` reports the last commit to *touch* a line, and the revert touched it.

<!-- /dojo-reveal -->

**Check yourself:** `git blame` says Alice owns the `timeout` line. What does that tell you?

- A. Alice wrote the line originally.
- B. Alice's commit was the most recent to change that line.
- C. Alice introduced the bug.
- D. Alice is the repo owner.

<!-- dojo-reveal: Answer -->

**B.** `blame` shows the *last* touch, not the first. A reads blame as "author". C reads it as fault (Alice's commit was the fix). D confuses attribution with permissions.

<!-- /dojo-reveal -->

**Investigate:** how would you see everything that has ever happened to the timeout, not just the latest change?

<!-- dojo-reveal: Hint, then the answer -->

Try `git log -p config/app.yaml`. It lists only the commits that touched that file, newest first, each with its diff, so you can read the timeout go 30, then 5, then back to 30. The cause of INC-204 is the commit that set it to 5. The usual workflow: `blame` finds a suspicious line's commit, `show` reads the change, and `log -p` gives the whole story.

<!-- /dojo-reveal -->

### Ticket question 4: is a credential in this repo, and when did it go in and come out?

The config file looks clean now:

```sh
cat config/app.yaml
```

**Predict first:** the file looks clean. Is the secret gone from the repo?

Azure client secrets look like `abc8Q~...`, and this one started with `Dkx8Q~`. Find the commit that added it and the one that removed it.

<!-- dojo-reveal: Hint 1: a nudge -->

The file is clean *now*. What does history keep?

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the command to use -->

`git log -S<text>` (the "pickaxe") lists commits where the number of occurrences of a string changed, which is exactly an add and a remove.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact commands -->

```sh
git log -S"Dkx8Q~" --oneline
git show <commit-that-added-it>
```

<!-- /dojo-reveal -->

<!-- dojo-reveal: Answer -->

`-S` lists two commits: the **add** ("Add Azure client secret so I can test the deploy") and the **removal** ("Remove client secret from config, read it from the environment"). The add commit's diff shows the key itself.

<!-- /dojo-reveal -->

**Investigate:** Bob removed the secret in a later commit. Why isn't that a fix?

<!-- dojo-reveal: What this tells you -->

The key is still there: in the "Add Azure client secret" commit's diff, and in every snapshot between that commit and the removal. Deleting a secret from the file only changes the latest snapshot; history keeps every earlier one, and anyone who clones the repo gets all of it.

So the fix for a leaked secret is never "commit a removal". **Revoke and replace the key first** (treat it as public), then, if you must, rewrite history with a tool like `git filter-repo` and force-push, which every collaborator then has to deal with. Better still, keep secrets out of the repo from the start: Bob's fix reads the key from an environment variable instead.

<!-- /dojo-reveal -->

**Now without knowing the string.** `-S` worked because you knew what to search for. Usually you don't. **`gitleaks`** knows what hundreds of kinds of credentials look like (Azure, AWS, GitHub tokens, private keys) and scans every commit, so you don't need the secret in advance:

```sh
gitleaks git -v --no-banner .
```

Read the finding: the rule that matched, the file and line, and the commit and author. It points at the same commit the pickaxe did. Teams run tools like this in CI or a pre-commit hook to catch a secret before it is pushed.

### Ticket question 5: who has made the most commits?

**Predict first:** in `git log --oneline --graph`, Alice's name is on both merges. Does that change who "wins"?

```sh
git shortlog -sn --no-merges
git shortlog -sn
```

<!-- dojo-reveal: Answer -->

Without merges Bob has 7 and Alice 6. Counting merges Alice has 8, since she made both merge commits. "Most commits" depends on what you count, so say which. The ticket asks for non-merge commits: **Bob**.

<!-- /dojo-reveal -->

Write all five answers in `~/lab/case-notes.txt` (use `nano`, the editor, or `echo "…" >> ~/lab/case-notes.txt`).

---

## Decide: which command?

No running for this one. Match each question to the command that answers it best: `git blame`, `git log -p <file>`, `git log -S`, `git show`, `git diff a..b`.

1. Who last touched the `timeout` line of `config/app.yaml`?
2. Every change ever made to one file.
3. When a string first appeared in the project.
4. What a single commit changed.
5. How two branches differ.

<!-- dojo-reveal: Compare your picks -->

1. **`blame`.** It is per line, and it names the last touch.
2. **`log -p <file>`.** `blame` only shows the latest change to each line, so it can't show a deleted one.
3. **`log -S`.** `log -p` would show you everything and make you scan for it; `-S` filters to the commits that add or remove it.
4. **`show <commit>`.** `log -p` would show it too, but with every other commit around it.
5. **`diff a..b`.** `log` lists commits; `diff` compares the end states.

<!-- /dojo-reveal -->

---

## Stage: Compare

### Practice: compare two branches

`git diff <a>..<b>` shows everything that differs between two branches, effectively the diff a pull request would show a reviewer.

**Goal:** make a branch called `lab4-explore` that differs from `main` by exactly one changed line in `config/app.yaml` (the port, 8080 to 9090). **Done when:** `git diff main..lab4-explore` shows that one line.

<!-- dojo-reveal: Hint 1: where to start -->

You need a new branch, an edit, and a commit. Branches are made with the same command you used in lab 1.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the commands -->

`git switch -c` for the branch, any editor for the edit, then `git add` and `git commit`.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the whole thing -->

```sh
git switch -c lab4-explore
sed -i 's/port: 8080/port: 9090/' config/app.yaml
git add config/app.yaml
git commit -m "Lab 4: branch comparison example"
```

<!-- /dojo-reveal -->

**Predict first:** `git diff main..lab4-explore`. Will your change show as added or deleted? Then run it, and predict the other direction before you run `git diff lab4-explore..main`.

```sh
git diff main..lab4-explore
git diff lab4-explore..main
```

<!-- dojo-reveal: What you should see -->

The first reads as "what do I change in `main` to get `lab4-explore`", so the old port is a deletion (`-`) and the new one an addition (`+`). Swap the names and the signs flip. The first name is the "from", the second is the "to".

<!-- /dojo-reveal -->

Clean up (`-D`, because the branch was never merged):

```sh
git switch main
git branch -D lab4-explore
```

---

## Troubleshooting

| You see | Cause / fix |
|---|---|
| `fatal: bad revision 'abc123'` | A typo in the hash, or a branch that doesn't exist. Copy the hash from `git log --oneline`. |
| the screen stops at `(END)` or `:` | You're in the pager. Press `q`. |
| `gitleaks: command not found` | You're not in the student terminal, or the image is old. Ask the facilitator. |
| `fatal: not a git repository` | You're not in `~/lab/history-repo`. `cd` there. |
| `git shortlog` waits without printing | It's reading from the keyboard. Press Ctrl-D, and use `git shortlog -sn --no-merges HEAD`. |

---

## Exit

Write three lines, in the chat or on paper:

1. I was wrong that…
2. Next time I need to know who changed something, I'll start with…
3. A repo at work I'd search with `git log -S` is…

<!-- dojo-reveal: Say it in your own words (check yourself) -->

- A commit is a snapshot, an author, a message and a parent pointer; history is the chain of parents.
- `log` browses, `show` reads one commit, `blame` finds the last touch of each line, `log -p <file>` tells a file's whole story, `log -S` finds when text appeared or went.
- `blame` is "last touched", not "wrote" and not "to blame".
- A secret removed in a later commit is still in history: revoke it, don't just delete it. `gitleaks` finds one you don't know the text of.
- `git diff a..b` compares two branches, and swapping the names flips the signs.

<!-- /dojo-reveal -->

**Next:** [lab5.md](lab5.md): resolving a merge conflict and safely undoing a shared change.

---

## Challenge c2 (bonus)

Only when your class has achievements on (you see a score on your landing page). A challenge is a goal with no steps, in
a repo of your own, for extra points. Start it in the terminal:

```sh
dojo challenge start c2
cd ~/lab/challenge-repo
```

That makes your own repo `$USER/challenge-repo`, clones it to `~/lab/challenge-repo` and shows your brief. The brief is
saved as `~/challenge-c2.md` with your own names filled in; read it again any time with `glow ~/challenge-c2.md`. When you think
it's done:

```sh
dojo check c2
```

A wrong answer costs nothing. `dojo check hint c2` gives a hint for part of the points (hints already used stay used).

**Start over.** `dojo challenge reset c2` deletes `~/lab/challenge-repo` (including any uncommitted work),
builds a fresh copy and clones it, as often as you like. Use it if the repo is in a mess, or if you fixed it a way the
check can't recognise.

## The Detective

Someone changed a line in `config/settings.yaml` they shouldn't have, and nobody owns up to it. Your brief names the
line. Find the commit that introduced it and say whose it was.

**End result (what the check looks for)**

- Work in your own repo `<you>/challenge-repo`.
- Create a file called `answer.txt` on a branch called `case-<you>` and push it to Forgejo.
- It names the commit's short hash (7 or more characters) and the author's name, for example `abc1234 Jane Doe`.
