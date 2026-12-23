# Lab 1: The Core Workflow

**Goal:** by the end of this lab you will have cloned a repo, made and committed a change on a branch, pushed it, opened a pull request and tidied up afterwards. You'll also have fixed the mistake everyone makes once: committing on `main`.

**Skills you build:** clone · branch · read your own diff · stage and commit · see what a commit contains · push with upstream · clean up after a merge · set git up on your own machine

**Level:** L1 (worked steps with predictions). Steps 7 to 9 are L2: goals with hints instead of a script.

**Time:** about 30 minutes (an estimate until the class dry run).

> **Starting here?** Lab 1 starts from nothing, so there is nothing to prepare. Do the warm-up and begin at step 1.

> **Fast lane.** Use git every day? Skip the steps: clone the sample repo, make a branch with your name on it, add yourself to `roster/team.yaml`, commit, push and open a pull request. When `dojo sensei check` shows *Cloned Around* through *Pull Request Pending* as earned, jump to [step 9](#9-break-fix-you-committed-on-main).

> **Short on time?** Steps 1 to 8 are the whole everyday workflow, so do those, then step 9 if you can. Leave *Inside a commit*, *Your own machine* and the bonus for later: none of them is needed for Lab 2.

> **Two-minute quiz first.** Run `dojo quiz pre` and answer ten questions. Guess freely: it is not graded, nobody is ranked, and "I don't know yet" is the point. You take the same quiz again at the end of Lab 6 and see what changed. Your score on it never counts, but taking it does: it is one of the steps the certificate needs.

---

## Warm-up

No notes, no lookup. Say it out loud or type it in the chat.

1. How do you keep versions of a document today (a report, a script, a spreadsheet)?
2. What goes wrong with that when two people edit it?

<!-- dojo-reveal: What this is about -->

Most answers are file copies (`report-final-v2-REAL.docx`) or "ask me for the latest". It works until two people edit at once, or until you need to know what changed and why. Git keeps every version, who made it and why, and lets two people work apart and combine later. This lab is the loop that does that.

<!-- /dojo-reveal -->

---

## Warm-up: meet Sensei

Sensei is the helper in your terminal. It answers from this workshop's own notes, so it is quick. Try each of these once now, so you know what is there when you get stuck. Open the terminal and run:

```bash
dojo sensei topics
dojo sensei ask "what is a branch"
dojo sensei explain git rebase -i HEAD~3
dojo sensei hint
```

1. **Predict first:** for the third command, what do you expect to see? A description, an output, or a change to your repo?
2. Which command above could change your files? (None. Sensei only reads and answers.)
3. A command fails with a red error you don't understand. Which Sensei command do you reach for first? (`dojo sensei why`, then paste the error.)

<!-- dojo-reveal: What each one is for -->

| You want | Run |
|---|---|
| What can I ask? | `dojo sensei topics` |
| How do I do X? | `dojo sensei ask "how do I ..."` |
| What does this command do, and how do I undo it? | `dojo sensei explain <command>` |
| What does this error mean? | `dojo sensei why` |
| A nudge on the step I'm on | `dojo sensei hint` (run it again for a bigger one) |
| Nothing helped | `dojo sensei hand "what I tried"` |

`explain` describes the command from a table; it does not run it. If a question or command isn't covered, Sensei says so and the facilitator sees what was missed.

<!-- /dojo-reveal -->

---

## The idea: four places your work lives

```text
 working tree  --add-->  staging area  --commit-->  local repository  --push-->  Forgejo
 (your files)            (next commit)               (your commits)               (the shared server)
      ^                                                    ^                          |
      |                                                    +-----clone / pull---------+
```

Everything in this lab moves your work one box to the right. Keep asking the same question about every command: **which of these places does it change?** Labs 2, 3 and 5 come back to it.

---

## In this lab

| Command | What it does |
|---|---|
| `git clone <url>` | Copy a remote repo, with its whole history, to your machine |
| `git switch -c <name>` | Create a branch and switch to it |
| `git status` | Show which files are modified, staged or untracked |
| `git diff` | Show the exact lines you changed |
| `git add <file>` | Stage a change for the next commit |
| `git commit -m "msg"` | Save the staged changes as a commit |
| `git log -1` | Show your latest commit |
| `git cat-file -p HEAD` | Show what a commit is made of: snapshot, parent, author, message |
| `git push -u origin <branch>` | Upload the branch and remember its remote |
| `git pull` | Bring the remote's new commits into your branch |
| `git fetch --prune` | Forget remote-tracking branches deleted on the server |
| `git branch -d <name>` | Delete a merged local branch |
| `git config`, `git init`, `git remote -v` | Set up git, start a repo, see where `origin` points (the last section) |

Later labs say "your turn" and leave more and more of the command to you. The [cheat sheet](cheat-sheet.md) maps every command in the course to the lab that teaches it.

---

## Stage: Get up to date

### 1. Clone the sample repo

`git clone` downloads the whole repository (every commit, every branch) to your machine. You get a full local copy.

```text
git clone <url>
```

**Your turn:** before you run it, predict: what will be on disk afterwards, and will `git log` work with the network off?

```sh
mkdir -p ~/lab && cd ~/lab
git clone http://git-server:3000/training/sample-training-repo.git
cd sample-training-repo
```

<!-- dojo-reveal: What you should see -->

A new `sample-training-repo` folder with the project files and a hidden `.git` folder holding the full history. `git log` works offline from now on.

<!-- /dojo-reveal -->

### 2. Create a branch

A branch is a new label pointing at the same commit as `main`, and `git switch -c` creates it and moves you onto it. Anything you commit now happens on your branch, not `main`, so you can't break what anyone else is working on.

```text
git switch -c <name>
```

**Your turn:** create your branch, replacing `yourname` with your name. Predict: which branch will `git status` report afterwards?

```sh
git switch -c add-yourname
```

<!-- dojo-reveal: What you should see -->

Git says it switched to a new branch `add-yourname`, and `git status` reports "On branch add-yourname".

<!-- /dojo-reveal -->

---

## Stage: Make the change

### 3. Edit the roster

Open `roster/team.yaml` and add yourself at the bottom, using the same indentation as the entries above:

```yaml
- name: Your Name
  role: Your Role
```

Open it in VS Code from the explorer on the left, or in the terminal workspace with `e roster/team.yaml` (`Ctrl+S` saves, `Ctrl+Q` quits). Save the file, then check it:

```sh
batcat roster/team.yaml
```

<!-- dojo-reveal: Other ways to edit -->

- **nano:** `nano roster/team.yaml`, add your entry, `Ctrl+O` then `Enter` to save, `Ctrl+X` to exit.
- **Append from the terminal:** `cat >> roster/team.yaml <<'EOF'` followed by your two lines and a final `EOF` line. `>>` appends; a single `>` would overwrite the file.

All three give the same result.

<!-- /dojo-reveal -->

---

## Stage: See what changed

### 4. Review your change

Two commands let you look at your work before it becomes history. `git status` shows *which* files changed, and `git diff` shows *exactly what* changed, line by line. Read the diff before every commit. It catches typos and accidental edits early.

```text
git status
git diff
```

**Your turn:** before you run them, predict which files `git status` will list and which lines `git diff` will mark with `+`.

```sh
git status
git diff
```

<!-- dojo-reveal: What you should see -->

`roster/team.yaml` is listed as modified, and nothing else. `git diff` shows your new entry as added lines.

<!-- /dojo-reveal -->

---

## Stage: Record it

### 5. Stage and commit

Committing is two steps. `git add` moves your change into the **staging area**, a holding pen for exactly what goes in the next commit. `git commit` saves a permanent snapshot of what is staged, with a message.

```text
git add <file>
git commit -m "message"
```

**Your turn:** first stage the file, then run `git status` again. Predict what the headline is now, and how it differs from step 4.

```sh
git add roster/team.yaml
git status
```

<!-- dojo-reveal: What you should see -->

The file is now listed under **"Changes to be committed"**. In step 4 it was "Changes not staged for commit". It's in the draft of your next commit, but not yet history.

<!-- /dojo-reveal -->

**Decide:** two messages for the same change.

- **A:** `Update team.yaml`
- **B:** `Add Your Name to team roster`

Which would you rather find in `git log` in six months, and why? Then write your own message for your change and commit it.

```sh
git commit -m "your message here"
git log -1
```

<!-- dojo-reveal: Compare the two -->

B. It says *what* changed and *whose* it is, so a reader never has to open the diff. A says only that something changed in a file, which is true of every commit that touches it. A good message says what, and why if it isn't obvious. Any non-empty message earns the milestone, so make it a good one.

<!-- /dojo-reveal -->

### Inside a commit

A commit is more than a diff. Before you look: **predict** which pieces of information git stored when you ran `git commit`.

```sh
git cat-file -p HEAD
```

<!-- dojo-reveal: What you should see -->

```text
tree 9f3c2a...
parent 4a1b7e...
author Your Name <you@example.com> 1768000000 +0000
committer Your Name <you@example.com> 1768000000 +0000

Add Your Name to team roster
```

- **`tree`**: the snapshot. A commit stores the whole project as it was, not just your change.
- **`parent`**: the commit before it. Following parents is how `git log` walks history, and a merge has two (Lab 6).
- **`author` and `committer`**, with a timestamp, and your **message**.

The hash you see in `git log` is computed from all of this. Change any part (the message, the content, the parent) and you get a different hash. That is why `commit --amend` (Lab 2) and `rebase` (Lab 6) *make new commits* instead of editing old ones.

<!-- /dojo-reveal -->

### Check question

After `git commit`, where does your commit exist?

- A. Only on your machine
- B. On Forgejo, because that's where the repo lives
- C. On both your machine and Forgejo
- D. Nowhere yet, it's only staged

**Pair up.** Pick one, then spend a minute comparing with a neighbour (or say it aloud in the chat). If you differ, defend your pick in one sentence before you open the answer.

<!-- dojo-reveal: Answer -->

**A.** The commit is in your local repository. Nothing has been sent anywhere. B and C treat a commit as "save to the server": that's what `git push` does. D mixes up `add` (stage) with `commit` (record).

<!-- /dojo-reveal -->

---

## Stage: Share it

### 6. Push

Everything so far has been local: nobody else can see your branch or your commit. `git push` sends them to the shared server.

```text
git push -u origin <branch>
```

**Your turn:** run a plain `git push` first. Predict: will it succeed? Read the message and work out why.

```sh
git push
```

<!-- dojo-reveal: What you should see -->

Git refuses, because there is no remote branch yet, and the error prints the fix.

<!-- /dojo-reveal -->

**Investigate:** the fix mentions an *upstream*. What does `-u` record, and what will a plain `git push` do next time?

<!-- dojo-reveal: Answer -->

`-u` records "this local branch pairs with `origin/add-yourname`". After that, plain `git push` and `git pull` on this branch need no arguments. `origin` is the name git gave the server you cloned from.

<!-- /dojo-reveal -->

Now push with the fix it suggests:

```sh
git push -u origin add-yourname
```

### 7. Open a pull request

**Goal:** get your branch into `main` through a pull request. **Done when:** Sensei merges it (a few seconds after you open it) and your PR shows as merged.

<!-- dojo-reveal: Hint 1: where -->

Forgejo usually shows a banner on the repo page offering to open a pull request for a recently pushed branch.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: how -->

On the workshop landing page click **Open Forgejo** (it opens already signed in as you), open your repo, then **New pull request**.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the settings -->

Base `main`, compare `add-yourname`, give it a title, **Create pull request**. Sensei checks your roster entry follows the format and merges it. If something is off it leaves a comment and flags your facilitator.

<!-- /dojo-reveal -->

### 8. Clean up after the merge

**Goal:** get your clone matching the server again and delete the branch that has done its job. **Done when:** you're on `main` with your change in it, `git branch` lists only `main`, and `git branch -a` no longer shows `origin/add-yourname`.

<!-- dojo-reveal: Hint 1: a nudge -->

Three things to tidy: which branch you're on, the remote-tracking name `origin/add-yourname`, and the local `add-yourname`.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the commands -->

`git switch`, `git pull`, `git fetch --prune`, `git branch -d`.

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact commands -->

```sh
git switch main
git pull
git fetch --prune
git branch -d add-yourname
git branch
```

If `-d` refuses even though the PR shows merged, the merge was a *squash*: `main` got a brand-new commit, so git can't see your branch's commits in it. The change is merged, so `git branch -D add-yourname` is fine here.

<!-- /dojo-reveal -->

**Modify:** the loop you just did, once more on something that already exists. Make a new branch, change your *own role* in `roster/team.yaml` (edit the line, don't add one), predict what `git diff` marks with `-` and `+`, and commit it. You don't have to push it. Then go back to `main` and delete the practice branch (`git switch main`, then `git branch -D <name>`; `-d` would refuse, as nothing merged it).

<!-- dojo-reveal: Why the diff looks like that -->

Git compares lines, so a changed line appears as a `-` (the old role) next to a `+` (the new one). There is no "edited" marker: an edit is a delete plus an add.

<!-- /dojo-reveal -->

Make `git fetch --prune` a habit at the start of every work session. It keeps your local list of branches matching the server.

---

## 9. Break-fix: you committed on `main`

Sooner or later everyone forgets step 2, edits, commits, and only then notices the prompt says `main`. Nothing is lost, but you should know the fix before it happens for real. Make the mistake on purpose. You're on `main` and up to date from step 8:

```sh
git status
echo "# Notes from the workshop" > notes.md
git add notes.md
git commit -m "Add workshop notes"
git log --oneline -2
```

**Goal:** move that commit onto a branch called `notes-yourname`, and put `main` back exactly where the server has it. Nothing may be lost. **Done when:** `git log main` no longer has "Add workshop notes", `git log notes-yourname` does, and `git status` is clean.

Work it like a debugging problem: **reproduce** (look at the graph), **read** (where is `main`, and where is `origin/main`?), **guess** what would fix it, **try** it, **verify** against the "done when".

```sh
git log --oneline --graph --decorate -3
```

<!-- dojo-reveal: Hint 1: a nudge -->

A branch is just a label on a commit. Your commit exists on its own. What if it had a second label?

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the plan -->

Add the new label first, so the commit is safe whatever happens next. Then move `main` back to `origin/main` (`git fetch` first, so your idea of the server is current).

<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact commands -->

```sh
git branch notes-yourname
git fetch
git reset --hard origin/main
git switch notes-yourname
git log --oneline -2
```

`git branch <name>` creates the label without switching to it. `reset --hard origin/main` moves `main` to the server's commit and makes your files match, so `notes.md` disappears from `main`. The label goes in **before** the destructive command, not after. Resetting to `origin/main` beats `HEAD~1`: it needs no counting, and a wrong number with `--hard` silently throws away work. (`git branch -f main origin/main` also moves `main`, without needing to switch away.)

<!-- /dojo-reveal -->

If your class has achievements on, **Living Dangerously** and **Wrong Branch, Right Fix** are waiting here.

### Check question

You made the same mistake, but you had already pushed `main` to the server. You want the commit gone. What do you do?

- A. `git reset --hard origin/main`
- B. `git reset --hard HEAD~1`, then `git push --force`
- C. `git revert <commit>`
- D. Delete your clone and clone again

<!-- dojo-reveal: Answer -->

**C.** The question is never "is it committed" but **"has anyone else got it?"** Once it's pushed, others may have pulled it. `revert` adds a new commit that undoes it, so history only moves forward. A: after a push, `origin/main` *is* that commit, so you reset to the mistake. B: rewrites shared history, and protected branches refuse the force-push anyway. D: the server still has the commit. [Lab 5](lab5.md) covers `revert`.

<!-- /dojo-reveal -->

Clean up the exercise:

```sh
git switch main
git branch -D notes-yourname
git branch
```

`-d` would refuse here, because your commit was never merged into `main`. That's the point of the exercise, and you're sure you don't need it.

---

## Troubleshooting

| You see | Cause / fix |
|---|---|
| `fatal: The current branch add-yourname has no upstream branch.` | Never pushed this branch. Run the command git prints: `git push -u origin add-yourname`. |
| `fatal: not a git repository (or any of the parent directories)` | You're not inside the clone. `cd ~/lab/sample-training-repo`. |
| `nothing to commit, working tree clean` | The edit isn't saved, or you're on the wrong clone. Save the file and run `git status`. |
| `error: The branch 'add-yourname' is not fully merged.` | `git branch -d` is protecting a commit that isn't in your current branch. If the PR was squash-merged, `-D` is fine. If not, check before forcing. |
| `Your branch is ahead of 'origin/main' by 1 commit.` | You committed on `main`. See step 9. |

---

## Exit

Write three lines, in the chat or on paper:

1. Something I predicted wrongly today was…
2. If a push fails next time, the first thing I'll check is…
3. I'd use this loop at work for…

<!-- dojo-reveal: Say it in your own words (check yourself) -->

- **At `git commit`:** a commit was added to your *local* branch. Only your machine changed.
- **At `git push`:** the server received the branch and commit, so others can see them and open a pull request.
- **`git fetch --prune`** removed your record of `origin/add-yourname` once the server's copy was deleted.
- **`git branch -d` refuses unmerged branches** so you can't throw away commits that exist nowhere else. `-D` overrides it when you mean it.
- **A commit on the wrong branch is never lost**, because a branch is only a label. The destructive command in the rescue is `reset --hard`, which is why the label goes in first.

<!-- /dojo-reveal -->

> **If you ever lose track of a commit,** it is almost certainly still there. `git reflog` lists every commit `HEAD` has pointed at recently, including ones no branch points to, and `git switch -c rescue <hash>` brings one back. [Lab 5](lab5.md) comes back to this.

**Next:** [lab2.md](lab2.md): reviewing and undoing changes before you commit.

---

## Your own machine: config, init and remotes

Everything so far worked because the lab set git up for you. On your own laptop you do it once. First look at what your lab account has:

```sh
git config --global --list
```

**Predict:** what are the three or four settings you must have before you can make a commit? Then compare.

<!-- dojo-reveal: What you should see -->

`user.name` and `user.email` (stamped on every commit, as the `author` line above), plus here a `credential.helper` that supplies your token. On a fresh machine, set the first two yourself, and name your default branch:

```sh
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
```

Without them, `git commit` stops with `Please tell me who you are`.

<!-- /dojo-reveal -->

You have only ever *cloned* a repo. To start one from nothing, and to see what `origin` really is:

```sh
mkdir ~/lab/scratch && cd ~/lab/scratch
git init
git status
git remote -v
```

**Predict:** what does `git remote -v` print in a brand new repo? Now connect it, then compare with your real clone:

```sh
git remote add origin http://git-server:3000/training/sample-training-repo.git
git remote -v
cd ~/lab/sample-training-repo
git remote -v
```

<!-- dojo-reveal: What you should see -->

In the new repo, nothing, since it has no remotes. After `git remote add`, `origin` points at the URL you gave. Your clone shows the same: **`origin` is only a name** for a URL, and `git clone` created it for you. `git init` makes an empty repo (a hidden `.git` folder); `git clone` is `init` plus `remote add` plus a download.

<!-- /dojo-reveal -->

Tidy up: `rm -rf ~/lab/scratch`.

---

## Bonus: how did git push without a password?

<!-- dojo-reveal: Look at your credentials -->

Your terminal came with a Forgejo **access token** for your account, saved in `~/.git-credentials`; git's `store` helper (set in `~/.gitconfig`) sends it with every push.

```sh
ls -l ~/.git-credentials
```

```text
-rw------- 1 studentXX studentXX 74 ... /home/studentXX/.git-credentials
```

`-rw-------` (mode `0600`) means only you can read it. Anyone with the token can push as you, so it must not be readable by other accounts on this machine. It is also narrow: it works on repositories and pull requests, but can't change your account settings or sign in to the Forgejo web page.

<!-- /dojo-reveal -->

---

## Challenge c1 (bonus)

Only when your class has achievements on (you see a score on your landing page). A challenge is a goal with no steps, in
a repo of your own, for extra points. Start it in the terminal:

```sh
dojo challenge start c1
cd ~/lab/challenge-repo
```

That makes your own repo `$USER/challenge-repo`, clones it to `~/lab/challenge-repo` and shows your brief. The brief is
saved as `~/challenge-c1.md` with your own names filled in; read it again any time with `glow ~/challenge-c1.md`. When you think
it's done:

```sh
dojo check c1
```

A wrong answer costs nothing. `dojo check hint c1` gives a hint for part of the points (hints already used stay used).

**Start over.** `dojo challenge reset c1` deletes `~/lab/challenge-repo` (including any uncommitted work),
builds a fresh copy and clones it, as often as you like. Use it if the repo is in a mess, or if you fixed it a way the
check can't recognise.

## The Hotfix

Production has a typo: your own role, on the `name: <you>` entry of `roster/team.yaml`, is misspelled. Nobody should
edit `main` directly, so this has to go out the way real fixes do: on a branch, through a pull request.

**End result (what the check looks for)**

- Work in your own repo `<you>/challenge-repo`.
- Open a pull request into `main` from a branch of your choice (`hotfix-<you>` is the suggested name; any branch other than `main` passes).
- The pull request changes only `roster/team.yaml`, and its title contains the word `hotfix`.
- Nothing is pushed straight to `main`. Only the process is checked, not the text of your fix.
