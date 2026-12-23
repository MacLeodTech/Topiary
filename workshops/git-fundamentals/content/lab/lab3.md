# Lab 3: Stashing

**Goal:** by the end of this lab you will be able to park unfinished work, switch branches, and bring the work back, and you will know when a stash is the wrong tool.

**Skills you build:** set work aside · switch with a clean tree · bring work back (`pop` or `apply`) · choose stash, WIP commit or branch · pick one entry from several

**Level:** L2 for the setup (a goal with hints), L1 for `stash`, then L2 for choosing between tools.

**Time:** about 12 minutes (an estimate until the class dry run).

> **Starting here?** This lab needs the sample repo cloned. Run `dojo prep 3` to set that up; it's safe to run even if you did the earlier labs. Work from your `sample-training-repo` clone, on `main`. Everything you create here is local and you delete it at the end.

> **Fast lane.** Know `git stash`? Make an edit, stash it, switch to `main` and back, then pop it. When `dojo sensei check` shows *Hide the Evidence* and *Back From the Dead* as earned, jump to the [decide task](#decide-stash-wip-commit-or-branch).

> **Short on time?** Do steps 1 to 6 and the *Decide* task. Leave *Modify: two stashes* and the break-fix for later.

---

## Warm-up

From Lab 2, no notes. Answers are below.

1. Which command removes an edit that was never staged?
2. What does `git restore --staged <file>` leave untouched?
3. Which of the three places (working tree, index, HEAD) holds an edit you have made but not staged?

<!-- dojo-reveal: Show the answers -->

1. `git restore <file>`. It copies from the index, so the edit is gone for good.
2. The file on disk. It only copies HEAD into the index.
3. Only the working tree.

<!-- /dojo-reveal -->

---

## The idea: a shelf beside your branches

Your unfinished edit lives only in the working tree, which is the one place git does not protect. When you need to leave it for a while, you have a few options, and you will compare them later. The built-in "set this aside" is **`git stash`**.

```mermaid
flowchart LR
  WT["Working tree<br/>and index"]
  BR["Your branches<br/>main, stash-demo, ..."]
  ST["Stash<br/>a shelf of saved edits<br/>newest is stash@{0}"]
  WT -->|"git stash"| ST
  ST -->|"git stash pop / apply"| WT
  WT -->|"git commit"| BR
```

A stash is saved inside your repo but **outside every branch**. Three things to remember:

- It is **local**: a stash is never pushed, and nobody else can see it.
- It belongs to the **repo, not to a branch**: you can stash on one branch and apply on another.
- By default it saves **tracked files only**. A brand-new, untracked file stays where it is (`git stash -u` includes those).

---

## In this lab

| Command | What it does |
|---|---|
| `git stash` | Save your uncommitted changes on a stack and reset the working tree to HEAD |
| `git stash list` | Show everything on the stack, newest first |
| `git switch <branch>` | Switch to an existing branch (`git switch -` goes back to the previous one) |
| `git stash pop` | Re-apply the newest stash **and** remove it from the stack |
| `git stash apply` | Re-apply the newest stash but **keep** it on the stack |
| `git stash drop` | Remove a stash entry without applying it |

---

## Stage: Get up to date

### 1. Get on a branch with a commit of its own

To see a stash do something useful, you need two branches that differ.

**Goal:** be on a branch called `stash-demo` that has one commit `main` doesn't have (an added line in `roster/team.yaml` is fine). **Done when:** `git branch --show-current` prints `stash-demo` and `git log --oneline main..HEAD` shows one commit.

<!-- dojo-reveal: Hint 1: a nudge -->

A new branch starts from where you are. Where should you be when you create it?

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the commands to use -->

`git switch main`, then one command that creates a branch and switches to it. Then edit, `git add`, `git commit`.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact commands -->

```sh
git switch main
git switch -c stash-demo
echo "- name: Your Name" >> roster/team.yaml
git add roster/team.yaml
git commit -m "Add my entry"
git log --oneline main..HEAD
```


<!-- /dojo-reveal -->

---

## Stage: Make the change

### 2. Make an uncommitted edit

`roster/team.yaml` is a tracked file, so any edit to it is exactly what a stash would save. Open it in your editor, add a line such as `- name: Work In Progress` at the bottom, and save. Don't stage or commit it: this is deliberately unfinished work.

**Prefer the terminal?**

```sh
echo "- name: Work In Progress" >> roster/team.yaml
```

**Your turn:** before you run it, predict what `git status` will say about the file.

```sh
git status
```

<!-- dojo-reveal: What you should see -->

`roster/team.yaml` shows as modified, not staged. Your edit exists in the working tree only.

<!-- /dojo-reveal -->

---

## Stage: Record it, or set it aside

### 3. Try to switch with unfinished work

The interruption: you need to look at something on `main`.

**Your turn:** predict: will git let you switch with this edit in place? Then try.

```sh
git switch main
git branch --show-current
```

<!-- dojo-reveal: What you should see -->

Git refuses with `error: Your local changes to the following files would be overwritten by checkout: roster/team.yaml`, and you are still on `stash-demo`. `main` and your branch hold different versions of `team.yaml`, so switching would overwrite your unsaved edit.

<!-- /dojo-reveal -->

**Investigate:** git did not refuse *every* switch. Edit `README.md` instead (undo the `team.yaml` edit first with `git restore`, or stash it), then try `git switch main` again. Why does this one work, and what comes with you?

<!-- dojo-reveal: Answer -->

`main` and `stash-demo` have the same `README.md`, so there is nothing to overwrite. Git carries your edit across, and you will see it on `main`. Git only refuses when the two branches differ in a file you have changed. That makes "can I switch?" depend on the branches, which is why a stash is the safe habit. Come back with `git switch -`, then `git restore README.md`.

<!-- /dojo-reveal -->

Make sure the `team.yaml` edit from step 2 is in place and `README.md` is clean before you continue.

### 4. Stash it

`git stash` saves the edit and resets the tree to HEAD. `git stash list` shows the stack.

**Your turn:** before you run it, predict what `git status` will say, and what `git stash list` will show.

```sh
git stash
git status
git stash list
```

<!-- dojo-reveal: What you should see -->

`git status` is clean, as if you'd never touched the file. Your committed entry is still there; only the unfinished edit was set aside. `git stash list` shows one entry, such as `stash@{0}: WIP on stash-demo: ...`. The `{0}` is its place on the stack; the newest is always `0`.

<!-- /dojo-reveal -->

**Check yourself:** you run `git stash` while on `feature-x`, switch to `main`, then run `git stash pop`. What happens?

- A. Git refuses: the stash belongs to `feature-x`.
- B. The edit is applied to `main`'s working tree.
- C. The edit is applied to `feature-x` anyway.
- D. The stash is deleted without applying.

<!-- dojo-reveal: Answer -->

**B.** A stash is not attached to a branch, so it applies to whatever you have checked out (as long as it doesn't conflict). The "WIP on feature-x" label is only a note. A thinks a stash belongs to a branch. C thinks it remembers where it came from. D confuses `pop` with `drop`. Run `git branch --show-current` before you pop.

<!-- /dojo-reveal -->

### 5. Switch and come back

With a clean tree you can move freely.

**Your turn:** predict: will the switch work this time, and will your "Add my entry" commit be visible on `main`?

```sh
git switch main
git status
git log --oneline -3
git switch stash-demo
```

<!-- dojo-reveal: What you should see -->

The switch works and `main` is clean. `main`'s log does not include your commit: it lives only on `stash-demo`.

<!-- /dojo-reveal -->

---

## Decide: stash, WIP commit or branch

Your manager asks you to look at something on `main` for ten minutes, and you are mid-edit. Stash is one answer. Compare it with the other two by **trying at least two** on your `team.yaml` edit:

| Option | Try it | What to notice |
|---|---|---|
| Stash | `git stash`, `git switch main`, look, `git switch -`, `git stash pop` | Clean and reversible. Nothing in history. |
| WIP commit | `git commit -am "WIP"`, `git switch main`, look, `git switch -` | Works, but a half-finished commit is now in your history, and could be pushed. |
| New branch | `git switch -c wip`, `git commit -am "WIP"`, `git switch main` | Safest for work you want to keep, with more to clean up. |

Pop or reset between tries so you start from the same edit. Then write one line: "I'd use ___ when ___."

**Pair up.** Before you open the answers, spend a minute comparing yours with a neighbour (or say them aloud in the chat). Where did you differ? Defend your pick in one sentence.

<!-- dojo-reveal: Compare your line -->

- **Stash** for short, throwaway interruptions you will finish today.
- **WIP commit or branch** when the work should survive a lost terminal, be shared, or sit for more than a day. A stash is local and easy to forget.
- Never leave a stash for a week. Nobody sees it and nothing reminds you.

<!-- /dojo-reveal -->

**Clean up if you tried the other two** (do this before step 6): `git switch stash-demo`, then `git reset HEAD~1` to undo a WIP commit, and `git branch -D wip` to drop the branch.

---

## Stage: Undo safely

### 6. Bring your edit back

A stash has two jobs when it comes back: **re-apply** the saved changes, and then either **keep** or **remove** the entry. The commands differ only in that second part.

| Command | Re-applies the changes | The stash entry | Use it when |
|---|---|---|---|
| `git stash pop` | yes | **removed** | you're done with the stash: the normal "back to work" |
| `git stash apply` | yes | **kept** | you might need the same changes again |
| `git stash drop` | no | removed | you applied it earlier and the entry is clutter |

**Your turn:** make sure you are on `stash-demo` with your edit stashed (`git stash list` has one entry; if you popped it while trying the Decide options, run `git stash` again). First use the **keeping** form. Predict: will your edit come back, and will the entry still be listed?

```sh
git stash apply
git status
git stash list
```

<!-- dojo-reveal: What you should see -->

Your edit is back in `roster/team.yaml`, and `git stash list` still shows `stash@{0}`. `apply` doesn't remove the entry.

<!-- /dojo-reveal -->

**Your turn:** now the removing form. Throw the edit away again, then bring it back with `pop`. Predict what `git stash list` shows this time.

```sh
git restore roster/team.yaml
git stash pop
git diff
git stash list
```

<!-- dojo-reveal: What you should see -->

The edit is back again, and `git stash list` is empty: `pop` re-applied the changes **and** removed the entry.

<!-- /dojo-reveal -->

**Check yourself:** you run `git stash pop` on a branch where the same line of `team.yaml` was changed, and git reports a conflict. Is your stash still on the stack? What do you do next?

<!-- dojo-reveal: Answer -->

Yes, it is still there. When `pop` hits a conflict, git applies what it can, marks the conflict in the file, and **leaves the entry on the stack** so nothing is lost. Resolve the markers (Lab 5 covers this), then run `git stash drop` yourself.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Where apply earns its keep -->

- **The same change on two branches.** Stash it, `git switch` to the first branch and `git stash apply`, then switch to the second and `git stash pop`. Popping on the first would have used the entry up.
- **A safety net.** You are about to try something risky. `apply` puts the changes back but keeps the stash, so if it goes wrong you can `git restore .` and apply again.

<!-- /dojo-reveal -->

Clean up the edit before you carry on: `git restore roster/team.yaml`.

---

## Modify: two stashes, take the older one

**Your turn:** make two separate edits and stash each one in turn, so the stack holds two entries.

```sh
echo "first edit" >> README.md
git stash
echo "- name: Second Edit" >> roster/team.yaml
git stash
git stash list
```

**Predict:** you want the **first** edit back. Which entry is it, and what do you type? Then look inside before you pop with `git stash show -p stash@{1}`.

<!-- dojo-reveal: Hint 1: a nudge -->

`git stash list` numbers entries newest first. Which one did you make first?

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the form -->

Name an entry with `stash@{n}`: `git stash pop stash@{n}`.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact commands -->

```sh
git stash show -p stash@{1}
git stash pop stash@{1}
git status
git stash pop
git status
```

<!-- /dojo-reveal -->

The newest stash is always `stash@{0}`. Pop the other one too, then `git restore README.md roster/team.yaml` to clear both edits.

---

## Break-fix: the edit on the wrong branch

You started editing on `main` without noticing. Make the situation yourself:

```sh
git switch main
echo "wrong place" >> README.md
git status
git branch --show-current
```

**Goal:** move that edit onto a new branch called `stash-fix`, committed there, with `main` clean. **Done when:** `git log --oneline main..stash-fix` shows one commit, and `git status` on `main` is clean.

Debug it like a problem: **reproduce**, **read** the state, **guess**, **try**, **verify** against the "done when".

<!-- dojo-reveal: Hint 1: a nudge -->

The edit is uncommitted, so it isn't tied to `main`. What lets you carry an uncommitted edit to another branch safely?

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the order -->

Stash it, create the new branch, then bring it back there.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact commands -->

```sh
git stash
git switch -c stash-fix
git stash pop
git add README.md
git commit -m "Move edit off main"
git switch main
git status
```

<!-- /dojo-reveal -->

<!-- dojo-reveal: Why it works -->

A stash isn't tied to a branch, so you can create it on `main` and pop it on the branch you actually wanted. (`git switch -c stash-fix` alone would also have carried the edit across, since a new branch starts from here. Stash is the safe habit when you aren't sure.)

<!-- /dojo-reveal -->

Clean up (`-D` because the branches were never merged):

```sh
git switch main
git branch -D stash-fix stash-demo
git stash list
git status
```

---

## Troubleshooting

| You see | Cause / fix |
|---|---|
| `error: Your local changes to the following files would be overwritten by checkout` | The other branch has a different version of that file. `git stash` first, then switch. |
| `No local changes to save` | Nothing tracked was modified. A new untracked file needs `git stash -u`. |
| `CONFLICT (content): Merge conflict in roster/team.yaml` after `pop` | The entry is **kept**. Resolve the markers, then `git stash drop`. |
| `error: could not restore untracked files from stash` | A file with that name already exists. Move it away, then pop again. |
| `git stash list` is empty and your edit is gone | You ran `pop` or `drop` already, and it is gone from the list. Check `git stash list` before you pop. A dropped stash can sometimes be recovered with `git fsck --unreachable`, which is a job for the facilitator. |

---

## Exit

Write three lines, in the chat or on paper:

1. Something I predicted wrongly today was…
2. Before I run `git stash pop`, I will check…
3. At work I'd park unfinished work with… because…

<!-- dojo-reveal: Say it in your own words (check yourself) -->

- `git stash` sets aside uncommitted changes to tracked files and restores a clean tree. It is local, and belongs to the repo rather than a branch.
- `git stash list` shows the stack, newest first. `stash@{n}` names an entry.
- `pop` re-applies and removes the entry. `apply` re-applies and keeps it. A conflicted `pop` keeps its entry, so you `drop` it yourself.
- Git refuses to switch only when the branches differ in a file you changed. Stashing makes the switch safe either way.
- For anything longer than a quick interruption, commit it on a branch instead.

<!-- /dojo-reveal -->

**Bonus:** make a new untracked file, run `git stash`, and see it stay behind. Then try `git stash -u` and `git stash show -p`.

**Next:** [lab4.md](lab4.md): investigating history with `log`, `blame` and `show`.
