# Git Cheat Sheet

A quick reference for the commands used across [lab1.md](lab1.md)-[lab6.md](lab6.md). Print this, `glow` it, or keep it open in a split pane. You don't need to memorize any of it.

---

## Command map

Every command in the course, and the lab that teaches it. The sections below have the flags and examples.

| Command | What it does | Lab |
|---|---|---|
| `git config` / `git init` / `git remote -v` | One-time setup / start a new repo / see where `origin` points | 1 |
| `git clone <url>` | Download a repo and its whole history to your machine | 1 |
| `git status` | Show what's modified, staged and untracked. Run it constantly | 1 |
| `git branch` / `git switch -c <name>` | List branches / create one and switch to it | 1 |
| `git add <file>` | Stage a change: put it in the draft of your next commit | 1 |
| `git commit -m "msg"` | Save everything staged as a permanent snapshot on this branch | 1 |
| `git push` | Send your commits to the remote so others can see them | 1 |
| `git pull` | Fetch the remote's new commits and merge them into your branch | 1, 6 |
| `git cat-file -p HEAD` | Show what a commit is made of: snapshot, parent, author, message | 1 |
| `git diff` / `git diff --staged` | Show the exact changes: unstaged / staged | 2 |
| `git restore <file>` | Throw away uncommitted edits to a file (destructive) | 2 |
| `git restore --staged <file>` | Unstage a file but keep your edit | 2 |
| `git add -p <file>` | Stage a file one chunk at a time, to keep one commit to one idea | 2 |
| `git commit --amend` | Replace your last commit with a corrected one (before you push) | 2 |
| `.gitignore` | Not a command: a file listing what git should never track | 2 |
| `git stash` / `git stash pop` | Set uncommitted work aside, then bring it back | 3 |
| `git log` / `git show <commit>` | Browse history / see exactly what one commit changed | 4 |
| `git blame <file>` | Show who last changed each line, and in which commit | 4 |
| `git log -S"text"` | Find the commits that added or removed some text | 4 |
| `git fetch --prune` / `git branch -d <name>` | Forget deleted remote branches / delete a merged local branch | 1 |
| `git rm --cached <file>` / `git ls-files <file>` | Stop tracking a file but keep it on disk / check whether git still tracks it | 2 |
| `git tag <name>` / `git switch --detach <tag>` | Label a commit for good / look at the project as it was | 4 |
| `git bisect start / good / bad / run / reset` | Binary-search history for the commit that broke something | 4 |
| `git merge <branch>` | Combine another branch's commits into the current one (fast-forward or merge commit) | 5, 6 |
| `git rebase <branch>` | Replay your commits on top of another branch (new hashes, straight history) | 6 |
| `git cherry-pick <commit>` | Copy one commit onto the current branch | 6 |
| `git pull --rebase` / `--no-rebase` | Fetch, then replay or merge your commits onto the server's | 6 |
| `git revert <commit>` | Undo a commit by adding a new one (safe once pushed) | 5 |
| `git reset --soft` / `--hard HEAD~1` | Undo your last *local* commit, keeping or discarding its changes (never after pushing) | 5 |
| `git reflog` / `git switch -c <name> HEAD@{1}` | List every place `HEAD` has been / bring a "lost" commit back on a new branch | 5 |
| `git rebase -i <base>` | Edit your local commits: `pick`, `reword`, `squash`, `fixup`, `drop`, `edit` | 7 |
| `git commit --fixup <hash>` / `git rebase -i --autosquash` | Mark a fix for an earlier commit / let git fold it in automatically | 7 |
| `git reset --hard ORIG_HEAD` | Undo a rebase: go back to where `HEAD` was before it started | 7 |
| `git push --force-with-lease` | Push rewritten history, but only if the server is what you last saw | 7 |
| `git config --global alias.<name> "<cmd>"` | Your own shortcut for a long command | 8 |
| `git worktree add <path> <branch>` | A second checkout of the repo, on another branch, at the same time | 8 |
| `git submodule add <url> <path>` / `git submodule update --init` | Embed another repo at a pinned commit / fill in an empty submodule folder | 8 |
| `git clone --recurse-submodules <url>` | Clone a repo and its submodules in one go | 8 |
| `git config core.hooksPath <dir>` | Use a shared folder of hooks (such as `pre-commit`) | 8 |
| `git clone --depth 1` / `git sparse-checkout set <dir>` | Latest commit only / only some folders on disk | 8 |
| `git clean -n` / `git clean -fd` | Preview / delete untracked files (the second cannot be undone) | 8 |

The pattern behind most of these: your work moves from the **working tree** (your files) to the **index** (the next commit's draft) to **HEAD** (your last commit) to the **remote** (the shared copy). Almost every command moves work one step along that line, or back. Lab 2 makes that picture concrete.

---

## Setup (already done for you here)

Your Git identity is pre-configured to match your student account. This is how you set up any new machine, once:

```sh
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
git config --global init.defaultBranch main
git config --global --list     # verify
```

Without a name and email, `git commit` stops with `Please tell me who you are`. To start a repo from nothing, or to see where `origin` points:

```sh
git init                       # make an empty repo here (a hidden .git folder)
git remote add origin <url>    # name a remote; `clone` does this for you
git remote -v                  # list remotes and their URLs
```

`origin` is only a conventional name for a URL. `git clone` is `init`, plus `remote add`, plus a download. See [lab1.md](lab1.md).

---

## The Everyday Workflow

### Get the repo

```sh
git clone <repository-url>   # full copy, once per repo
cd <repo-name>
git pull                     # get the latest from the remote
```

`clone` downloads every commit and branch, not just the current snapshot. After cloning, you have the whole project's history on your machine. `pull` fetches new commits from the remote and merges them into your current branch; run it whenever you start work, so you're not building on stale history.

### Create a branch for your work

```sh
git switch -c <branch-name>
```

Creates a new branch pointing at your current commit and switches you onto it. Work on a branch, not directly on `main`, so your in-progress changes can't affect anyone else until you're ready to share them.

`git switch` is the command made just for moving between branches (`git switch <branch-name>` goes to an existing one). The older `git checkout -b <branch-name>` and `git checkout <branch-name>` do the same job and fill existing docs and scripts, so you will see them; this workshop uses `switch`.

### See what changed

```sh
git status              # which files changed, and how (modified/staged/untracked)
git diff                # the exact line-by-line changes, unstaged
git diff <filename>      # the same, for one file
```

`git status` is the command you'll run more than any other. It always tells you exactly where you stand. `git diff` shows you the content of the change, not just which files it touched; read it before every commit.

### Stage and commit

```sh
git add <filename>          # stage one file
git add .                   # stage everything changed
git commit -m "message"     # save a snapshot of what's staged
```

Staging is a deliberate middle step: it lets you build a commit out of exactly the changes you want, even if your working directory has other, unrelated edits sitting around. The commit message should say what changed and, if it isn't obvious, why. `"fix bug"` tells a reviewer nothing; `"fix off-by-one error in roster loop"` does.

A commit is more than a diff: `git cat-file -p HEAD` shows its `tree` (the snapshot), its `parent` (the commit before; a merge has two), the author and the message. The hash is computed from all of it, so changing any part makes a different commit. That is why `--amend` and `rebase` make *new* commits.

### Push and share

```sh
git push -u origin <branch-name>   # first push from this branch
git push                           # every push after that
```

Nothing you've done is visible to anyone else until you push. Up to that point, everything (branch, commits) exists only on your machine. `-u` remembers the branch's remote so later pushes don't need the full form.

Then open a pull request in Forgejo: click **Open Forgejo** from the workshop landing page (this signs you in automatically), find your branch, and open a PR into `main`.

### Clean up after it's merged

```sh
git switch main
git pull
git fetch --prune                  # or: git fetch -p
git branch -d <branch-name>
```

Once a PR merges, Forgejo deletes the branch on the server, but your local clone doesn't find out on its own. `git fetch --prune` removes local *remote-tracking* branches (`origin/<branch-name>`) whose remote no longer exists; `git branch -d` then removes your own local branch (it refuses if the branch isn't fully merged, so it's safe to run without checking first). If it refuses after a *squash* merge, that is expected: `main` got a brand-new commit, so git cannot see yours in it. Once the PR shows merged, `git branch -D <name>` is fine.

---

## Branching & Navigation

```sh
git branch                        # list local branches (* marks the current one)
git branch -a                     # list remote branches too
git switch <branch-name>          # switch to an existing branch
git switch -c <branch-name>     # create and switch, in one step
git branch <branch-name>          # create a label here WITHOUT switching to it
git branch -d <branch-name>       # delete a branch (only if it's merged)
git branch -D <branch-name>       # delete a branch, even if it isn't merged
git fetch --prune                 # remove remote-tracking branches deleted on the server
git log --oneline                 # history, one line per commit
git log --oneline --graph --all   # the same, with a branch/merge graph
```

---

## Reviewing & Undoing Before You Commit

See [lab2.md](lab2.md) for a hands-on walkthrough of all of this.

```sh
git restore <filename>            # discard uncommitted changes to a file
git restore .                     # discard ALL uncommitted changes (careful!)
git restore --staged <filename>   # unstage a file, keeping the edit
```

To commit only *part* of a file, stage it chunk by chunk:

```sh
git add -p <filename>     # y = stage this hunk, n = skip it, ? = help
git diff --staged         # what the commit will contain
git diff                  # what is still waiting
```

`git restore` only ever touches uncommitted work. Once something is committed, restoring won't undo it (see "Undoing Committed Changes" below instead). It's destructive for what it does touch: there's no confirmation prompt, so double-check with `git status`/`git diff` first if you're not certain.

---

## Stashing

See [lab3.md](lab3.md) for a full walkthrough. Use this when you need to switch branches but aren't ready to commit yet.

```sh
git stash          # set aside uncommitted changes; working tree goes clean
git stash list      # see everything you've stashed
git stash pop       # restore the most recent stash and remove it from the stack
git stash apply     # restore the most recent stash but keep it on the stack
```

Stashing is a short-term clipboard, not storage. If you're not coming back to it soon, commit the work instead (even to a throwaway branch).

---

## Undoing Committed Changes

See [lab5.md](lab5.md) for the full walkthrough, including why this distinction matters.

### Not pushed yet (local only): safe to rewrite history

```sh
git reset --soft HEAD~1     # undo the last commit, keep the changes staged
git reset --hard HEAD~1     # undo the last commit, discard the changes entirely
git commit --amend -m "New message"   # fix the last commit's message
git commit --amend --no-edit          # add staged changes to the last commit, message unchanged
```

Prefer `git reset --hard origin/<branch>` over counting commits with `HEAD~N` whenever the branch tracks a remote (`git fetch` first, so `origin/<branch>` is current). "Match the server" can't be off by one; `HEAD~2` when you meant `HEAD~3` silently discards a commit. `--hard` also throws away uncommitted edits in your working directory, with no confirmation, so commit or stash them first.

### Committed on the wrong branch (not pushed)

```sh
git branch <new-branch>            # 1. label the commits where they are (you don't switch)
git fetch                          # 2. refresh your record of the server
git reset --hard origin/<wrong-branch>   # 3. move the wrong branch back to the server's version
git switch <new-branch>            # 4. carry on, on the right branch
```

A branch is a label pointing at a commit, not a container, so the commits never move. You add a second label, then move the first one off them. Create the new label **before** the `reset`: that's what makes the destructive step safe. See [lab1.md](lab1.md) step 9 for the walkthrough.

If you already pushed to the wrong branch, don't reset it. Use `git revert` the commit on the shared branch instead (below).

### Already pushed (shared with others): never rewrite history

```sh
git revert <commit-hash>
```

`revert` creates a *new* commit that undoes an earlier one, instead of erasing anything, so anyone who already pulled the original commit isn't left with a broken local history. Find the hash to revert with `git log --oneline`. **Never use `git reset` on a branch someone else might already have pulled from**. That's the line that matters, not whether you personally think it's safe.

### Lost a commit? Look in the reflog

```sh
git reflog                          # every place HEAD has been, newest first
git show HEAD@{1}                   # what HEAD pointed at one move ago
git switch -c rescued HEAD@{1}      # give that commit a branch again
```

After a `reset --hard` or a deleted branch, the commits are still there until git cleans up (weeks later). The reflog is **local to your machine** and cannot bring back uncommitted edits. See [lab5.md](lab5.md).

---

## Combining Branches

See [lab6.md](lab6.md). Where both branches have moved, you choose how to combine them:

```sh
git merge <branch>          # fast-forward if the branch is just ahead, otherwise a merge commit
git merge --no-ff <branch>  # always make a merge commit
git rebase <branch>         # replay MY commits on top of <branch> (new hashes, straight line)
git rebase --continue       # after fixing a conflict mid-rebase
git rebase --abort          # give up and go back
git cherry-pick <commit>    # copy ONE commit onto this branch (new hash)
```

- **Fast-forward:** your branch is simply behind, so git moves the label. No new commit.
- **Merge commit:** both sides have new commits, so a commit with two parents joins them.
- **Rebase:** your commits are copied onto a new base, so they get new hashes. **Rebase your own unpushed work; merge anything shared.** Never rebase commits someone else may have pulled.
- **During a rebase the conflict markers swap:** above `=======` is the branch you are rebasing *onto*, below it is *your* commit.

### What `git pull` does

`git pull` is `git fetch` (download) followed by a merge or a rebase (combine). When your branch and the server's have both moved, recent git asks which:

```sh
git fetch                   # update origin/<branch> only; your files do not change
git pull --rebase           # replay my commits on top of the server's
git pull --no-rebase        # merge them (a merge commit)
git pull --ff-only          # refuse unless it is a fast-forward
git config --global pull.rebase false   # or true / pull.ff only: choose a default once
```

---

## Tidying History (Before You Share It)

See [lab7.md](lab7.md). Only for commits nobody else has pulled:

```sh
git rebase -i main                  # edit the commits since main in your editor
git commit --fixup <hash>           # a fix labelled for an earlier commit
git rebase -i --autosquash main     # git puts each fixup next to its target
git rebase --abort                  # stop in the middle and go back
git reset --hard ORIG_HEAD          # undo a finished rebase
git push --force-with-lease         # push the rewrite, safely
```

| Verb | Effect |
| --- | --- |
| `pick` | keep the commit as it is |
| `reword` | keep it, edit the message |
| `squash` | fold into the commit above, combine the messages |
| `fixup` | fold into the commit above, drop this message |
| `drop` | delete the commit |
| `edit` | pause at this commit so you can change it, then `git rebase --continue` |

`--force-with-lease` refuses if someone pushed since your last `git fetch`, so it cannot erase their work. Plain `--force` overwrites whatever is there. Use either only on a branch that is yours alone, never on `main`.

---

## The Team Toolkit

See [lab8.md](lab8.md).

```sh
git config --global alias.lg "log --oneline --graph --all"   # then: git lg
git worktree add ../hotfix main      # second checkout; remove with: git worktree remove ../hotfix
git submodule add <url> libs/tools   # a repo inside a repo, pinned to one commit
git submodule update --init          # fill in the folder after a plain clone
git clone --recurse-submodules <url> # or do it at clone time
git config core.hooksPath .githooks  # hooks (pre-commit) from a shared folder
git clone --depth 1 <url>            # shallow: latest commit only
git sparse-checkout set <folder>     # only this folder on disk
git clean -n                         # preview untracked files to delete
git clean -fd                        # delete them (cannot be undone)
```

Know it exists: **Git LFS** (big files), `.gitattributes` (line endings, how files are treated), signed commits, `git describe`, `git archive`, `git gc` / `git maintenance`, `git rerere` (remember conflict fixes), `git notes`.

---

## Merge Conflicts

A conflict happens when two branches change the same line differently and git can't pick a winner automatically. See [lab5.md](lab5.md) to cause and resolve one yourself. Git marks the disputed section like this:

```text
<<<<<<< HEAD
your current branch's version
=======
the incoming branch's version
>>>>>>> other-branch
```

To resolve: open the file, decide what the final content should be, delete the `<<<<<<<`/`=======`/`>>>>>>>` markers yourself, then:

```sh
git add <filename>
git commit
```

To bail out entirely and start over:

```sh
git merge --abort
```

---

## Ignoring Local-Only Files

Add patterns to a `.gitignore` file at the repo root for files that should never be tracked: build output, editor settings, local secrets:

```gitignore
.DS_Store
.env
*.log
dist/
```

`.gitignore` only affects files git doesn't already know about. It does not untrack a file that was already committed, and it does nothing to remove a secret from history. If a secret was ever committed, treat it as exposed and rotate it. See [lab2.md](lab2.md).

---

## Tags and Looking Back

See [lab4.md](lab4.md).

```sh
git tag v1.0 [<commit>]          # a label that never moves (on this commit, or the one named)
git tag -a v1.1 -m "Release 1.1" # an annotated tag: has a message
git tag                          # list tags
git push origin v1.0             # tags are local until pushed (or: git push --tags)
git switch --detach v1.0         # look at the project as it was; HEAD is on a commit, not a branch
git switch main                  # back to a branch
```

In a **detached HEAD**, a commit belongs to no branch. Save it with `git switch -c <name>` before you leave, or it will be lost.

---

## Investigating History

See [lab4.md](lab4.md) for a full walkthrough.

```sh
git log                           # full detail: author, date, message
git log --oneline                 # one line per commit
git show <commit-hash>            # exactly what one commit changed
git blame <filename>              # who last touched each line, and in which commit
git log -p <filename>             # full history of changes to one file
git diff <branch-1>..<branch-2>    # everything that differs between two branches
git log -S"text"                  # the commits that added or removed some text
```

To find *which commit broke something* when there is no text to search for, binary-search history:

```sh
git bisect start
git bisect bad                    # the current commit is bad
git bisect good <commit>          # this old one was good; git checks out the middle
git bisect good                   # (or bad) at each step, until it names the first bad commit
git bisect reset                  # go back to where you started
git bisect run <command>          # let git test each step: exit 0 = good
```

---

## Common Scenarios & Quick Fixes

**"I made my commits on `main` (or any wrong branch) and haven't pushed"**

```sh
git branch good-branch                 # label the commits first
git fetch && git reset --hard origin/main   # move main back to the server's version
git switch good-branch
```

Nothing is lost. See **Committed on the wrong branch** above, and [lab1.md](lab1.md) step 9.

**"I forgot to add a file to my last commit"**

```sh
git add <filename>
git commit --amend --no-edit
```

**"I want to see what's on `main` before pulling"**

```sh
git fetch                  # download updates, don't merge them yet
git diff main origin/main  # compare your main to the remote's main
git pull                   # now actually merge it in
```

**"Which branches have already been merged?"**

```sh
git branch --merged
```

**"`git branch -a` still shows branches that were already merged and deleted on the server"**

```sh
git fetch --prune
```

Deleting a branch on the server doesn't touch your local remote-tracking branches. `git fetch --prune` syncs them by removing any whose remote counterpart is gone.

**"push rejected: updates were rejected because the remote contains work..."**

The remote has commits you don't have locally yet. `git fetch`, then `git pull --rebase` (or `--no-rebase`) to bring them in (resolve a conflict if one comes up), then push again. If git says `Need to specify how to reconcile divergent branches`, that is the same situation: pick one. See [lab6.md](lab6.md).

**"My push was rejected after a rebase"**

You rewrote commits that were already on the server, so the histories diverged on purpose. Use `git push --force-with-lease`, not plain `--force`. If the lease refuses, a teammate pushed: `git fetch`, look at what they added, rebase again, then retry. See [lab7.md](lab7.md).

**"I lost a commit"**

`git reflog`, find the entry, then `git switch -c rescued <hash>` (or `HEAD@{n}`). See [lab5.md](lab5.md).

**"My submodule folder is empty"**

`git submodule update --init` (after a plain `git clone`). Next time use `git clone --recurse-submodules <url>`. See [lab8.md](lab8.md).

**"I want only one commit from another branch"**

```sh
git cherry-pick <commit-hash>
```

**"detached HEAD state"**

You've checked out a specific commit or tag instead of a branch. `git switch main` (or any branch name) gets you back onto a branch. If you made commits while detached, save them first with `git switch -c <new-branch>`.

---

## Glossary

- **Repository (repo):** a folder containing your files plus the full git history (the hidden `.git` folder).
- **Commit:** a saved snapshot of staged changes, with a message.
- **Branch:** an independent line of work; defaults to `main`.
- **Remote:** the shared copy on the Forgejo server, usually called `origin`.
- **Remote-tracking branch:** your local record of where a remote's branch was as of your last fetch (e.g. `origin/main`), not a branch you work on directly. `git fetch --prune` cleans it up once the real branch is deleted.
- **Clone:** download a repo and its full history to your machine.
- **Pull / push:** sync commits down from / up to the remote.
- **Staging area:** where you mark exactly what goes into the next commit.
- **Merge:** combine one branch's changes into another. A **fast-forward** just moves the label; a **merge commit** has two parents.
- **Rebase:** replay your commits on top of another branch, as new commits. Only for work nobody else has.
- **Cherry-pick:** copy a single commit onto the current branch.
- **Tag:** a label on a commit that never moves; used for releases.
- **Detached HEAD:** `HEAD` points at a commit (or tag) directly, not at a branch.
- **Hunk:** one contiguous chunk of a diff. `git add -p` stages hunk by hunk.
- **Origin:** the conventional name for the remote you cloned from; just a name for a URL.
- **Pull request (PR):** a proposal to merge a branch, with room for review and discussion before it happens.
- **Conflict:** what happens when git can't auto-merge and needs a human decision.
- **Stash:** a temporary, short-term holding spot for uncommitted changes.
- **Revert:** a new commit that undoes an earlier one. It's safe on shared branches.
- **Reset:** moves your branch pointer backward, rewriting local history. It's only safe before pushing.
- **HEAD:** shorthand for "the commit you're currently on."
- **Reflog:** your local log of every place `HEAD` has been; how you find a commit you thought was lost.
- **Worktree:** an extra working folder for the same repo, on a different branch.
- **Submodule:** another repo embedded in yours, pinned to one specific commit.
- **Hook:** a script git runs at a set moment, such as `pre-commit` before each commit.
- **Lease:** the check in `--force-with-lease`: push only if the remote branch is what you last fetched.
- **Shallow clone:** a clone with only recent history (`--depth`).

---

## When to Ask for Help

- Before force-pushing, or anything that says "cannot be undone."
- During a conflict, they're normal, not a sign you did something wrong.
- If you're unsure what a command does: `git <command> --help`, or just ask.
- If you think you've lost committed work, it's almost never actually gone. Git keeps old commits around (the reflog) even after a branch is deleted or reset; ask for help recovering it rather than trying more commands blind.

**More:** [README.md](README.md) for the lab menu, or the official docs at <https://git-scm.com/doc>.
