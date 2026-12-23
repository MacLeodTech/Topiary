---
marp: true
theme: default
paginate: true
size: 16:9
html: true
style: |
  @import url('assets/themes/cheat-sheet.css');
footer: '[&larr; Hub](index.md) &nbsp;|&nbsp; Git Fundamentals | Cheat Sheet'
---

<!-- _class: lead -->
<!-- _paginate: false -->
<!-- _footer: "[&larr; Hub](index.md)" -->

# Cheat Sheet

## Every command from Labs 1-8, in one place

Keep this open in a split pane or another tab while you work. You don't
need to memorize any of it.

<p class="nav">Full detail: <code>~/lab/cheat-sheet.md</code> in your terminal.</p>

---

## Get the repo

```sh
git clone <repository-url>   # full copy, once per repo
cd <repo-name>
git pull                     # get the latest from the remote
```

`clone` downloads every commit and branch, not just the current snapshot.
`pull` is `fetch` plus a merge or rebase: run it whenever you start work.

**New machine, once:** `git config --global user.name "..."`, `user.email`,
`init.defaultBranch main`. **New repo:** `git init`, `git remote add origin <url>`.

---

## Branch, review, commit, push

```sh
git switch -c <branch-name>     # create + switch, one step

git status                      # what changed?
git diff                        # exact line-by-line changes, unstaged

git add <filename>              # stage one file
git add .                       # stage everything changed
git commit -m "message"         # save a snapshot of what's staged
git cat-file -p HEAD            # look inside a commit: tree, parent, author

git push -u origin <branch-name>   # first push from this branch
git push                           # every push after that
```

Then open a pull request in Forgejo into `main`.

---

## Branching & navigation

```sh
git branch                        # list local branches
git branch -a                     # list remote branches too
git switch <branch-name>          # switch to an existing branch
git branch -d <branch-name>       # delete a merged branch
git branch -D <branch-name>       # delete a branch, even unmerged
git log --oneline                 # history, one line per commit
git log --oneline --graph --all   # same, with a branch/merge graph
```

---

## Reviewing & undoing before you commit

```sh
git restore <filename>            # discard uncommitted changes to a file
git restore .                     # discard ALL uncommitted changes
git restore --staged <filename>   # unstage a file, keep the edit
git add -p <filename>             # stage only some hunks of a file
git rm --cached <filename>        # stop tracking a file, keep it on disk
git ls-files <filename>           # is it tracked? (prints it if so)
```

`restore` only touches uncommitted work, and it's destructive with no
confirmation prompt: double-check with `status`/`diff` first.

---

## Stashing

```sh
git stash          # set aside uncommitted changes
git stash list      # see everything you've stashed
git stash pop       # restore the most recent stash, remove from stack
git stash apply     # restore the most recent stash, keep on stack
```

> A short-term clipboard, not storage: commit the work if you're not
> coming back to it soon.

---

## Undoing committed changes

**Not pushed yet: safe to rewrite history**

```sh
git reset --soft HEAD~1               # undo last commit, keep staged
git reset --hard HEAD~1               # undo last commit, discard it
git commit --amend -m "New message"   # fix the last commit's message
```

**Already pushed: never rewrite history**

```sh
git revert <commit-hash>
```

`revert` creates a *new* commit undoing an earlier one, safe on shared branches.

---

## Combining branches

```sh
git merge <branch>        # fast-forward, or a merge commit if both moved
git rebase <branch>       # replay MY commits on top: new hashes, straight line
git cherry-pick <commit>  # copy one commit here
git fetch                 # download only
git pull --rebase         # fetch, then replay mine on top of the server's
git pull --no-rebase      # fetch, then merge
```

Rebase your own unpushed work. Merge anything shared.

---

## Lost it? Tidy it? Share it

```sh
git reflog                        # every place HEAD has been
git switch -c rescued HEAD@{1}    # bring a lost commit back
git rebase -i <base>              # pick reword squash fixup drop edit
git commit --fixup <hash>         # then: git rebase -i --autosquash <base>
git reset --hard ORIG_HEAD        # undo a rebase
git push --force-with-lease       # safe push after a rewrite
```

Rewrite only commits nobody else has. The lease refuses if a teammate pushed first.

---

## Team toolkit

```sh
git config --global alias.lg "log --oneline --graph"
git worktree add ../hotfix main       # second checkout
git submodule add <url> <path>        # repo inside a repo
git submodule update --init           # empty folder? run this
git clone --recurse-submodules <url>
git config core.hooksPath .githooks   # shared hooks
git clone --depth 1 <url>             # shallow clone
git sparse-checkout set <folder>      # only some folders
git clean -n                          # preview, then -fd
```

---

## Merge conflicts

```text
<<<<<<< HEAD
your current branch's version
=======
the incoming branch's version
>>>>>>> other-branch
```

Resolve by hand, delete the markers, then:

```sh
git add <filename>
git commit
```

To bail out entirely: `git merge --abort`

---

## Investigating history

<div class="two-column small">

```sh
git bisect start / bad / good / run
git tag v1.0 [<commit>]
git switch --detach v1.0
git log --oneline --graph --all
git log --author=<name> --since=<date>
git show <commit-hash>
git blame <filename>
git log -p <filename>
git log -S"<text>"
gitleaks git -v .
git diff <branch-1>..<branch-2>
```

- `--author`/`--since`: filter by who and when
- `show`: exactly what one commit changed
- `blame`: who last touched each line
- `-S`: commits that added or removed text
- `gitleaks`: scan all commits for secrets
- `diff a..b`: everything that differs
- `bisect`: binary-search for the breaking commit
- `tag`: a label that never moves
- `--detach`: look at an old commit

</div>

---

## Common scenarios

**"I forgot to add a file to my last commit"**
```sh
git add <filename>
git commit --amend --no-edit
```

**"push rejected... remote contains work"**
`git fetch`, then `git pull --rebase` (or `--no-rebase`), then push again.

**"detached HEAD state"**
`git switch main` gets you back. Made commits? `git switch -c <name>` first.

**"I lost a commit"**: `git reflog`, then `git switch -c rescued <hash>`.
**"push rejected after a rebase"**: `git push --force-with-lease`.
**"my submodule folder is empty"**: `git submodule update --init`.

---

## Glossary

<div class="two-column small">

- **Repo:** files + full history (the hidden `.git` folder).
- **Commit:** a saved snapshot, with a message.
- **Branch:** an independent line of work.
- **Remote:** the shared Forgejo copy: usually `origin`.
- **Stage:** what goes into the next commit.
- **Merge:** combine branches: fast-forward or a merge commit.
- **Rebase:** replay commits on a new base (new hashes).
- **PR:** a proposal to merge, reviewed first.
- **Conflict:** git can't auto-merge; needs a human decision.
- **Revert:** a new commit undoing an earlier one: safe.
- **Reset:** moves your branch pointer back: only safe pre-push.
- **HEAD:** the commit you're currently on.
- **Reflog:** local log of where HEAD has been.
- **Worktree:** a second checkout of the repo.
- **Submodule:** a repo pinned inside a repo.
- **Hook:** a script git runs, e.g. before a commit.
- **Lease:** push only if the server is as you last saw it.
- **Shallow:** a clone with limited history.

</div>

---

<!-- _class: lead -->
<!-- _paginate: false -->
<!-- _footer: "[&larr; Hub](index.md)" -->

# When to ask for help

- Before force-pushing, or anything that says "cannot be undone."
- During a conflict: normal, not a sign you did something wrong.
- Unsure what a command does: `git <command> --help`, or just ask.
- Think you lost committed work? It's almost never gone: the reflog
  keeps it. Ask for help recovering it rather than guessing.

<p class="nav"><a href="index.md">&larr; Back to hub</a> &middot; <a href="labs.md">&larr; Lab overview</a> &middot; <a href="presentation.md">&larr; Deck</a></p>
