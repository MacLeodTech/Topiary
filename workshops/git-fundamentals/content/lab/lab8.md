# Lab 8: The Team Toolkit

**Goal:** by the end of this lab you will have tried the git features teams reach for once the basics are solid (aliases, worktrees, submodules, hooks, shallow and sparse clones) and you will be able to say which one fits which problem.

**Skills you build:** shortcuts with `alias` · two branches at once with `worktree` · a repo inside a repo with `submodule` · checks before commit with hooks · small clones with `--depth` and `sparse-checkout` · know what LFS, signing and `.gitattributes` are for

**Level:** L1 throughout. Each stage is short and stands alone: it is a tour, not a test. Do them in order; the later ones reuse the folder you build in stage 2.

**Time:** about 25 minutes (an estimate until the class dry run).

> **Starting here?** Run `dojo prep 8` first. It is safe to run even if you did the earlier labs. Everything you create lives under `~/lab/toolkit` and you delete it at the end. No lab here touches the shared server.

> **Fast lane.** Know all of these? Do the [decide task](#decide-which-tool) and skim the "know it exists" table. When `dojo sensei check` shows *Shortcut*, *Second Desk*, *Repo in a Repo* and *Gatekeeper* as earned, you are done.

> **Short on time?** Pick two stages that match your work (for example hooks and shallow clones), then do the *Decide* task and skim *Know it exists*.

---

## Warm-up

From Lab 7, no notes. Answers are below.

1. A teammate pushed to the branch you just rewrote. Which push flag refuses, and which one would erase their work?
2. In a rebase plan, which verb folds a commit into the one above and keeps both messages?
3. After a rewrite goes wrong, which bookmark takes you back to where the branch was?

<!-- dojo-reveal: Show the answers -->

1. `--force-with-lease` refuses (stale info). Plain `--force` would erase their commit.
2. `squash` (`fixup` keeps only the upper message).
3. `ORIG_HEAD`, or any line from `git reflog`.

<!-- /dojo-reveal -->

---

## The idea: git has a toolbox beyond the daily loop

Labs 1 to 7 are the daily loop. This lab is the next shelf: things you will meet within weeks of working on a real team, usually the first time something annoys you.

| Problem | Tool |
|---|---|
| I type the same long command every day | **alias** |
| I need to look at another branch without losing my place | **worktree** |
| Our project uses another team's library, pinned to a version | **submodule** |
| Everybody keeps committing a mistake we could catch automatically | **hook** |
| The repo is huge and I need a fraction of it | **shallow** and **sparse** clone |

---

## In this lab

| Command | What it does |
|---|---|
| `git config --global alias.<name> "<command>"` | Make `git <name>` a shortcut |
| `git worktree add <dir> -b <branch>` | Check out a second branch in a second folder, sharing one repo |
| `git worktree list` / `remove` | See your worktrees / delete one |
| `git submodule add <url> <dir>` | Include another repo at a fixed commit |
| `git submodule update --init` / `--remote` | Fill in submodules after a clone / move them to the latest |
| `.git/hooks/pre-commit` | A script git runs before each commit; a non-zero exit blocks it |
| `git clone --depth 1` | Clone only the latest commit |
| `git sparse-checkout set <dir>` | Check out only some folders |
| `git clean -n` / `-fd` | Show / delete untracked files |

---

## Stage: Shortcuts

### 1. Alias the command you always type

By now you have typed `git log --oneline --graph --decorate` a lot. Make it one word.

```sh
git config --global alias.lg "log --oneline --graph --decorate --all"
git lg -5
git config --global --get-regexp '^alias\.'
```

**Predict:** where did the alias get stored? Open `~/.gitconfig` (`cat ~/.gitconfig`) to check. Does it apply to every repo, or only this one? What would change if you left out `--global`?

<!-- dojo-reveal: What you should see -->

`~/.gitconfig` has a new `[alias]` section. `--global` means "for me, in every repo". Without it, git writes to `.git/config` inside the current repo and the alias exists only there. Aliases can also run any shell command if they start with `!`, for example `git config --global alias.last "!git log -1 --stat"`.

<!-- /dojo-reveal -->

---

## Stage: Two branches at once

### 2. A second working folder

You are halfway through something on a branch and a colleague asks you to look at a fix on another. You do not want to stash, commit, or lose your place. A **worktree** is a second folder with a different branch checked out, sharing the same history and objects. Nothing is cloned again.

First make the workspace you will use for the rest of the lab: a small repo of its own.

```sh
mkdir -p ~/lab/toolkit
cd ~/lab/toolkit
git init -b main app
cd app
echo "# App" > README.md
git add README.md
git commit -m "Start the app"
git switch -c feature
echo "work in progress" > feature.txt
git add feature.txt
git commit -m "Start the feature"
git worktree add ../app-review -b review-fix main
git worktree list
```

You are on `feature` in `~/lab/toolkit/app`, and a second folder `~/lab/toolkit/app-review` has `review-fix` checked out. Do something in each.

```sh
cd ../app-review
echo "fixed" > fix.txt
git add fix.txt
git commit -m "A fix, made in the second folder"
cd ../app
git branch --list
```

**Predict:** if you now try `git switch review-fix` from `app`, what happens? Then try it.

```sh
git switch review-fix
```

<!-- dojo-reveal: What you should see -->

`fatal: 'review-fix' is already checked out at '.../app-review'`. A branch can be checked out in only one worktree at a time, which stops two folders from moving the same label under each other. Your `feature` work in `app` was untouched the whole time.

<!-- /dojo-reveal -->

Merge the fix and remove the second folder when you are done with it.

```sh
git merge review-fix -m "Take the review fix"
git worktree remove ../app-review
git worktree list
git branch -d review-fix
```

---

## Stage: A repo inside a repo

### 3. A submodule pins another repo at one commit

A **submodule** records "put repo X here, at commit Y". It is how a project includes a library that has its own history and releases. First make a small library to include. It is a "remote" on your own disk, so no network is involved.

```sh
cd ~/lab/toolkit
git init -q --bare -b main lib.git
git clone -q lib.git lib-work
cd lib-work
git config user.name "$(git -C ../app config user.name)"
git config user.email "$(git -C ../app config user.email)"
echo "version 1" > lib.txt
git add lib.txt
git commit -m "Library v1"
git push -q origin main
cd ../app
```

Now add it to `app` as a submodule.

```sh
git -c protocol.file.allow=always submodule add ~/lab/toolkit/lib.git vendor/lib
git status
```

(`-c protocol.file.allow=always` is only needed because the "remote" is a plain folder. Git blocks that by default for safety; real repos are `https://` or `ssh` URLs.)

**Predict:** `git status` lists two new files. What are they? Then check with the commands below. What is special about `vendor/lib` in the index?

```sh
git diff --cached --stat
cat .gitmodules
git ls-files -s vendor/lib
```

<!-- dojo-reveal: What you should see -->

`.gitmodules` (the URL and the path) and `vendor/lib`. `git ls-files -s` shows mode **160000**: git is not storing the files of the library, only the **hash of one commit** of it. The submodule is a pointer.

<!-- /dojo-reveal -->

```sh
git commit -m "Add the library as a submodule"
```

Now the library moves on, and `app` has to choose to follow.

```sh
git -C ../lib-work commit --allow-empty -m "Library v2"
git -C ../lib-work push -q origin main
git -c protocol.file.allow=always submodule update --remote vendor/lib
git status
```

**Check yourself:** `git status` now says `modified: vendor/lib (new commits)`. What would you have to do to make `app` use the new version permanently, and what do your teammates need to do afterwards?

<!-- dojo-reveal: Compare your answer -->

Commit the changed pointer (`git add vendor/lib && git commit`), then push. A teammate pulls and runs `git submodule update --init` so their `vendor/lib` moves to the pinned commit; **pulling alone does not update the submodule folder**. That, and a freshly cloned repo showing an empty `vendor/lib`, is the number one submodule surprise. Try it:

```sh
git add vendor/lib
git commit -m "Move to library v2"
git clone -q ~/lab/toolkit/app ~/lab/toolkit/app-copy
ls ~/lab/toolkit/app-copy/vendor/lib
git -C ~/lab/toolkit/app-copy -c protocol.file.allow=always submodule update --init
ls ~/lab/toolkit/app-copy/vendor/lib
```

(A clone can get it in one go with `git clone --recurse-submodules <url>`.)

<!-- /dojo-reveal -->

---

## Stage: A check before every commit

### 4. A pre-commit hook

A **hook** is a script git runs at a set moment. `pre-commit` runs before a commit is created, and if it exits non-zero the commit is stopped. Write one that refuses staged text containing `DO NOT COMMIT`.

```sh
cd ~/lab/toolkit/app
cat > .git/hooks/pre-commit <<'EOF'
#!/bin/sh
if git diff --cached | grep -q "DO NOT COMMIT"; then
  echo "pre-commit: found 'DO NOT COMMIT' in the staged changes" >&2
  exit 1
fi
EOF
chmod +x .git/hooks/pre-commit
```

**Predict:** will the commit below succeed? And the one after it?

```sh
echo "DO NOT COMMIT this debug line" > scratch.txt
git add scratch.txt
git commit -m "Add scratch notes"
git status --short
```

<!-- dojo-reveal: What you should see -->

The commit is **refused** with the hook's message, and `scratch.txt` stays staged. Fix it, or skip the hook on purpose:

```sh
echo "a harmless line" > scratch.txt
git add scratch.txt
git commit -m "Add scratch notes"
```

`git commit --no-verify` skips pre-commit and commit-msg hooks. That is why hooks catch mistakes, not attackers: the author can always bypass them, so anything that has to be enforced belongs in CI or the server too.

<!-- /dojo-reveal -->

**Check yourself:** the hook lives in `.git/hooks`. Will a teammate who clones `app` get it? How would you share it?

<!-- dojo-reveal: Compare your answer -->

No. Everything inside `.git` stays on your machine. To share checks, keep the scripts in a tracked folder (say `hooks/`) and have everyone run `git config core.hooksPath hooks`, or use a tool such as `pre-commit`, which does that for you.

<!-- /dojo-reveal -->

---

## Stage: Smaller copies of a big repo

### 5. Shallow and sparse clones

A big repo can take minutes to clone. You can ask for less history, fewer folders, or both. Use your sample repo as the source.

```sh
cd ~/lab/toolkit
git clone --depth 1 --sparse "file://$HOME/lab/sample-training-repo" slim
cd slim
git log --oneline | wc -l
ls
git sparse-checkout set roster
ls
```

**Predict:** how many commits does `git log` show, and why? What does `ls` show the first time, and after `sparse-checkout set`?

<!-- dojo-reveal: What you should see -->

One commit: `--depth 1` fetched only the latest, so there is no history to show (the `file://` form is needed or git copies everything). `--sparse` starts with just the top-level files; `sparse-checkout set roster` adds that one folder. The other folders exist in git's database as far as the commit goes, but are not on disk. Undo either one:

```sh
git sparse-checkout disable
git fetch --unshallow
git log --oneline | wc -l
```

<!-- /dojo-reveal -->

> A third trick, `--filter=blob:none`, makes a "partial clone" that downloads file contents only when needed. It needs server support, and is worth asking about for very large repos.

---

## Stage: Clean up the mess

### 6. Untracked files

Builds and experiments leave files that git does not track. `git clean` deletes them, and a mistake is permanent (they were never committed), so always look first.

```sh
cd ~/lab/toolkit/app
echo "junk" > temp.log
mkdir tmpdir && echo "junk" > tmpdir/a.txt
git clean -nd
```

`-n` is a dry run: it prints what **would** be deleted. Read it. When it lists only things you want gone:

```sh
git clean -fd
git status --short
```

**Check yourself:** why is `git clean -fd` more dangerous than `git restore`?

<!-- dojo-reveal: Compare your answer -->

`restore` only reverts files git already knows, which exist in history. `clean` removes files git has **never seen**, so there is no commit to get them back from. It also skips files matched by `.gitignore` unless you add `-x`, which is how people delete their own `.env`.

<!-- /dojo-reveal -->

---

## Know it exists

You will not need these today, but you should recognise them when a teammate says them. Each is a place to look, not a thing to learn now.

| Name | What it is for | Where to start |
|---|---|---|
| **Git LFS** | Large binaries (images, models) kept out of the repo's history; git stores small pointer files | `git lfs track "*.psd"` writes to `.gitattributes` |
| **`.gitattributes`** | Per-path rules: line endings (`text eol=lf`), diff settings, LFS | `* text=auto` is a safe default for mixed Windows and Linux teams |
| **Signed commits** | A "Verified" badge proving the author's key made the commit | `git config gpg.format ssh`, `user.signingkey`, `commit.gpgsign true` |
| **`git describe`** | A readable name for a commit from the nearest tag, like `v1.1-3-gabc123` | `git describe --tags` |
| **`git archive`** | A zip or tarball of a commit with no `.git` in it | `git archive -o out.zip HEAD` |
| **`git gc` / `maintenance`** | Tidy and compress the object store; git runs it for you | `git maintenance start` |
| **`git rerere`** | Remember how you resolved a conflict and reuse it | `git config --global rerere.enabled true` |
| **`git notes`** | Attach text to a commit without changing it | `git notes add -m "..." HEAD` |

---

## Decide: which tool

No running for this one. Pick the best tool for each situation and say why.

1. A reviewer asks for a change while you are halfway through your own branch, with a dirty working tree.
2. Your service depends on a shared internal library that other teams also develop and release on their own schedule.
3. Three people keep pushing code with `console.log` left in. You want it caught before the commit exists.
4. Your CI job spends four minutes cloning a ten-year-old repo just to run linters on one folder.
5. You are on a new laptop and want `git lg` to behave the same everywhere.

**Pair up.** Before you open the answers, spend a minute comparing yours with a neighbour (or say them aloud in the chat). Where did you differ? Defend your pick in one sentence.

<!-- dojo-reveal: Compare your answers -->

1. **Worktree.** A second folder, no stash and no loss of place.
2. **Submodule** (or a package manager if the library is published as one). It pins an exact version of the other repo and keeps its history separate.
3. **Pre-commit hook**, shared with `core.hooksPath` or a tool. Back it with a CI check: hooks can be skipped.
4. **Shallow plus sparse clone** (`--depth 1`, `sparse-checkout set <folder>`).
5. **Alias** in your dotfiles (`~/.gitconfig`), copied to the new machine.

<!-- /dojo-reveal -->

---

## Clean up

```sh
cd ~/lab
rm -rf ~/lab/toolkit
git config --global --unset alias.lg
```

---

## Troubleshooting

| You see | Cause / fix |
|---|---|
| `fatal: '<branch>' is already checked out at '<path>'` | A worktree already has it. Work in that folder, or `git worktree remove` it first. |
| `fatal: '<path>' already exists` on `worktree add` | The folder is there. Pick a new path, or remove the old folder and run `git worktree prune`. |
| `fatal: transport 'file' not allowed` | Git blocks plain-folder submodules by default. Add `-c protocol.file.allow=always` (only for local test repos). |
| `vendor/lib` is empty after a clone | Submodules are not filled in by default. `git submodule update --init` (or clone with `--recurse-submodules`). |
| `modified: vendor/lib (new commits)` after a pull | The pointer moved but the folder did not. `git submodule update --init`. |
| The hook does not run | It must be named exactly `pre-commit`, with no extension, and be executable (`chmod +x`). |
| `hint: The '.git/hooks/pre-commit' hook was ignored because it's not set as executable.` | `chmod +x .git/hooks/pre-commit`. |
| `git log` shows one commit after a clone | It is a shallow clone. `git fetch --unshallow` to get the rest. |
| `fatal: not a git repository` while in `~/lab/toolkit` | You are in the folder that holds the repos, not in one. `cd app`. |

---

## Exit

Write three lines, in the chat or on paper:

1. The tool from today I will try first at work is… because…
2. Something that surprised me was…
3. A problem on my team that one of these tools would help with is…

<!-- dojo-reveal: Say it in your own words (check yourself) -->

- **Alias:** `git config --global alias.<name> "<command>"` makes a shortcut; it lives in `~/.gitconfig`.
- **Worktree:** a second folder with another branch checked out, sharing one repo. A branch can be checked out in one worktree at a time.
- **Submodule:** a pointer (mode 160000) to one commit of another repo. After cloning, `git submodule update --init`. Moving it forward is a commit in the outer repo.
- **Hook:** a script in `.git/hooks`; a non-zero exit blocks the commit. Not shared by cloning, and skippable with `--no-verify`.
- **Shallow and sparse:** `--depth 1` for less history, `sparse-checkout` for fewer folders.
- **`git clean -n`** first, always.

<!-- /dojo-reveal -->

**Bonus:** make the hook shareable. Move the script to `~/lab/toolkit/app/hooks/pre-commit`, commit it, then run `git config core.hooksPath hooks` and show that a fresh clone gets the check after one config line.

**Next:** back to the [README](README.md) for the quick reference, or the [cheat sheet](cheat-sheet.md).
