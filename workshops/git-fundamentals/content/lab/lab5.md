# Lab 5: Merge Conflicts & Safely Undoing a Change

**Goal:** by the end of this lab you will resolve a merge conflict you caused, and undo a mistake the right way for where it lives (your machine only, or already shared).

**Skills you build:** read conflict markers · resolve and finish a merge · reset (soft and hard) · recover a lost commit with `reflog` · revert · pick the right undo by where the commit is

**Level:** the conflict opener is a goal with hints (L3); the explanation after it and the undo tools are worked examples (L1), with the revert-the-revert task at L2.

**Time:** about 20 minutes (an estimate until the class dry run).

> **Starting here?** This lab needs the sample repo cloned. Run `dojo prep 5` to set that up; it's safe to run even if you did the earlier labs. Work from your `sample-training-repo` clone, on `main`. This lab creates its own throwaway branches and deletes them again.

> **Fast lane.** Resolved conflicts before? Cause one on Alice's role, resolve it, and undo a commit with `git revert`. When `dojo sensei check` shows *Conflict Zone*, *The Peacemaker* and *Time Traveller* as earned, jump to the [decide task](#decide-which-undo).

> **Short on time?** Do *Cause a conflict*, *What just happened*, the *Decide* task, then the `reset` and `revert` sections. Leave the `reflog` section and the break-fix for later.

---

## Warm-up

A mix from Labs 1 to 4, no notes. Answers are below.

1. Put the loop in order: `git push`, `git add`, a pull request, edit, `git switch -c`, `git commit`.
2. Which command answers "who last changed this line?"
3. Which undo works on an edit you never staged?
4. Where does `git stash` keep your work?

<!-- dojo-reveal: Show the answers -->

1. `git switch -c`, edit, `git add`, `git commit`, `git push`, a pull request.
2. `git blame <file>`.
3. `git restore <file>`.
4. Outside every branch, in your local repo.

<!-- /dojo-reveal -->

---

## Stage: Cause a conflict

**Goal.** Two branches both change Alice's role in `roster/team.yaml`. Get a branch `conflict-b` whose role for Alice ends up as **Principal Engineer**, containing the work of *both* branches. **Done when:** `git log --oneline --graph -4` shows a merge commit and `grep -c "<<<<" roster/team.yaml` prints `0`.

Set it up with what you already know (a branch off `main` for each side, a different role on each, a commit on each), then merge. You're allowed to get stuck. Try for a few minutes before you open a hint; the facilitator will ask what you tried.

| Branch | Alice's role |
|---|---|
| `conflict-a` | Senior Engineer |
| `conflict-b` | Principal Engineer |

<!-- dojo-reveal: Hint 1: setting it up -->

Both branches start from `main`, so switch back to `main` before you create the second one.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the commands for the setup -->

```sh
git switch main
git switch -c conflict-a
# edit roster/team.yaml: Alice's role is Senior Engineer
git add roster/team.yaml
git commit -m "conflict-a: update Alice's role"
git switch main
git switch -c conflict-b
# edit the same line: Principal Engineer
git add roster/team.yaml
git commit -m "conflict-b: update Alice's role"
```

**Prefer the terminal?** `sed -i '/Alice Engineer/{n;s/role: .*/role: Senior Engineer/}' roster/team.yaml` (changes only the line after Alice's name), then `Principal Engineer` on the second branch.

<!-- /dojo-reveal -->

**Predict first:** you're on `conflict-b` and run `git merge conflict-a`. Will git finish on its own?

```sh
git merge conflict-a
git status
```

<!-- dojo-reveal: What you should see -->

Git does not finish. It reports `CONFLICT (content): Merge conflict in roster/team.yaml` and `Automatic merge failed`, and `git status` says you are in the middle of a merge with the file under "Unmerged paths".

<!-- /dojo-reveal -->

**Investigate:** open `roster/team.yaml`. Which block is yours, and which is incoming?

<!-- dojo-reveal: Answer -->

Everything between `<<<<<<< HEAD` and `=======` is your **current** branch (`conflict-b`: Principal Engineer). Everything between `=======` and `>>>>>>> conflict-a` is the **incoming** one (Senior Engineer).

<!-- /dojo-reveal -->

**Resolve it.** Try first. Then, if stuck:

<!-- dojo-reveal: Hint 1: a nudge -->

Git wrote markers into the file. The file isn't valid until they're gone, and git won't remove them for you.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: what to do -->

Keep the version you want, delete **all three** marker lines, then tell git it's resolved.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact commands -->

Edit the file so Alice has `role: Principal Engineer` and no marker lines, then:

```sh
git add roster/team.yaml
git commit
git log --oneline --graph -4
```

Git pre-fills a merge message; accepting it is fine. If you get truly lost, `git merge --abort` returns you to before the merge so you can start again.

<!-- /dojo-reveal -->

---

## What just happened

A merge combines two lines of history. Git compares both branches against the commit they came from (their common ancestor). If only one side changed a line, it takes that change. If **both sides changed the same line differently**, git can't know which you meant, so it stops and asks you. A conflict is a question git can't answer, not an error.

```mermaid
flowchart RL
  M["merge commit<br/>(resolved)"] --> B["conflict-b<br/>Principal"]
  M --> A["conflict-a<br/>Senior"]
  B --> BASE["main"]
  A --> BASE
```

The markers are in the file, so a conflicted file won't build or parse until you've cleaned them up. Saving the file isn't enough to finish: `git add` tells git "this conflict is resolved", and the commit completes the merge. That commit has **two parents**, one for each side, which is what makes it a merge.

**Check yourself:** which is true of the commit that finishes a conflicted merge?

- A. It has exactly one parent, the branch tip you merged into.
- B. It has two parents.
- C. It has no parent, because it's a new combination.
- D. It can't be undone.

<!-- dojo-reveal: Answer -->

**B.** A thinks a merge copies one side. C confuses new content with a new root. D is fear of merging: a merge commit is a normal commit and can be reverted (you'll see how below).

<!-- /dojo-reveal -->

Clean up:

```sh
git switch main
git branch -D conflict-a conflict-b
```

---

## In this lab

| Command | What it does |
|---|---|
| `git merge <branch>` | Combine another branch's commits into the current branch |
| `git merge --abort` | Back out of a conflicted merge and return to before it |
| `git add` + `git commit` | Mark a conflict resolved and finish the merge |
| `git reset --soft HEAD~1` | Undo the last commit, keeping its changes staged |
| `git reset --hard HEAD~1` | Undo the last commit and discard its changes |
| `git reflog` | List where `HEAD` has been, so a "lost" commit can be found and rescued |
| `git revert <commit>` | Undo a commit by adding a new commit that reverses it |
| `git log --oneline -n` | Show only the last `n` commits |

---

## Stage: Undo a change safely

### Decide: which undo?

The right way to undo depends on **whether anyone else could already have it**. For each situation, name the tool and the question you asked yourself. No running yet.

| Situation | Your pick |
|---|---|
| 1. An edit you never committed | ? |
| 2. Committed, not pushed, and you want the edit back to commit again properly | ? |
| 3. Committed, not pushed, and the change is worthless | ? |
| 4. Committed **and pushed** to a branch others use | ? |

**Pair up.** Before you open the answers, spend a minute comparing yours with a neighbour (or say them aloud in the chat). Where did you differ? Defend your pick in one sentence.

<!-- dojo-reveal: Compare your picks -->

1. **`git restore`** (Lab 2). Only your working tree is affected.
2. **`git reset --soft HEAD~1`**. History nobody else has, and the change stays staged.
3. **`git reset --hard HEAD~1`**. Same, but the change is thrown away.
4. **`git revert`**. It adds a new commit, so history only moves forward and anyone who pulls just gets one more normal commit.

The question under all four: **has anyone else got it?**

<!-- /dojo-reveal -->

### Committed, but not pushed: reset

`git reset` moves your branch pointer (and `HEAD`) back to an earlier commit. `HEAD~1` means "one commit before `HEAD`", the parent of your current commit. The flag decides what happens to the changes in the commit you stepped back over:

| Flag | The commit | Staging area | Working tree |
|---|---|---|---|
| `--soft` | undone | changes **kept staged** | untouched |
| `--hard` | undone | cleared | **reset to match: edits lost** |

Make a commit to undo, on a new branch off `main`:

```sh
git switch main
git switch -c undo-demo
echo "- name: Oops Entry" >> roster/team.yaml
git add roster/team.yaml
git commit -m "Oops, wrong entry"
```

**Predict first:** `git reset --soft HEAD~1`. What will `git status` show, and will the line still be in the file?

```sh
git reset --soft HEAD~1
git status
```

<!-- dojo-reveal: What you should see -->

The commit is gone from the log, and `roster/team.yaml` is under "Changes to be committed", exactly as if you'd just run `git add`. Nothing was lost.

<!-- /dojo-reveal -->

**Predict first:** commit it again, then `git reset --hard HEAD~1`. Will the "Oops Entry" line survive?

```sh
git commit -m "Oops, wrong entry"
git reset --hard HEAD~1
git status
```

<!-- dojo-reveal: What you should see -->

Clean tree, and the line is gone. `--hard` also discards any *other* uncommitted edits in your working directory, with no confirmation. Only use it when you are sure.

<!-- /dojo-reveal -->

### Lost a commit? Find it with the reflog

That `--hard` reset felt final. For a **committed** change it is not: git keeps a private diary of everywhere `HEAD` has been, called the **reflog**, and the commit you stepped back over is still in the object store for weeks. (Uncommitted edits are different: the reset really does destroy those, because git never recorded them.)

**Predict:** you just reset away the commit "Oops, wrong entry". Does `git log` still show it? Does `git reflog` still show it?

```sh
git log --oneline -3
git reflog -5
```

<!-- dojo-reveal: What you should see -->

`git log` no longer lists it. `git reflog` does: a line such as `abc1234 HEAD@{1}: commit: Oops, wrong entry` just under `HEAD@{0}: reset: moving to HEAD~1`. `HEAD@{n}` means "where `HEAD` was n moves ago".

<!-- /dojo-reveal -->

**Goal:** bring that commit back on a new branch called `rescued`, without touching `undo-demo`. **Done when:** `git log --oneline -1 rescued` shows "Oops, wrong entry".

<!-- dojo-reveal: Hint 1: a nudge -->

A branch is just a label on a commit. Make a new one, and tell it which commit to point at, using the reflog to find the commit.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the steps -->

`git switch -c <name> <commit>` creates a branch at any commit. The commit can be a hash from `git reflog`, or `HEAD@{1}` if the commit is the second line.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact commands -->

```sh
git switch -c rescued 'HEAD@{1}'
git log --oneline -1
git switch undo-demo
git branch -D rescued
```

(Use the hash from your own `git reflog` if line 2 is not the commit you want.)

<!-- /dojo-reveal -->

The reflog is local to your clone, never pushed, and expires after a while (about 90 days for reachable, 30 for unreachable commits). It is the safety net behind `reset`, `rebase` and a lot of "I think I lost my work" moments.

### Committed and pushed: revert

**Do not use `git reset` here.** Rewriting history somebody else already pulled breaks their local repo: their copy still has the commit you erased, and git sees two histories that disagree.

**Check yourself:** a teammate pushed a bad commit to `main` an hour ago and others have pulled. You run `git reset --hard HEAD~1` and force-push. What happens?

- A. Everyone's repo updates and the commit vanishes.
- B. Others' clones still have the commit and now disagree with the server.
- C. The server refuses and nothing changes.
- D. It works; force-push is always safe.

<!-- dojo-reveal: Answer -->

**B.** A thinks git syncs by itself. C is sometimes true (a protected `main` refuses a force-push), and that's *why* it is protected, but it isn't the lesson. D is dangerous overconfidence.

<!-- /dojo-reveal -->

`git revert <commit>` adds a new commit that does the opposite. Make a commit to revert:

```sh
echo "- name: Reverted Later" >> roster/team.yaml
git add roster/team.yaml
git commit -m "Example commit to revert"
```

**Predict first:** after `git revert HEAD --no-edit`, will the original commit still be in `git log`? (`--no-edit` accepts git's auto-generated message.)

```sh
git revert HEAD --no-edit
git log --oneline -3
```

<!-- dojo-reveal: What you should see -->

Yes, both are there: a new "Revert ..." commit on top, and your original underneath. The file is back to what it was, and history records both the mistake and the fix, which is what makes it safe once something is shared.

<!-- /dojo-reveal -->

**Modify:** revert **the revert**. Predict first: what happens to the "Reverted Later" line?

<!-- dojo-reveal: Hint, then the answer -->

Run `git revert HEAD --no-edit` again. A revert is just a commit, so it can be reverted too: the line **comes back**. Use `git log --oneline -4` to see all four commits.

<!-- /dojo-reveal -->

Clean up:

```sh
git switch main
git branch -D undo-demo
```

---

## Break-fix: the typo you already pushed

Your last commit changes a role to a typo, and you pushed it an hour ago. Make that situation yourself, on a throwaway branch of your own repo:

```sh
git switch -c undo-fix-yourname
sed -i '/Alice Engineer/{n;s/role: .*/role: Software Enginer/}' roster/team.yaml
git add roster/team.yaml
git commit -m "Update Alice's role"
git push -u origin undo-fix-yourname
```

**Goal:** undo that commit **without rewriting history**, and push the fix. **Done when:** `git log --oneline -3` shows both commits, `roster/team.yaml` has Alice's original role, and `git status` says the branch is up to date with `origin/undo-fix-yourname`.

Debug it like a problem: **reproduce**, **read** the state, **guess**, **try**, **verify**.

<!-- dojo-reveal: Hint 1: a nudge -->

Has the commit been pushed? Then who else might already have it?

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the command to use -->

Which command *adds* a commit that reverses another?

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact commands -->

```sh
git revert HEAD --no-edit
git push
git log --oneline -3
git status
```

A plain `git push` works because the revert is a normal new commit on top: no force needed. (After a `git reset` you'd have needed `--force`, which is the sign that history changed.)

<!-- /dojo-reveal -->

Clean up the branch here and on the server:

```sh
git switch main
git push origin --delete undo-fix-yourname
git branch -D undo-fix-yourname
```

---

## Troubleshooting

| You see | Cause / fix |
|---|---|
| `CONFLICT (content): Merge conflict in roster/team.yaml` | Both sides changed the same lines. Edit the file, remove the markers, `git add`, `git commit`. |
| `Automatic merge failed; fix conflicts and then commit the result.` | The same. You are mid-merge until you commit (or `git merge --abort`). |
| `error: you need to resolve your current index first` | A conflict is still open. Resolve it and `git add` the file. |
| `fatal: You have not concluded your merge (MERGE_HEAD exists).` | Finish with `git commit`, or back out with `git merge --abort`. |
| `error: Your local changes to the following files would be overwritten by merge` | Commit or `git stash` your edit first. |
| `! [rejected] ... the tip of your current branch is behind` | The server has commits you don't. `git pull`, then push. Don't force it. |

---

## Exit

Write these down, in the chat or on paper:

1. The part of today I predicted wrongly most often was…
2. Before any undo I'll ask "has anyone else got it?" Here is one example from my own work: …
3. **Transfer.** A teammate says: "I think I committed our API key to the repo yesterday." Write the first three things you'd do.
4. One command from today I'll put on a sticky note: …

<!-- dojo-reveal: Compare your plan for 3 -->

1. **Don't just delete it and commit again.** It is still in history (Lab 4).
2. **Revoke and rotate the key** now, treating it as public.
3. **Find it:** `git log -S"<text>"` or `gitleaks git`, to learn which commits and branches have it. Then decide with the team whether to rewrite history, knowing what that costs everyone who has cloned.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Say it in your own words (check yourself) -->

- **Conflict:** both branches changed the same line, so git can't choose. It marks `<<<<<<<` / `=======` / `>>>>>>>`; you resolve by hand, then `git add` and `git commit`. `git merge --abort` bails out.
- **Not committed:** `git restore`. **Committed, not shared:** `git reset` (`--soft` keeps changes staged, `--hard` discards). **Committed and shared:** `git revert`.
- If you ever think you've lost a commit, it is almost certainly still there: `git reflog` lists every commit `HEAD` recently pointed at, and `git switch -c rescue <hash>` brings one back.

<!-- /dojo-reveal -->

You've now covered the full loop (Lab 1) plus the most common "something went sideways" tools.

**Next:** [lab6.md](lab6.md): how branches combine (fast-forward, merge commit, rebase), copying one commit with cherry-pick, and what `git pull` really does. Then [lab7.md](lab7.md) (tidy history) and [lab8.md](lab8.md) (the team toolkit). See [README.md](README.md) for the quick reference.

---

## Capstone (bonus)

Only when your class has achievements on (you see a score on your landing page). A capstone is a goal with no steps, in
a repo of your own, for extra points. Start it in the terminal:

```sh
dojo challenge start capstone
cd ~/lab/challenge-repo
```

That makes your own repo `$USER/challenge-repo`, clones it to `~/lab/challenge-repo` and shows your brief. The brief is
saved as `~/capstone.md` with your own names filled in; read it again any time with `glow ~/capstone.md`. When you think
it's done:

```sh
dojo check capstone
```

A wrong answer costs nothing. `dojo check hint capstone` gives a hint for part of the points (hints already used stay used).

**Start over.** `dojo challenge reset capstone` deletes `~/lab/challenge-repo` (including any uncommitted work),
builds a fresh copy and clones it, as often as you like. Use it if the repo is in a mess, or if you fixed it a way the
check can't recognise.

## The Great Merge

It's release day. Alice's `feature-a` and Bob's `feature-b` are both finished and have to ship together on `main`, but
the release has three problems hiding in it:

1. Both features added their line to the end of `CHANGELOG.md`, so git can't combine them on its own.
2. A commit on `feature-b`, "Make deploys faster", set `timeout_seconds` to 0 and breaks every deploy.
3. Alice committed her `debug.log` test output on `feature-a`, and nothing stops it happening again.

Get a clean release onto `main`. How you do it is up to you, as long as the end result below is true. Everything you
need is in the labs: Lab 2 (`.gitignore`, untracking a file), Lab 4 (reading history) and Lab 5 (conflicts and `git revert`).

**About the branches.** Both feature branches are already in your clone, but only as remote-tracking branches, so
`git branch` shows just `main`. See them with `git branch -a` (`origin/feature-a`, `origin/feature-b`). You can merge
`origin/feature-a` straight in, or make a local copy to look around first:

```sh
git switch feature-a        # creates a local feature-a that tracks origin/feature-a
git log --oneline main..feature-a
git switch main
```

If they ever seem missing, `git fetch origin` brings them down.

**End result (what the check looks for)**

- Work in your own repo `<you>/challenge-repo`.
- `main` changes only through a **merged pull request** (from any branch, built any way you like). Pushing straight to `main` fails the check.
- `CHANGELOG.md` on `main` has **both** feature lines and none of the `<<<<<<<`, `=======`, `>>>>>>>` marker lines.
- `config/settings.yaml` on `main` has `timeout_seconds: 30`. Revert the commit, fix the value forward, or leave that commit out of your merge: all count.
- `debug.log` is **not** on `main`, and `.gitignore` on `main` ignores it (a rule like `*.log`).
- The **history is intact**: every commit `main` started with is still there. A force-push, or rebasing or squashing `main`, fails the check. Never rewrite shared history.
