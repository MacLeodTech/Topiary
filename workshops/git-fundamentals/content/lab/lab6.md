# Lab 6: How Branches Combine

**Goal:** by the end of this lab you will be able to predict what a merge will do, bring one branch up to date with a rebase, copy a single commit with cherry-pick, and explain what `git pull` really does when your branch and the server's have both moved.

**Skills you build:** tell a fast-forward from a merge commit · rebase a branch · choose merge or rebase · copy one commit · read diverged branches · pull with intent

**Level:** L1 for merge and rebase, L2 for the rebase conflict and cherry-pick (goals with hints), L2 for the diverged pull.

**Time:** about 20 minutes (an estimate until the class dry run).

> **Starting here?** This lab needs the sample repo cloned. Run `dojo prep 6` to set that up; it's safe to run even if you did the earlier labs. Work from your `sample-training-repo` clone. Everything you create here is local, except one throwaway branch in step 7 that you delete at the end. You never change `main`: you practise on a copy called `trunk`.

> **Fast lane.** Know merge, rebase and cherry-pick? Make a practice `trunk`, fast-forward one branch into it, rebase another onto it and cherry-pick a commit. When `dojo sensei check` shows *Join Forces*, *Replay* and *Cherry Picker* as earned, jump to the [decide task](#decide-merge-or-rebase) and then do step 7.

> **Short on time?** Do steps 1 to 4, 6 and 7 and the *Decide* task. Leave step 5 (a rebase that hits a conflict) and step 8 for later.

---

## Warm-up

From Lab 5, no notes. Answers are below.

1. Which three marker lines does git put in a file during a conflict?
2. A commit is already pushed and wrong. Reset or revert?
3. What does `git merge --abort` do?

<!-- dojo-reveal: Show the answers -->

1. `<<<<<<<`, `=======` and `>>>>>>>`.
2. Revert. Reset rewrites history, and someone may already have the commit.
3. It backs out of a merge that stopped on a conflict and puts the branch back as it was.

<!-- /dojo-reveal -->

---

## The idea: a branch is a label on a chain

Lab 4 said history is a chain of commits, each pointing at its parent. A **branch** is just a label on one commit in that chain. "Combining" two branches means deciding what the chain looks like afterwards. Git has three ways to do it:

```mermaid
flowchart LR
  subgraph FF["Fast-forward"]
    direction LR
    a1((A)) --> a2((B)) --> a3((C))
  end
  subgraph MC["Merge commit"]
    direction LR
    b1((A)) --> b2((B)) --> b4(("M"))
    b1 --> b3((C)) --> b4
  end
  subgraph RB["Rebase"]
    direction LR
    c1((A)) --> c2((B)) --> c3(("C'"))
  end
```

- **Fast-forward.** One branch is simply behind the other, so git moves the label forward. No new commit.
- **Merge commit.** Both branches have commits the other lacks. Git adds a new commit with **two parents** that joins them.
- **Rebase.** Instead of joining, git replays your commits on top of the other branch, as **new copies** (`C'`). History stays a straight line.

All three end with the same files. They differ in the shape of the history, and in what is safe to do to commits other people already have.

---

## In this lab

| Command | What it does |
|---|---|
| `git merge <branch>` | Bring a branch into the one you are on: a fast-forward if possible, otherwise a merge commit |
| `git rebase <branch>` | Replay the commits of the current branch on top of `<branch>` |
| `git rebase --continue` / `--abort` | Carry on after fixing a conflict / give up and go back |
| `git cherry-pick <commit>` | Copy one commit onto the current branch as a new commit |
| `git fetch` | Download the remote's new commits without touching your files |
| `git pull --rebase` / `--no-rebase` | Fetch, then rebase or merge your work onto it |
| `git log --oneline --graph --decorate` | Draw the branches so you can see the shape |

---

## Stage: Get ready

### 1. Make a practice trunk

You will merge a lot in this lab. Do it on a copy of `main` so the real one is never touched.

```sh
git switch main
git switch -c trunk
git branch --show-current
```

`trunk` plays the part of `main` for the rest of the lab. Its starting point is the same commit as `main`.

---

## Stage: Fast-forward

### 2. A branch that trunk has not moved away from

Make a branch with two commits of its own. Nothing else touches `trunk` while you do.

```sh
git switch -c ff-demo
echo "one" > ff1.txt
git add ff1.txt
git commit -m "Add ff1"
echo "two" > ff2.txt
git add ff2.txt
git commit -m "Add ff2"
git switch trunk
```

**Your turn:** predict what `git merge ff-demo` will do. Will git create a merge commit? Where will the `trunk` label end up? Then run it and draw the result.

```sh
git merge ff-demo
git log --oneline --graph --decorate -4
```

<!-- dojo-reveal: What you should see -->

Git prints `Fast-forward` and **no new commit** is made. `trunk` and `ff-demo` now point at the same commit, and the log is a straight line with your two commits on top. `trunk` had not moved since `ff-demo` branched off it, so there was nothing to join: git just slid the label forward.

<!-- /dojo-reveal -->

---

## Stage: A real merge

### 3. Two branches that both moved

Now make two branches from the same starting point, each with one commit in a different file, so they cannot conflict.

```sh
git switch -c feat-a
echo "a" > a.txt
git add a.txt
git commit -m "Add a"
git switch trunk
git switch -c feat-b
echo "b" > b.txt
git add b.txt
git commit -m "Add b"
git switch trunk
```

**Your turn:** you are about to merge `feat-a` and then `feat-b` into `trunk`. **Predict** which merge will be a fast-forward and which will create a merge commit, and why. Then run them.

```sh
git merge feat-a
git merge feat-b -m "Merge feat-b into trunk"
git log --oneline --graph --decorate -6
```

<!-- dojo-reveal: What you should see -->

`feat-a` fast-forwards: `trunk` had not moved since `feat-a` branched. Once it has, `feat-b` is no longer a descendant of `trunk`: both have a commit the other lacks, so git creates a **merge commit** (`Merge made by the 'ort' strategy`) and the graph shows a diamond. Without `-m`, git opens an editor so you can write the merge message.

<!-- /dojo-reveal -->

**Investigate:** a merge commit is a commit like any other. Look inside it, the way you did in Lab 1. What is different about it?

```sh
git cat-file -p HEAD
```

<!-- dojo-reveal: Answer -->

It has **two `parent` lines**: one for each branch it joined. Every ordinary commit has one. That is what makes it a merge, and it is how `git log --graph` knows where to draw the diamond.

<!-- /dojo-reveal -->

**Check yourself:** `trunk` has one commit that `feat` does not have, and `feat` has one commit that `trunk` does not have. You are on `trunk` and run `git merge feat`. What happens?

- A. A fast-forward
- B. A merge commit with two parents
- C. A rebase
- D. Git refuses, because the branches have diverged

<!-- dojo-reveal: Answer -->

**B.** Fast-forward (A) needs one branch to be strictly behind the other. Merge never rebases (C). Git refuses (D) only if both changed the same lines, and then it is a conflict, not a refusal (Lab 5). Diverged branches are exactly what a merge commit is for.

<!-- /dojo-reveal -->

---

## Stage: Rebase

### 4. Replay instead of join

`feat-c` branches off `trunk`, and then `trunk` moves on. Rather than a merge commit, you will move your commit so it sits on top of the new `trunk`.

```sh
git switch -c feat-c
echo "c" > c.txt
git add c.txt
git commit -m "Add c"
git switch trunk
echo "t" > t.txt
git add t.txt
git commit -m "Add t on trunk"
git switch feat-c
git log --oneline --graph --decorate trunk feat-c -4
```

Note the short hash of "Add c". **Your turn:** predict what the log will look like after `git rebase trunk`, and whether "Add c" will keep the same hash.

```sh
git rebase trunk
git log --oneline --graph --decorate trunk feat-c -4
```

<!-- dojo-reveal: What you should see -->

The log is a straight line: "Add c" now sits on top of "Add t on trunk". Its **hash has changed**. A commit's hash is computed from its contents *and its parent* (Lab 1), so a new parent means a new commit. Git made a copy of "Add c" on the new base and left the original behind, abandoned. That is why people say rebase "rewrites history".

<!-- /dojo-reveal -->

Now finish the job. `feat-c` is directly ahead of `trunk`, so what will the merge be?

```sh
git switch trunk
git merge feat-c
```

<!-- dojo-reveal: What you should see -->

A fast-forward, with no merge commit. **Rebase, then fast-forward** gives a perfectly linear history, which is why some teams insist on it. Others prefer the merge commit, because it records that a branch existed. You will choose below.

<!-- /dojo-reveal -->

**The one rule.** Never rebase commits that you have already pushed and someone else may have pulled. The rebase makes *new* commits and throws the old ones away, so your teammate's copy no longer matches yours. It is the same reason Lab 5 uses `revert`, not `reset`, on shared work.

**Check yourself:** you rebased a branch you had already pushed, and `git push` now says it was rejected. What would force it through, and why shouldn't you do that on a shared branch?

<!-- dojo-reveal: Answer -->

`git push --force` (or the safer `--force-with-lease`) overwrites the server's branch with your rewritten one. Anyone who already pulled the old commits now has history that disagrees with the server, and their next pull is a mess. On a branch only you use, `--force-with-lease` is fine. On a shared branch, don't: merge instead.

<!-- /dojo-reveal -->

### 5. When the rebase hits a conflict

A rebase replays your commits one at a time, so it can conflict like a merge can. Set one up: `trunk` and `feat-d` change the same line of the same file.

```sh
git switch trunk
echo "color: red" > shared.txt
git add shared.txt
git commit -m "Add shared.txt"
git switch -c feat-d
echo "color: blue" > shared.txt
git commit -am "feat-d: blue"
git switch trunk
echo "color: green" > shared.txt
git commit -am "trunk: green"
git switch feat-d
```

**Predict, then run:** `git rebase trunk`. Will it succeed? In the conflict markers, whose line sits above `=======`, `trunk`'s or yours?

```sh
git rebase trunk
git status
```

<!-- dojo-reveal: What you should see -->

It stops: `CONFLICT (content): Merge conflict in shared.txt`, and `git status` says you are in the middle of a rebase. Above `=======` (after `<<<<<<< HEAD`) is **trunk's** line, the base you are rebasing onto. Below it is **your** commit. That is the reverse of what you may expect, because git is building the new commit on top of `trunk`, so `trunk` is "current" while it replays yours.

<!-- /dojo-reveal -->

**Goal:** finish the rebase so `feat-d` sits on top of `trunk` and `shared.txt` says `color: blue`. **Done when:** `git status` shows no rebase in progress, and `git log --oneline trunk..feat-d` shows one commit.

<!-- dojo-reveal: Hint 1: a nudge -->

It is the same job as Lab 5: decide what the file should say and remove the markers. One thing is different at the end: you are not making a new commit by hand.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the steps -->

Edit the file, `git add` it, then tell the rebase to carry on with `git rebase --continue`. An editor opens with your commit message; save and close it. If you want out, `git rebase --abort` puts everything back.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact commands -->

```sh
echo "color: blue" > shared.txt
git add shared.txt
git rebase --continue
git log --oneline --graph --decorate trunk feat-d -4
```

<!-- /dojo-reveal -->

---

## Decide: merge or rebase

No running for this one. For each situation, pick **merge** or **rebase**, and say why in a sentence.

1. Your feature branch is local and unpushed, and `main` has moved on. You want it up to date before opening a PR.
2. A teammate has pulled your pushed feature branch and is building on it.
3. A finished pull request is ready to go into `main`, and you want the history to show it was a PR.
4. You made five messy "WIP" commits locally and want a tidy history before sharing.

**Pair up.** Before you open the answers, spend a minute comparing yours with a neighbour (or say them aloud in the chat). Where did you differ? Defend your pick in one sentence.

<!-- dojo-reveal: Compare your picks -->

1. **Rebase** is fine: nobody else has these commits, so rewriting them hurts no one. A merge of `main` into your branch also works; teams differ.
2. **Merge.** Rebasing would rewrite commits your teammate already has.
3. **Merge**, which is what the PR button does. The merge commit records that the branch existed and when it landed.
4. **Rebase**, in its interactive form (`git rebase -i HEAD~5`) to squash or reword commits, again only because they are unpushed.

The rule of thumb: **rebase your own unpushed work, merge everything shared.**

<!-- /dojo-reveal -->

---

## Stage: Copy one commit

### 6. Take the hotfix, leave the rest

A branch has two commits: a hotfix you need now, and a half-done feature you do not. A merge would bring both.

```sh
git switch trunk
git switch -c fix-branch
echo "patched" > hotfix.txt
git add hotfix.txt
git commit -m "Hotfix: patch the login"
echo "wip" > extra.txt
git add extra.txt
git commit -m "Half-done feature"
git switch trunk
```

**Goal:** get only the hotfix onto `trunk`. **Done when:** `hotfix.txt` exists on `trunk`, `extra.txt` does not, and `git log --oneline -1` shows "Hotfix: patch the login".

<!-- dojo-reveal: Hint 1: a nudge -->

`git merge fix-branch` would bring both commits. Is there a command that takes **one** commit from somewhere else?

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the command and its argument -->

`git cherry-pick <commit>`. You need the hotfix commit's hash from `git log --oneline fix-branch`. Notation from Lab 5 helps: the hotfix is the parent of the branch tip.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact commands -->

```sh
git log --oneline fix-branch -3
git cherry-pick fix-branch~1
git log --oneline -2
ls
```

<!-- /dojo-reveal -->

<!-- dojo-reveal: What to notice -->

The cherry-picked commit has a **new hash**: it is a copy, applied on top of `trunk` (the same reasoning as rebase). The original still sits on `fix-branch`. Use it for back-porting a fix to a release branch, or rescuing one good commit from a messy branch, and don't use it as a substitute for merging: if you later merge `fix-branch` too, the same change arrives twice. `git cherry-pick -x <commit>` adds "(cherry picked from ...)" to the message, so a reader can trace the copy.

<!-- /dojo-reveal -->

---

## Stage: Pull, for real

### 7. What `git pull` really does

Until now `git pull` was one word that made things current. It is actually two jobs: **fetch** (download the server's new commits) and then **merge or rebase** them into your branch. This step makes the two jobs visible, by having a "teammate" push to the same branch you are working on.

First, your branch. Push it, so the server has a copy:

```sh
cd ~/lab/sample-training-repo
git switch main
git switch -c sync-$(whoami)
echo "mine 1" > mine1.txt
git add mine1.txt
git commit -m "Add mine1"
git push -u origin sync-$(whoami)
```

Now a second clone of the same repo plays your teammate. They add a commit to your branch and push it:

```sh
cd ~/lab
git clone http://git-server:3000/training/sample-training-repo.git teammate
cd teammate
git switch sync-$(whoami)
echo "teammate" > team1.txt
git add team1.txt
git commit -m "Teammate adds team1"
git push
```

Back in your own clone, you do not know that. You add another commit and try to push it.

**Your turn:** predict what the push will do.

```sh
cd ~/lab/sample-training-repo
echo "mine 2" > mine2.txt
git add mine2.txt
git commit -m "Add mine2"
git push
```

<!-- dojo-reveal: What you should see -->

`! [rejected] ... (fetch first)`: the server's branch has a commit you do not have, so accepting yours would lose it. Git protects the shared branch. Nothing was lost on either side.

<!-- /dojo-reveal -->

**Your turn:** `git fetch` downloads the server's commits. **Predict:** will the files in your working tree change? Will `git status` say anything new? Then look at the shape.

```sh
git fetch
git status
git log --oneline --graph --decorate sync-$(whoami) origin/sync-$(whoami)
```

<!-- dojo-reveal: What you should see -->

Your files did not change: `fetch` only updates your record of the server (`origin/sync-...`). `git status` now says `Your branch and 'origin/...' have diverged, and have 1 and 1 different commits each`, and the graph shows a fork: your "Add mine2" and the teammate's commit, both on top of "Add mine1". Those are the two diverged branches from step 3, so the answer is the same: **join them** or **replay yours on top**.

<!-- /dojo-reveal -->

**Your turn:** run a plain `git pull` and read what happens.

```sh
git pull
```

<!-- dojo-reveal: What you should see -->

Recent git refuses: `fatal: Need to specify how to reconcile divergent branches`. It will not choose between a merge and a rebase for you. (Older versions silently merged.) The hint lists your options: `git pull --no-rebase` (merge), `git pull --rebase`, or `git pull --ff-only` (refuse unless it is a fast-forward).

<!-- /dojo-reveal -->

**Decide:** pick one and run it. Then push.

```sh
git pull --rebase
git log --oneline --graph --decorate -4
git push
```

<!-- dojo-reveal: Compare the two choices -->

- **`git pull --rebase`** replays "Add mine2" on top of the teammate's commit: a straight line, and a new hash for your commit. Safe here because you had not pushed "Add mine2" yet.
- **`git pull --no-rebase`** adds a merge commit with two parents: a diamond, and your commit keeps its hash.
- **`git pull --ff-only`** would have refused: that is the safest default, because it never creates anything by surprise.

You can set a default for all your repos, so you are not asked every time: `git config --global pull.rebase false` (always merge), `true` (always rebase) or `git config --global pull.ff only`. Whichever your team picks, a push after the pull now works, because your branch is ahead of the server's.

<!-- /dojo-reveal -->

**Check yourself:** write `git pull` as two commands.

<!-- dojo-reveal: Answer -->

`git fetch`, then `git merge origin/<branch>` (or `git rebase origin/<branch>` with `--rebase`). Seeing it as two steps explains the rejection above: the push failed because you had not yet fetched, and the divergence only became visible, and fixable, once you did.

<!-- /dojo-reveal -->

### 8. Clean up

Delete everything you made in this lab. The `-D` is needed because most of these branches were never merged into `main`:

```sh
git switch main
git push origin --delete sync-$(whoami)
git branch -D sync-$(whoami) trunk ff-demo feat-a feat-b feat-c feat-d fix-branch
rm -rf ~/lab/teammate
git fetch --prune
git status
```

---

## Troubleshooting

| You see | Cause / fix |
|---|---|
| `! [rejected] ... (fetch first)` | The server has commits you do not have. `git pull --rebase` (or `--no-rebase`), then `git push`. Do not force it. |
| `fatal: Need to specify how to reconcile divergent branches` | Both sides have new commits. Choose: `git pull --rebase`, `git pull --no-rebase`, or set `pull.rebase`. |
| `fatal: Not possible to fast-forward, aborting.` | You asked for `--ff-only` but the branches have diverged. Use `git pull --rebase` or `--no-rebase`. |
| `CONFLICT (content): Merge conflict in <file>` during a rebase | Fix the file, `git add` it, then `git rebase --continue`. To give up, `git rebase --abort`. |
| `You are currently rebasing` in `git status` | A rebase is paused. Finish with `git rebase --continue` or back out with `git rebase --abort`. |
| `The previous cherry-pick is now empty` | The change is already on this branch. Skip it with `git cherry-pick --skip`. |
| `error: could not apply <hash>... <message>` | The cherry-pick or rebase hit a conflict. Resolve it like Lab 5, then `git add` and `--continue`. |
| `Updates were rejected because the tip of your current branch is behind` after a rebase | You rewrote commits that were already pushed. If nobody else uses the branch, `git push --force-with-lease` (Lab 7). Otherwise merge instead. |

---

## Exit

Run `dojo quiz post`: the same ten questions as at the start. It shows each answer, why, and how your score changed. Taking it is the last step the certificate needs (your score does not matter); `dojo sensei check` lists it as *Show What You Learned*.

Write three lines, in the chat or on paper:

1. Something I predicted wrongly today was…
2. Before I rebase a branch, I will ask…
3. At work I would update a feature branch with… because…

<!-- dojo-reveal: Say it in your own words (check yourself) -->

- A branch is a label on a chain of commits. Combining branches decides the shape of the chain.
- **Fast-forward:** one branch is behind, so the label moves. **Merge commit:** both moved, so a commit with two parents joins them. **Rebase:** your commits are replayed as copies on a new base, so they get new hashes.
- Rebase your own unpushed work. Merge anything shared. Never rebase commits someone else may have pulled.
- `git cherry-pick <commit>` copies one commit. It gets a new hash.
- `git pull` is `git fetch` plus a merge or a rebase. A rejected push means the server has commits you do not: fetch, reconcile, push.

<!-- /dojo-reveal -->

**Bonus:** force a merge commit even when a fast-forward is possible with `git merge --no-ff <branch>`.

**Next:** [lab7.md](lab7.md): tidy a branch with `git rebase -i` and push the rewrite safely with `--force-with-lease`. Or back to the [README](README.md) for the quick reference.
