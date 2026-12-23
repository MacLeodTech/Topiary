# Lab 2: Reviewing and Undoing Before You Commit

**Goal:** by the end of this lab you will catch a mistake before it becomes history: discard an edit, unstage a file, keep local-only files out of git, and pick the right undo for a given situation.

**Skills you build:** read the three places · discard an edit · unstage a file · stage part of a file · fix the last commit · ignore a file · choose the right undo

**Level:** L1 for discarding and unstaging, L2 for `.gitignore` (a goal with hints).

**Time:** about 16 minutes (an estimate until the class dry run).

> **Starting here?** This lab needs the sample repo cloned. Run `dojo prep 2` to set that up; it's safe to run even if you did Lab 1. Work from your `sample-training-repo` clone, on `main`. Nothing here is pushed, and you undo every edit before the end.

> **Fast lane.** Know `git restore`? Skip the steps: make an edit and discard it, stage another edit and unstage it, and add a `.gitignore` that hides `*.log`. When `dojo sensei check` shows *The Undo Button*, *Never Mind* and *Ignorance Is Bliss* as earned, jump to the [decide task](#decide-which-undo).

> **Short on time?** Do steps 1 to 3 and the *Decide: which undo?* task. Leave *Shape the commit* (`add -p` and `--amend`) and the break-fix for later; the milestones they earn are bonuses.

---

## Warm-up

From Lab 1, no notes. Answers are below.

1. Put these in order: `git commit`, `git add`, edit the file, `git push`.
2. After `git commit` but before `git push`, who else can see your commit?
3. What did `git diff` show you before you committed?

<!-- dojo-reveal: Show the answers -->

1. Edit the file, `git add`, `git commit`, `git push`.
2. Nobody. A commit is local until you push.
3. The lines you changed: the working tree compared with what you had staged.

<!-- /dojo-reveal -->

---

## The idea: three places your work can live

Every "undo" in git is really "copy this file from one place to another", so first know the places. These are the first three boxes of Lab 1's picture:

```mermaid
flowchart LR
  WT["<b>Working tree</b><br/>the files you actually edit"]
  IX["<b>Index (staging area)</b><br/>what the next commit will contain"]
  HD["<b>HEAD</b><br/>what the branch already contains"]
  WT -->|"git add"| IX
  IX -->|"git commit"| HD
  HD -.->|"git restore --staged"| IX
  IX -.->|"git restore"| WT
```

Solid arrows move work forward. Dotted arrows are the two ways of stepping back, which is what this lab is about. The **index** is another name for the staging area.

**Before you run any undo in this lab, name the source and the destination.** "Copy from ___ into ___."

---

## In this lab

| Command | What it does |
|---|---|
| `git diff` | Show unstaged changes: working tree compared with the index |
| `git restore <file>` | Discard uncommitted edits: copy index to working tree |
| `git diff --staged` | Show staged changes: index compared with HEAD |
| `git add -p <file>` | Stage a file one chunk (hunk) at a time |
| `git commit --amend` | Replace your last commit with a corrected one (before you push) |
| `git restore --staged <file>` | Unstage a file but keep the edit: copy HEAD to index |
| `.gitignore` | A file of patterns that tells git to ignore untracked files |
| `git check-ignore -v <file>` | Show which rule is ignoring a file |

---

## Stage: Make the change, then regret it

### 1. Discard an edit

When you edit a file, the change lands in one place only: the **working tree**. The index and HEAD still hold the version you last committed. To get the file back exactly as it was, use **`git restore`**, which copies a file from one place into another and overwrites what was there. With no options it copies **from the index into the working tree**.

```text
git restore <file>
```

**This is destructive.** An edit that was only ever in the working tree was never staged or committed, so there is nothing to recover it from.

Open `roster/team.yaml` in your editor and add a line you'd regret at the bottom, such as `- name: Test Entry`. Save, but don't stage or commit it.

**Your turn:** predict what `git status` and `git diff` say, and which of the three places holds your edit. Then run both.

```sh
git status
git diff
```

<!-- dojo-reveal: What you should see -->

`git status` lists `roster/team.yaml` as modified, and `git diff` shows the `Test Entry` line as added. The index and HEAD are identical, so the edit exists in **one place only**: the working tree.

<!-- /dojo-reveal -->

**Your turn:** discard it. Before you run it, predict: which of the three places gets overwritten, and what happens to your `Test Entry` line?

```sh
git restore roster/team.yaml
git status
batcat roster/team.yaml
```

<!-- dojo-reveal: What you should see -->

The working tree is overwritten, from the index. The `Test Entry` line is gone and `git status` is clean.

<!-- /dojo-reveal -->

**Investigate:** you can't get that line back. Why is `git restore` a different kind of undo from `git commit -m "oops"`?

<!-- dojo-reveal: Answer -->

Nothing ever recorded the edit. A commit would have kept a copy you could return to; `restore` overwrites the only copy there was. That is why this lab keeps asking you to name what will be overwritten first.

<!-- /dojo-reveal -->

---

## Stage: See what changed, then undo

### 2. Stage something, then change your mind

`git add` copies a file from the working tree into the index. After that the edit lives in **two places**, and the two diffs split the work between them:

- `git diff` compares the working tree to the index. Once you stage a change, the two match and it shows **nothing**.
- `git diff --staged` compares the index to HEAD, so it shows the change.

To take a file out of the next commit but keep your edit, add a flag that changes `restore`'s destination:

```text
git restore --staged <file>
```

`--staged` writes into the **index** instead of the working tree, copying from **HEAD**. It never touches the file on disk.

| Command | Copies from | Copies to | Your edit |
|---|---|---|---|
| `git restore <file>` | index | working tree | **lost** |
| `git restore --staged <file>` | HEAD | index | kept |

Add another throwaway line to `roster/team.yaml` (such as `- name: Another Test`), save, and stage it:

```sh
git add roster/team.yaml
```

**Your turn:** predict which of `git diff` and `git diff --staged` shows your line, and which is empty. Then check.

```sh
git status
git diff
git diff --staged
```

<!-- dojo-reveal: What you should see -->

`git status` shows the file under "Changes to be committed". `git diff` is empty and `git diff --staged` shows the change.

<!-- /dojo-reveal -->

**Your turn:** unstage it. Predict: what will `git diff` and `git diff --staged` show afterwards, and is the line still in the file?

```sh
git restore --staged roster/team.yaml
git status
git diff
git diff --staged
```

<!-- dojo-reveal: What you should see -->

`git status` lists the file as "not staged for commit" again. `git diff` shows the `Another Test` line (your edit is still in the working tree), and `git diff --staged` is empty: the index matches HEAD again.

<!-- /dojo-reveal -->

Clean up before moving on:

```sh
git restore roster/team.yaml
```

### Check question

You stage an edit with `git add`, then edit the same file again. What does `git restore <file>` throw away?

- A. Both edits
- B. Only the second edit
- C. Only the first edit
- D. Nothing, because the file is staged

<!-- dojo-reveal: Answer -->

**B.** `restore` copies from the index, and the index holds the first edit, so only the second is lost. `git status` lists the file twice, once staged and once not. A thinks `restore` resets to HEAD (that needs both flags and is a different job). C thinks it removes the oldest change. D thinks staged means protected.

<!-- /dojo-reveal -->

### Decide: which undo?

No commands for this one: for each situation, pick **discard** (`git restore`), **unstage** (`git restore --staged`) or **keep**, and say why in a sentence.

1. You edited `team.yaml` to experiment and it didn't work.
2. You edited two files and want only one of them in the next commit.
3. You staged a file, then realised it's half-written but you'll finish it tomorrow.
4. You edited a generated file by mistake, and the build recreates it anyway.

**Pair up.** Before you open the answers, spend a minute comparing yours with a neighbour (or say them aloud in the chat). Where did you differ? Defend your pick in one sentence.

<!-- dojo-reveal: Compare your picks -->

1. **Discard.** The edit has no value, so overwriting it is the point.
2. **Unstage** the other file. Its edit stays on disk, and just stays out of this commit.
3. **Unstage.** Keeping the edit matters, and it only has to leave the next commit.
4. **Discard** is safe, because nothing of value is overwritten.

The question under all of these is the same: **do I still want this edit?** If yes, never discard it.

<!-- /dojo-reveal -->

Now do situation 2 for real. Edit **both** `roster/team.yaml` and `README.md` (any small change), stage both, then unstage only `README.md`.

```sh
git status
```

It should show `team.yaml` staged and `README.md` not staged. Clean up with `git restore --staged roster/team.yaml` and then `git restore roster/team.yaml README.md`.

---

## Stage: Shape the commit

### Commit only part of a change

Staging works on **lines**, not just files. When one file holds two unrelated edits, `git add -p` ("patch") offers each chunk, called a *hunk*, and asks whether to stage it. That is how you keep one commit to one idea.

Work on a throwaway branch, so `main` stays clean, and make two separate edits to `README.md`: one at the top, one at the end.

```sh
git switch -c amend-demo
sed -i '1s/$/ (draft)/' README.md
echo "Questions: ask in chat." >> README.md
git diff
```

**Predict:** how many hunks will `git add -p README.md` offer? If you answer `y` to the first and `n` to the second, what will `git diff --staged` show, and what will `git diff` show?

```sh
git add -p README.md
```

Press `y` to stage a hunk, `n` to skip it, `?` for help. Then check:

```sh
git diff --staged
git diff
```

<!-- dojo-reveal: What you should see -->

Two hunks, because the edits are far apart. `git diff --staged` shows only the title change; `git diff` shows only the "Questions" line. `git status` lists `README.md` twice: the file is half staged. A commit now would hold just the title change, and the other edit would wait for the next one.

<!-- /dojo-reveal -->

Commit the staged half, with a deliberately weak message:

```sh
git commit -m "readme"
```

### Fix the last commit

You just wrote `readme` as a message, and you still have the second edit unstaged. Instead of a second commit, fold both into one good commit.

**Goal:** one commit on `amend-demo`, with the message `Mark the README as a draft`, containing **both** edits. **Done when:** `git log --oneline main..HEAD` shows exactly one commit with that message, and `git status` is clean.

<!-- dojo-reveal: Hint 1: a nudge -->

You do not want a second commit. Which command re-does the last one? You will need to stage the leftover edit first.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the command -->

`git add` the file, then `git commit --amend` with a new message (`-m`).

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact commands -->

```sh
git add README.md
git commit --amend -m "Mark the README as a draft"
git log --oneline main..HEAD
git status
```

<!-- /dojo-reveal -->

**Predict:** will the amended commit have the same hash as the one it replaced? Compare `git log --oneline -1` before and after.

<!-- dojo-reveal: What you should see -->

A **new hash**. A commit's hash includes its message, content and parent (Lab 1, "Inside a commit"), so changing any of them makes a different commit. `--amend` does not edit the old commit; it makes a new one and moves the branch to it. That is harmless before you push. After you push, others have the old hash, so amending is rewriting shared history: use `revert` (Lab 5) instead.

<!-- /dojo-reveal -->

`git commit --amend --no-edit` keeps the message and only adds what is staged, which is the fix for "I forgot a file". Clean up:

```sh
git switch main
git branch -D amend-demo
git status
```

---

## Stage: Keep local-only files out of git

Not every file that shows up in `git status` should be committed: build output, editor settings, local secrets. `.gitignore` is how you tell git to leave them alone. It is a plain text file, usually at the top of the repo, with one pattern per line, and git treats any **untracked** file that matches as if it didn't exist:

```text
# a comment goes on its own line
*.log
build/
.env
!keep.log
```

`*.log` matches any file ending in `.log`, `build/` matches a whole directory, `.env` matches one file, and a leading `!` makes an exception to an earlier rule. The `.gitignore` file is committed like any other, so the whole team shares the rules. (For personal rules, `.git/info/exclude` works the same way and is never committed.)

Create a file that shouldn't be committed:

```sh
touch scratch.log
git status
```

`scratch.log` shows up as untracked.

### 3. Hide it

**Goal:** make git stop listing `scratch.log`, so that everyone who clones gets the same rule. **Done when:** `git status` no longer lists `scratch.log`, and `git check-ignore -v scratch.log` names the rule that hides it.

<!-- dojo-reveal: Hint 1: a nudge -->

Git reads a file in the repo root for patterns to leave alone. What would you put in it so that *every* `.log` file is covered, not just this one?

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the file and the pattern -->

The file is called `.gitignore`, one pattern per line. `*` is a wildcard.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact steps -->

Create `.gitignore` in the repo root with the line `*.log`, from the terminal:

```sh
echo "*.log" >> .gitignore
git status
git check-ignore -v scratch.log
```

<!-- /dojo-reveal -->

<!-- dojo-reveal: What you should see -->

`scratch.log` has disappeared from the untracked list, and `.gitignore` itself now appears as a new untracked file. That's correct: the rule is a file in the repo, and you'd commit it so that everyone who clones gets the same rule. `git check-ignore -v` prints the file and line of the rule that matched.

<!-- /dojo-reveal -->

**Modify:** change the rule you just wrote. Make it ignore every `.log` file **except** `keep.log`. Predict first: if you `touch keep.log`, will git list it? Check with `git status`, then ask `git check-ignore -v keep.log` why.

<!-- dojo-reveal: Answer -->

Add `!keep.log` on a line **after** `*.log`. Later rules win, so the exception has to come last. `keep.log` is listed as untracked, while `scratch.log` stays hidden. (`check-ignore -v keep.log` shows the `!` rule that let it through.)

<!-- /dojo-reveal -->

Clean up. This was an exercise, not something to commit:

```sh
rm -f scratch.log keep.log .gitignore
git status
```

---

## Break-fix: the secret that wouldn't ignore

A teammate says: "I added `config.env` to `.gitignore`, but git still shows my edits to it." Make the situation yourself, on a throwaway branch so `main` stays clean:

```sh
git switch -c ignore-demo
echo "API_KEY=not-a-real-key" > config.env
git add config.env
git commit -m "Add config"
echo "config.env" >> .gitignore
echo "API_KEY=changed" > config.env
git status
```

**Goal:** make git stop tracking `config.env` **without deleting the file**. **Done when:** `git ls-files config.env` prints nothing, and `config.env` is still on disk.

Debug it like a problem: **reproduce** (it's in `.gitignore`, yet it's listed), **read** what `git status` says, **guess** a cause, **try** a fix, **verify** against the "done when".

<!-- dojo-reveal: Hint 1: a nudge -->

Does `.gitignore` apply to files git is *already tracking*?

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the command to use -->

`git rm` has a flag that removes a file from the index only, leaving it on disk.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact commands -->

```sh
git rm --cached config.env
git commit -m "Stop tracking config.env"
git status
git ls-files config.env
ls config.env
```

<!-- /dojo-reveal -->

<!-- dojo-reveal: Why it happened, and what is still wrong -->

`.gitignore` only affects **untracked** files. Once a file is committed, git tracks it and keeps reporting changes whatever the ignore rules say.

That still doesn't protect the secret. It remains in the earlier commit, which anyone who cloned the repo already has. If a secret was ever committed, treat it as exposed and **rotate it**. Adding it to `.gitignore` afterwards is not a fix. You'll hunt for exactly this in [Lab 4](lab4.md).

<!-- /dojo-reveal -->

Clean up, back on `main` (`-D` because the branch was never merged). The `rm` removes the leftover files, which would otherwise follow you to `main`:

```sh
rm -f config.env .gitignore
git switch main
git branch -D ignore-demo
git status
```

---

## Troubleshooting

| You see | Cause / fix |
|---|---|
| `error: pathspec 'roster/team.yaml' did not match any file(s) known to git` | A typo or an untracked file. Run `git status` for the exact name, and `cd` into the clone. |
| a file still shows as modified after adding it to `.gitignore` | It's already tracked. `git rm --cached <file>` and commit, then rotate any secret in it. |
| `git restore` ran and the edit is gone | Edits that were never staged can't be recovered. Stash or commit before you experiment. |
| `fatal: not a git repository (or any of the parent directories)` | You're not inside the clone. `cd ~/lab/sample-training-repo`. |

---

## Exit

Write three lines, in the chat or on paper:

1. Something I predicted wrongly today was…
2. Before I run `git restore`, I will check…
3. At work I'd keep a file out of git because…

<!-- dojo-reveal: Say it in your own words (check yourself) -->

- Files live in three places (working tree, index, HEAD). `git add` moves a change from the first to the second, `git commit` from the second to the third.
- `git diff` compares working tree to index. `git diff --staged` compares index to HEAD.
- `git restore <file>` copies index to working tree: it discards edits for good. `git restore --staged <file>` copies HEAD to index: it unstages and keeps your edit.
- `.gitignore` keeps untracked files out of `git status` and `git add .`. It does nothing for a file already committed, and never un-leaks a secret.

<!-- /dojo-reveal -->

**Next:** [lab3.md](lab3.md): stashing, for when you need to switch branches mid-edit.
