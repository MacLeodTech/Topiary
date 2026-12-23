# Lab 7: Tidy Your History, Then Share It Safely

**Goal:** by the end of this lab you will be able to clean up a branch before review (squash, reword, drop and fix up commits), undo a rewrite that went wrong, and push rewritten history without overwriting a teammate's work.

**Skills you build:** `rebase -i` · `squash`, `fixup`, `reword`, `drop` · `--fixup` and `--autosquash` · undo a rewrite with `ORIG_HEAD` · `--force-with-lease` and why it beats `--force`

**Level:** L1 for the first interactive rebase, L2 for the fix-up and the undo (goals with hints), L2 for the safe push.

**Time:** about 25 minutes (an estimate until the class dry run).

> **Starting here?** This lab needs the sample repo cloned. Run `dojo prep 7` to set that up; it's safe to run even if you did the earlier labs. Work from your `sample-training-repo` clone. Everything you create here is local, except one throwaway branch in step 7 that you delete at the end. You never touch `main`.

> **Fast lane.** Already squash and force-push with confidence? Make a `tidy` branch with four messy commits, squash and drop with `git rebase -i`, make a `--fixup` commit and fold it in with `--autosquash`. When `dojo sensei check` shows *Spring Cleaning*, *Fixer Upper* and *On a Lease* as earned, jump to the [decide task](#decide-rewrite-or-leave-it).

> **Short on time?** Do steps 1 to 4 (squash, drop, reword) and steps 7 and 8 (push a rewrite safely). Leave the `--fixup` stage and the `ORIG_HEAD` undo for later.

---

## Warm-up

From Lab 6, no notes. Answers are below.

1. After `git rebase trunk`, do your commits keep their old hashes?
2. Which is safer for work other people already have: merge or rebase?
3. What does a rejected push with `(fetch first)` tell you?

<!-- dojo-reveal: Show the answers -->

1. No. Rebase makes **new copies** of your commits on a new base, so they get new hashes.
2. Merge. Rebase changes commits other people may already have built on.
3. The server has commits you do not. Fetch, reconcile (`pull --rebase` or merge), then push.

<!-- /dojo-reveal -->

---

## The idea: commits never change, you replace them

A commit's hash is made from its contents **and its parent**. So you can never edit a commit. Every "edit" is git writing a **new** commit, then moving the branch label to it. The old commits are still in the object database for a while; that is why a rewrite can be undone.

`git rebase -i` ("interactive") is the one tool for that. It lists the commits you are about to replay, **oldest first**, and lets you give each a verb:

| Verb | What it does to that commit |
|---|---|
| `pick` | Keep it as it is |
| `reword` | Keep the changes, change the message |
| `squash` | Fold it into the commit above it and combine the messages |
| `fixup` | Fold it into the commit above it and keep only the upper message |
| `drop` | Remove it |
| `edit` | Stop here so you can change the commit itself |

The rule from Lab 6 still holds: **rewrite your own, unpushed work.** Rewriting commits others already pulled makes their copies and yours disagree. The last part of the lab is about the one safe way to push a rewrite.

---

## In this lab

| Command | What it does |
|---|---|
| `git rebase -i <base>` | Replay the commits after `<base>`, letting you reorder, squash, reword or drop them |
| `git commit --fixup <commit>` | Make a commit labelled "fixup! ..." that is meant to be folded into `<commit>` later |
| `git rebase -i --autosquash <base>` | Pre-arrange the plan so each fixup sits under its target |
| `git reset --hard ORIG_HEAD` | Put the branch back where it was before the last rebase or merge |
| `git push --force-with-lease` | Overwrite the remote branch only if nobody has added to it since you last fetched |

---

## Stage: A messy branch

### 1. Make some mess

Four commits with the kind of messages that should not reach a reviewer.

```sh
git switch main
git switch -c tidy
echo "# Project notes" > tidy-notes.txt
git add tidy-notes.txt
git commit -m "Add notes file"
echo "Runs on port 8080" >> tidy-notes.txt
git commit -am "wip"
echo "print('here')" > debug.txt
git add debug.txt
git commit -m "debug print, remove me"
echo "Tests: run make test" >> tidy-notes.txt
git commit -am "Add testing notes"
git log --oneline main..tidy
```

`main..tidy` means "commits on `tidy` that `main` does not have". You should see four, newest first.

### 2. Pick an editor you can drive

`git rebase -i` opens a file in your editor. Choose one you know how to leave.

```sh
git config --global core.editor nano
```

In `nano`: type to edit, **Ctrl-O** then **Enter** to save, **Ctrl-X** to leave. (Prefer vim? Skip this step; `Esc`, then `:wq` saves and quits.)

---

## Stage: Squash and drop

### 3. Plan the rewrite

**Goal:** end with **two** commits on `tidy`: the notes file with `wip` folded into it, and the testing notes. The `debug print` commit must be gone. **Done when:** `git log --oneline main..tidy` shows two commits, and `git status` shows no rebase in progress.

**Predict first.** Run the command below, but before you change anything, read the list git shows you. Which commit is at the top, the newest or the oldest? Which verb would you put on each of the four lines?

```sh
git rebase -i main
```

<!-- dojo-reveal: What you should see -->

The **oldest** commit is at the **top** (the opposite of `git log`), because git replays them in that order. Each line starts with `pick`. Lines starting with `#` are help text and are ignored. You change the word at the start of a line, then save and close. If you delete a line, or save an empty file, the commit is dropped (an empty file cancels the whole rebase).

For this goal: `pick` the first line, `squash` (or `fixup`) the `wip` line, `drop` the `debug print` line, `pick` the last.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 1: a nudge -->

`squash` and `fixup` fold a commit into the one **above** it, so `wip` must be on a line below `Add notes file`. It already is.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the steps -->

Change line 2 from `pick` to `squash`, line 3 from `pick` to `drop`, leave lines 1 and 4 as `pick`. Save and close. If you chose `squash`, a second editor opens with both messages; keep one (or write a new one), save and close. `git rebase --abort` backs out at any point.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact commands -->

Skipping the editor, with `sed` editing the plan for you (`fixup` is used here because it needs no second editor):

```sh
GIT_SEQUENCE_EDITOR="sed -i -e '2s/^pick/fixup/' -e '3s/^pick/drop/'" git rebase -i main
git log --oneline main..tidy
```

<!-- /dojo-reveal -->

After it finishes, look at what you made:

```sh
git log --oneline main..tidy
cat tidy-notes.txt
```

**Check yourself:** `tidy-notes.txt` still contains the `wip` line ("Runs on port 8080"), but the history no longer shows a `wip` commit. Why is the line still there?

<!-- dojo-reveal: Compare your answer -->

Squash and fixup fold a commit's **changes** into the commit above; they do not discard them. Only `drop` throws a commit's changes away. History got shorter, the files did not change.

<!-- /dojo-reveal -->

### 4. Reword, and watch the hashes

Take a note of the two hashes in `git log --oneline main..tidy`. Now give the **first** commit a better message: it should read `Add project notes`. Use `git rebase -i main` and the `reword` verb. Before you run it, predict: will the hash of the **second** commit change too, even though you only touched the first message?

<!-- dojo-reveal: What you should see -->

Yes, **both** hashes change. A hash includes the parent's hash, so changing the first commit gives the second a new parent, which gives it a new hash. Rewriting one commit rewrites everything after it. That is also why rewriting something others have already pulled is a problem: every commit after the change is now a different commit to them.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint: the commands -->

```sh
GIT_SEQUENCE_EDITOR="sed -i '1s/^pick/reword/'" git rebase -i main
```

Your editor opens on the first commit's message. Replace it with `Add project notes`, save and close. (If you prefer to do it by hand, run `git rebase -i main`, change `pick` to `reword` on line 1, save, and edit the message when asked.)

<!-- /dojo-reveal -->

---

## Stage: Fix it up the quick way

### 5. A fix that belongs to an older commit

You have noticed that the heading in the first commit should be `# Project Notes` (capital N). You could squash by hand again, but git can do the arranging.

**Goal:** fold the heading fix into the **first** commit, without a new commit appearing in the final history. **Done when:** `git log --oneline main..tidy` still shows two commits, and the first line of `tidy-notes.txt` is `# Project Notes`.

Start by making the fix and staging it:

```sh
sed -i '1s/.*/# Project Notes/' tidy-notes.txt
git add tidy-notes.txt
```

<!-- dojo-reveal: Hint 1: a nudge -->

There is a flag on `git commit` that says "this commit is a fix for that earlier one". It needs the earlier commit's hash.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the steps -->

Get the hash of the first commit from `git log --oneline main..tidy` (the lower of the two). Commit with `git commit --fixup <hash>`. The new commit's message is `fixup! Add project notes`. Then run an interactive rebase on `main` with `--autosquash`, which moves the fixup under its target and labels it for you. Save the plan as it is.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact commands -->

```sh
git log --oneline main..tidy
git commit --fixup <hash-of-the-first-commit>
git log --oneline main..tidy
GIT_SEQUENCE_EDITOR=true git rebase -i --autosquash main
git log --oneline main..tidy
head -1 tidy-notes.txt
```

`GIT_SEQUENCE_EDITOR=true` means "accept the plan git wrote without opening an editor". Drop it to see the plan and change it yourself.

<!-- /dojo-reveal -->

**Check yourself:** why is `--fixup` often nicer than `squash` when you are in the middle of a review?

<!-- dojo-reveal: Compare your answer -->

You can commit the fix **now**, while the problem is fresh, without stopping to rebase. The commit says which older commit it belongs to, and one `--autosquash` rebase later (before you merge) folds them all in. Many teams run `git config --global rebase.autosquash true` so `rebase -i` does the arranging every time.

<!-- /dojo-reveal -->

---

## Stage: Undo a rewrite

### 6. The rewrite you did not want

A rebase moves the branch to new commits, but git remembers where it was. `ORIG_HEAD` is that bookmark.

**Predict:** if you run `git reset --hard ORIG_HEAD` right now, what will `git log --oneline main..tidy` show? Will the `fixup!` commit be back?

```sh
git reset --hard ORIG_HEAD
git log --oneline main..tidy
```

<!-- dojo-reveal: What you should see -->

Yes. You are back **before** the autosquash, with the two commits plus the `fixup!` commit on top (three in all). The old commits never went anywhere: the autosquash had only written new ones and moved the label. Run `git reflog -6` to see every place `HEAD` has been; any line in it is a hash you can go back to.

<!-- /dojo-reveal -->

Now put it right again (you have done this before):

```sh
GIT_SEQUENCE_EDITOR=true git rebase -i --autosquash main
git log --oneline main..tidy
```

> **Habit worth having.** Before a rewrite you are nervous about, `git branch tidy-backup` costs nothing. If it goes wrong, `git reset --hard tidy-backup`. Delete the branch when you are happy.

---

## Stage: Share it safely

### 7. Pushing a rewrite

The server is shared, so give your branch a name with your username on it, then push it. (Renaming keeps the local and remote names the same, which is what a plain `git push` expects.)

```sh
git branch -m tidy tidy-$(whoami)
git push -u origin HEAD
```

Now rewrite it again, the way you would after a reviewer's comment: change the last commit's message.

```sh
git commit --amend -m "Add testing notes (reviewed)"
git push
```

**Predict, then read the error.** Why is the push rejected, when nobody else has touched the branch?

<!-- dojo-reveal: What you should see -->

`! [rejected] ... (non-fast-forward)`. The server's branch ends at the **old** commit. Your branch now ends at a **new copy** of it, which does not have the old one as an ancestor. To git the two have diverged, even though you are the only person involved.

To replace the old with the new you must force the push. There are two ways, and one is a good deal safer:

- `git push --force` overwrites the remote branch **no matter what is on it**.
- `git push --force-with-lease` overwrites it **only if it still points where you last saw it**. If somebody pushed in between, it refuses.

<!-- /dojo-reveal -->

Use the safe one:

```sh
git push --force-with-lease
```

### 8. When the lease saves you

Pretend to be a teammate. They clone the branch, add a commit and push it, while you carry on unaware.

```sh
rm -rf ~/lab/teammate
git clone "$(git remote get-url origin)" ~/lab/teammate
git -C ~/lab/teammate switch tidy-$(whoami)
git -C ~/lab/teammate config user.name "Teammate"
git -C ~/lab/teammate config user.email "teammate@example.com"
echo "Teammate was here" > ~/lab/teammate/teammate.txt
git -C ~/lab/teammate add teammate.txt
git -C ~/lab/teammate commit -m "Teammate's commit"
git -C ~/lab/teammate push
```

Back in your own clone, you have not fetched, so you do not know about that commit. Rewrite again (amend a new file into your last commit) and try the safe force.

```sh
echo "Reviewed by the team" > review.txt
git add review.txt
git commit --amend --no-edit
git push --force-with-lease
```

**Predict first:** will it go through? What would plain `--force` have done?

<!-- dojo-reveal: What you should see -->

`! [rejected] ... (stale info)`. The lease says "you think the branch is at X, but it is at Y now", so it refuses. Plain `--force` would have succeeded, and **deleted your teammate's commit from the server** without a word.

<!-- /dojo-reveal -->

**Goal:** get your rewrite onto the server **and** keep the teammate's commit. **Done when:** `git log --oneline origin/tidy-$(whoami)` after your push shows `Teammate's commit` and your commits.

<!-- dojo-reveal: Hint 1: a nudge -->

You need to see what the server has before you decide. That is `fetch`, which changes nothing in your files.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the steps -->

`git fetch`, then replay your commits on top of the server's branch with `git rebase origin/tidy-$(whoami)`. Your amended commit is a new copy of one the server already has (and your teammate built on). The changes the copies share apply cleanly, so git keeps only what is new (`review.txt`). Now your lease matches what the server has, and the push goes through.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact commands -->

```sh
git fetch
git rebase origin/tidy-$(whoami)
git log --oneline -5
git push --force-with-lease
git log --oneline origin/tidy-$(whoami) -5
```

If the rebase reports a conflict, resolve it like Lab 6 (`git add`, `git rebase --continue`). If you would rather start over, `git rebase --abort`.

<!-- /dojo-reveal -->

### 9. Clean up

```sh
git switch main
git push origin --delete tidy-$(whoami)
git branch -D tidy-$(whoami)
rm -rf ~/lab/teammate
git status
```

---

## Decide: rewrite or leave it

No running for this one. For each situation, say whether you would **rewrite** (rebase -i / amend / force-with-lease) or **leave** the history alone, and why.

1. A feature branch only you use. You pushed it yesterday and have not opened a PR yet. It has 9 commits, six of them named `wip`.
2. A bug fix that was merged into `main` this morning contains a typo in a commit message.
3. A branch you and two teammates are all pushing to. You want to squash it before merging.
4. Your PR was approved, but it has a `fixup!` commit in it.

**Pair up.** Before you open the answers, spend a minute comparing yours with a neighbour (or say them aloud in the chat). Where did you differ? Defend your pick in one sentence.

<!-- dojo-reveal: Compare your answers -->

1. **Rewrite.** Nobody else has it, so tidy it before the PR. Use `--force-with-lease` to push.
2. **Leave.** It is on `main`, and everybody has it. A typo in a message is not worth rewriting shared history. Use `git revert` if the change itself is wrong.
3. **Leave, or agree first.** Rewriting a shared branch breaks everyone else's copy. Tell the others, have everyone push first, then let one person do it; or squash at merge time instead (the PR "squash" option).
4. **Rewrite.** Autosquash it into its target, then push with the lease. Many teams block merging while a `fixup!` commit is present.

<!-- /dojo-reveal -->

---

## Troubleshooting

| You see | Cause / fix |
|---|---|
| `error: cannot rebase: You have unstaged changes.` | `rebase` wants a clean tree. Commit, or `git stash` (Lab 3), then rebase. |
| The editor opens and you cannot leave it | In `nano`: Ctrl-X. In `vim`: `Esc`, then `:wq`. To cancel the rebase entirely, save an empty plan or run `git rebase --abort`. |
| `Successfully rebased and updated refs/heads/tidy.` but nothing changed | You left every line as `pick`. A rebase with nothing to change just replays the commits. |
| `error: could not apply <hash>... <message>` | A reordered or dropped commit conflicted with a later one. Fix the file, `git add`, `git rebase --continue` (`--abort` to back out). |
| `Nothing to squash` / the first line of the plan is `squash` | `squash` and `fixup` fold into the commit **above** them, so the first line must be `pick` (or `reword`). |
| `! [rejected] ... (non-fast-forward)` after an amend or rebase | You rewrote a commit that was already pushed. If nobody else uses the branch, `git push --force-with-lease`. |
| `! [rejected] ... (stale info)` with `--force-with-lease` | Somebody pushed since your last fetch. `git fetch`, look at what they added, rebase onto it, then push again. |
| `fatal: invalid upstream` | The base you gave `rebase -i` is not a branch or commit that exists (a typo, or the remote branch is not fetched). |

---

## Exit

Write three lines, in the chat or on paper:

1. Something I predicted wrongly today was…
2. The next time I open a pull request, I will first…
3. Before I force-push I will check…

<!-- dojo-reveal: Say it in your own words (check yourself) -->

- A commit cannot change. "Editing" one writes a new commit and moves the label; the hashes of everything after it change too.
- `git rebase -i <base>` lists the commits **oldest first**; change the verb: `reword`, `squash`, `fixup`, `drop`, `edit`. `squash` and `fixup` fold into the commit above.
- `git commit --fixup <hash>` followed by `git rebase -i --autosquash <base>` is the quick way to fix an older commit.
- `git reset --hard ORIG_HEAD` (or `git reflog`) undoes a rewrite, because the old commits are still there for a while.
- A rewritten, already-pushed branch needs a force. Use `--force-with-lease`: it refuses when someone else has pushed. Never rewrite `main` or a branch other people build on.

<!-- /dojo-reveal -->

**Bonus:** try `git rebase --onto main <old-base> <branch>` to move a branch that started from the wrong place, or `git config --global rebase.autosquash true` so autosquash is always on. For a team rule: ask whether your host can protect `main` against force-pushes (Forgejo can).

**Next:** [lab8.md](lab8.md): the team toolkit (aliases, worktrees, submodules, hooks and big repos). Or the [cheat sheet](cheat-sheet.md).
