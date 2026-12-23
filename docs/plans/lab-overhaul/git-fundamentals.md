# git-fundamentals: lab design sheets

Step 3 of [LAB-OVERHAUL-PLAN.md](../LAB-OVERHAUL-PLAN.md). One sheet per lab. **Nothing is rewritten until these are
agreed**: the lab text, bots, milestones and `lab-prep` are all written from this page.

Pattern, levels and block names are from the [Lab design contract](../../authoring.md#lab-design-contract). Stage labels:
*Get up to date, Make the change, See what changed, Record it, Share it*, plus *Undo safely* in labs 2 and 5.

## Read this first: decisions I need from you

| # | Question | My pick |
|---|---|---|
| Q1 | **Lab 1 is long** (9 steps plus two challenges). With quality first (LO-D2), split the wrong-branch drill (step 9) into its own lab, or keep it in lab 1 as break-fix? | Keep it in lab 1 as the break-fix; let timing (step 7) decide a split. |
| Q2 | **Lab 4 as a detective case** needs a story. Ok to give the history repo a "case file" opener (an incident ticket: "a bad timeout shipped and a key leaked, find out how")? It changes `lab-history` only by adding a ticket file, no commit changes. | Yes. |
| Q3 | **Lab 5 productive-failure opener** means students start a conflict with no explanation. Fallback if they stall: tier-1 hint at 5 minutes. Ok? | Yes. |
| Q4 | **Milestones.** Faded steps change *how* students get there, not what we detect. I plan no new milestones, only widening matches (e.g. `git switch` as well as `git checkout`). Ok? | Yes. |
| Q5 | **Lab 3's `git checkout` for branches** → teach `git switch`? Lab 1 uses `checkout -b`, lab 5 uses `switch`. The inconsistency is today's, not deliberate. | Teach `switch` and `switch -c` throughout; note `checkout` once in lab 1 as the older spelling. Milestones already match both. |

## Skills ledger

Fading follows skills. L1 = worked, L2 = last step of the stage is a goal, L3 = goal only.

| Skill | First seen | Lab 1 | Lab 2 | Lab 3 | Lab 4 | Lab 5 |
|---|---|---|---|---|---|---|
| Clone, branch, edit, status/diff | 1 | L1 | | L2 | | L3 |
| Stage and commit | 1 | L1 | | L2 | | L3 |
| Push with upstream, open PR | 1 | L1 | | | | |
| Clean up (prune, branch delete) | 1 | L1 | | L2 | | L3 |
| Wrong-branch rescue | 1 | L2 (break-fix) | | | | recalled in the undo decision |
| Three places / what each command moves | 2 | introduced in lab 1 idea | L1 | L2 | | recalled |
| Discard (`restore`), unstage (`restore --staged`) | 2 | | L1 | L3 (cleanup) | | recalled |
| `.gitignore` | 2 | | L2 | | | L3 (challenge) |
| Stash / pop / apply | 3 | | | L1, then L2 | | |
| Read history (log, show, blame, `-p`) | 4 | | | | L1 | |
| Search history (`-S`, gitleaks) | 4 | | | | L1, then L3 | |
| Compare branches (`a..b`) | 4 | | | | L2 | L3 |
| Merge, resolve conflict | 5 | | | | | L1 (after failing first) |
| Reset (soft/hard), revert | 5 | seen in step 9 | | | | L2 |

Four places, one question: **"which of these does this command change?"** (working tree, staging area, local
repository, Forgejo). Drawn once in lab 1, redrawn with the new arrows added in labs 2, 3 and 5.

---

# Lab 1: The core workflow

**Goal.** Run the loop you'll use daily: clone, branch, change, commit, push, pull request, clean up.
**Skills (6).** clone · branch · read your own diff · stage and commit · push with upstream · clean up after a merge.
**Level.** L1; break-fix (old step 9) at L2.
**Cuts.** The `nano` / `cat >>` / VS Code option block shrinks to one recommended path plus one collapsed "other ways"
reveal. The `~/.git-credentials` tour moves out of step 6 into a bonus reveal. The `git reflog` aside moves to lab 5.

## Header, fast lane, warm-up

- **Fast lane.** "Use git every day? Do this without the steps: clone the repo, make a branch named for you, add
  yourself to `roster/team.yaml`, commit, push and open a PR. When `dojo sensei check` shows *Cloned Around* through
  *PR opened*, jump to the wrong-branch drill." (Milestones `l1-clone`..`l1-pr`.)
- **Warm-up (no previous lab).** "Before we start, on paper or in the chat: how do you keep versions of a document
  today? What goes wrong with that?" No reveal; the facilitator collects three answers. It sets up *why branches and
  commits*. Skip if the room is entirely developers (facilitator's call, noted in FACILITATOR.md).

## The idea (one diagram)

Four places: working tree → staging area → local repository → Forgejo, with arrows labelled `add`, `commit`, `push`,
and back with `clone`/`pull`. Caption: "Everything in this lab moves work one box to the right." Nothing else.

## Stages and steps

| Stage | Steps | Notes |
|---|---|---|
| Get up to date | 1 Clone, 2 Branch | |
| Make the change | 3 Edit the roster | one recommended path |
| See what changed | 4 Review | predict |
| Record it | 5 Stage and commit | decide, check question |
| Share it | 6 Push, 7 Pull request, 8 Clean up | predict (push fails), investigate |
| (break-fix) | 9 Wrong branch | L2 |

## Predictions (each with its answer)

| Step | Prompt | Answer (reveal) |
|---|---|---|
| 1 | "Will `git log` work with the network off? What is on disk afterwards?" | Yes: clone copies all history. A `sample-training-repo` folder with files and `.git`. |
| 4 | "Before `git diff`: which file, which lines marked `+`?" | `roster/team.yaml` only; your two lines with `+`. |
| 4b | Run `git status` right after editing, then after `git add`. "Predict the headline each time." | "Changes not staged for commit" → "Changes to be committed". *(New; replaces the old check-yourself.)* |
| 6 | "Plain `git push` on a new branch: succeed?" | No: no upstream branch; the error prints the fix. |

## Investigate

After the failed push: "The error mentions *upstream*. What does `-u` record, and what would plain `git push` do next
time?" Answer: remembers `origin/add-yourname` as this branch's partner, so later `git push` / `git pull` need no
arguments.

## Decide

**Commit messages.** After staging, show two messages for the same change:

- A: `Update team.yaml`
- B: `Add <name> to team roster`

"Which would you rather find in `git log` in six months, and why? Write your own message for the change you made."
Reveal: B says *what* and *whose*; A forces a reader to open the diff. Students then commit with their own message
(any non-empty message passes `l1-commit`).

## Check question (after step 5)

*After `git commit`, where does your commit exist?*

- A. Only on your machine ✔ (local repository; nothing has been pushed)
- B. On Forgejo, because Forgejo is where the repo lives. ✘ Misconception: commit = save to the server.
- C. On Forgejo and your machine. ✘ Same, plus "git syncs automatically".
- D. Nowhere yet, it's just staged. ✘ Confuses `add` with `commit`.

## Modify

Step 8 asks for a different change than the one before: after the PR merges, **edit your own entry** (change your role)
on a new branch. Not required for milestones, offered in the bonus.

## Hints (tiers 1 → 3)

Used for steps 7 and 8 only (L1 elsewhere):

- *Open the PR.* (1) "Forgejo shows a banner for recently pushed branches." (2) "Open Forgejo from the landing page,
  then **New pull request**." (3) Screenshot-free steps: base `main`, compare `add-yourname`, title, **Create**.
- *Tidy up.* (1) "Three things to tidy: the checked-out branch, the remote-tracking name, the local branch." (2)
  "`switch`, `pull`, `fetch --prune`, `branch -d`." (3) the four commands, in order.

## Break-fix: committed on `main`

Replaces the fully scripted step 9. Setup (same as today, one command): "You're on `main`. Add `notes.md` and commit
it." Then the brief: **"Move that commit onto a branch called `notes-<you>` and put `main` back where the server has
it. Nothing may be lost."** Success: `git log main` has no "Add workshop notes", `git log notes-<you>` has it,
`git status` is clean.

- Debugging routine, as a short list: reproduce (`git log --oneline --graph --decorate`), read (where is `main` vs
  `origin/main`?), hypothesise, test, verify.
- Hint 1: "A branch is a label on a commit. You can put a second label on the same commit." Hint 2: "Label first, then
  move `main` back with `reset`." Hint 3: the three commands (`git branch notes-you`, `git fetch`, `git reset --hard
  origin/main`) and why the label goes first.
- Milestone `l1-rescue` (`reset --hard` on `main`) is unchanged. Alternate valid route: `git switch -c notes-you` then
  `git branch -f main origin/main`. The milestone doesn't match that path, so I will widen it to also accept
  `git branch -f main`.
- "Pushed already? Then stop" paragraph stays, as a **check question** (below), not prose.

## Second check question (end of break-fix)

*You committed on `main` and already pushed it. You want it gone. What do you do?*

- A. `git reset --hard origin/main`. ✘ The server already has it; origin/main is now that commit. Misconception: reset reaches the server.
- B. `git reset --hard HEAD~1` then `git push --force`. ✘ Rewrites shared history; protected branches refuse it.
- C. `git revert <commit>` ✔
- D. Delete your clone and clone again. ✘ The server still has the commit.

## Troubleshooting table (kept, extended)

Keep existing rows; add: `fatal: not a git repository` (wrong folder → `cd ~/…`), `Your branch is ahead of 'origin/main'`
(you committed on main, see break-fix), `nothing to commit, working tree clean` after an edit (file not saved).

## Exit (replaces Checkpoint)

1. Something I predicted wrongly today was…
2. If a push fails next time, the first thing I'll check is…
3. I'd use this loop at work for…

Old Checkpoint questions become the lab-end reveal "Say it in your own words".

## Bonus

Challenge **c1 (The Hotfix)**, unchanged, plus the credentials reveal.

## Touches

`lab1.md`; `achievements/labs/lab1.json` (widen `l1-rescue`); `steps.sh` (bots do the break-fix with the hint-3
commands); `lab-prep` (no change: lab 1 starts from nothing); sensei table rows above; cheat-sheet and lab-index
wording only.

---

# Lab 2: Reviewing and undoing

**Goal.** Catch a mistake before it becomes history, and pick the right undo.
**Skills (5).** read the three places · discard an edit · unstage · ignore a file · choose the right undo.
**Level.** L1 (discard, unstage) → L2 (`.gitignore`).
**Cuts.** The `touch scratch.log` terminal fallback blocks (the editor paths duplicate them). The restore table stays;
it's the lab's anchor.

## Header, fast lane, warm-up

- **Fast lane.** "Know `restore`? Make an edit, stage a second edit to another line, unstage it, then discard the first,
  and add a `.gitignore` that hides `*.log`. If *Restored*, *Unstaged* and *Ignored* are earned, go to the decide task."
  (`l2-restore`, `l2-unstage`, `l2-ignore`.)
- **Warm-up (lab 1 recall, answers in reveal).**
  1. Put these in order: `git commit`, `git add`, edit the file, `git push`. → edit, add, commit, push.
  2. After `git commit` and before `git push`, who else can see your commit? → Nobody.
  3. What did `git diff` show before you committed? → The lines you changed, working tree vs the last staged version.

## The idea

Redraw lab 1's diagram, zoom into the first three boxes (working tree → index → HEAD), with the two backward arrows
(`restore --staged`, `restore`). Same diagram as today's. The new prompt under it: **"Every undo in this lab copies a
file from one place to another. Name the source and the destination before you run it."**

## Stages and steps

| Stage | Steps |
|---|---|
| Make the change | 1 Edit, then regret it |
| See what changed | `status`, `diff` after the edit, after `add` |
| Undo safely | 2 Discard · 3 Stage then unstage · 4 `.gitignore` |

## Predictions

| Step | Prompt | Answer |
|---|---|---|
| 1 | "`status` and `diff` after an unstaged edit. Which place holds the edit?" | Modified; `+` line; working tree only. |
| 1 | "`git restore file`: which place is overwritten, what happens to your line?" | Working tree overwritten from the index; line gone, **no recovery**. |
| 2 | "After `git add`: which of `diff` and `diff --staged` is empty?" | `diff` is empty; `diff --staged` shows the line. |
| 2 | "After `restore --staged`: is your line still in the file?" | Yes. Index reset from HEAD; file untouched. |

## Investigate

After the first `restore`: "You can't get that line back. Why is `git restore` different from `git commit -m "oops"`
as an undo?" Answer: nothing ever recorded the edit; a commit would have.

## Decide *(new)*

Three situations, student picks **discard, unstage, or keep**, with a reason; answers in a reveal. No commands run.

1. You edited `team.yaml` to experiment and it didn't work. → **Discard** (`restore`).
2. You edited two files and want only one in the next commit. → **Unstage** the other (`restore --staged`); keep the edit.
3. You staged a file, then realised it's half-written but you'll finish it tomorrow. → **Unstage**, keep the edit.
4. You edited a generated file by mistake and it will be rebuilt anyway. → **Discard** is safe.

Then they do situation 2 for real: edit **two** files (`team.yaml`, `README.md`), stage both, unstage only
`README.md`, confirm with `git status`. (Milestone `l2-unstage` still fires.)

## Check question (after step 3)

*You stage an edit with `git add`, then edit the same file again. What does `git restore file` throw away?*

- A. Both edits. ✘ Thinks restore resets to HEAD, not to the index.
- B. Only the second edit ✔ (copies from the index).
- C. Only the first edit. ✘ Thinks it removes the oldest change.
- D. Nothing, because the file is staged. ✘ Thinks staged = protected from restore.

## Modify

Step 3 asks them to **change the `.gitignore` they just wrote**: make it ignore `*.log` but keep `keep.log`
(`!keep.log`), then predict and check with `git check-ignore -v`.

## Hints (tiers)

`.gitignore` step is **L2, a goal**: "Make git stop listing `scratch.log` as untracked, so everyone who clones gets the
same rule." (1) "Git reads a file in the repo root for patterns." (2) "The file is `.gitignore`; one pattern per line.
Wildcards: `*`." (3) `echo "*.log" >> .gitignore` or the editor equivalent. Verify with `git status` and
`git check-ignore -v`.

## Break-fix: the secret that wouldn't ignore

Setup: `lab-prep 2` adds a committed `config.env` (fake value) to the sample repo working copy, and a stub
`.gitignore` already listing it. Brief: "`config.env` is in `.gitignore` but `git status` still shows your edit to it.
Find out why and make git stop tracking it **without deleting the file**." Success: `git ls-files config.env` empty,
file still on disk. Hints: (1) "Does `.gitignore` apply to files git already tracks?" (2) "`git rm` has a flag that
removes from the index only." (3) `git rm --cached config.env`, then commit. The old check-yourself content becomes
this task's reveal: still in history, so **rotate the secret**; this feeds lab 4's secret hunt.
New milestone? No (Q4). Detected under existing `l2-ignore` is not possible; this is **bonus**, not core.

## Troubleshooting table

| You see | Cause / fix |
|---|---|
| `error: pathspec 'file' did not match any file(s) known to git` | Typo or untracked file; `git status` for the exact name. |
| file still shows modified after adding to `.gitignore` | Already tracked; `git rm --cached`. |
| `git restore` ran and the edit is gone | Working tree edits that were never staged can't be recovered; commit or stash before experimenting. |

## Exit

1. I predicted wrongly that…
2. Before I run `restore`, I will check…
3. I'd use `.gitignore` for … at work.

## Bonus

The break-fix above if not done in class time; no c-challenge for this lab.

## Touches

`lab2.md`; `lab-prep` (add `config.env` fixture for lab 2 only); `steps.sh` (bots do `restore`, unstage, `.gitignore`
via the hint-3 commands); milestones unchanged; cheat-sheet.

---

# Lab 3: Stashing

**Goal.** Park unfinished work, switch branches, bring it back.
**Skills (4).** diagnose a blocked switch · stash and list · pop vs apply · choose between stash, WIP commit and a new branch.
**Level.** L2 (switch/branch/commit are practised); stash itself L1 then L2.
**Cuts.** The long `apply` use-case list moves into one reveal. The "`git stash -u`" aside stays one line. Setup step 1
shrinks to goal form: "Get on a branch called `stash-demo` with one commit that `main` doesn't have."

## Header, fast lane, warm-up

- **Fast lane.** "Know `stash`? Make an edit, stash it, switch to `main` and back, pop it. If *Stashed* and *Popped* are
  earned, go to the decide task." (`l3-stash`, `l3-pop`.)
- **Warm-up.**
  1. `git add` moved your change from where to where? → working tree to staging area.
  2. Which command removes an edit that has never been staged? → `git restore file`.
  3. What does `git restore --staged` leave untouched? → The file on disk.

## The idea

Diagram: stash as a shelf beside the repo, "outside every branch". Three facts (local, repo-wide not branch-wide,
tracked files only). Four places diagram gains one more box: the stash.

## Stages and steps

| Stage | Steps |
|---|---|
| Get up to date | 1 Get on `stash-demo` with a commit (L2, goal + hints) |
| Make the change | 2 Unfinished edit |
| Record it → set aside | 3 Try to switch; 4 Stash; 5 Switch and return |
| Undo safely | 6 Bring it back (`apply`, then `pop`) |

## Predictions

| Step | Prompt | Answer |
|---|---|---|
| 3 | "Will git let you switch to `main` with this edit?" | **No.** `main` and your branch differ in `team.yaml`; the error names the file. (If the file were identical on both branches, git *would* switch and carry the edit.) |
| 4 | "After `stash`: `git status`? `git stash list`?" | Clean; one entry `stash@{0}: WIP on stash-demo`. |
| 5 | "On `main`: is your commit visible?" | No; it's on your branch only. |
| 6 | "`apply` then `list`: is the entry still there?" | Yes. |
| 6 | "`pop` then `list`?" | Empty. |

## Investigate

After the refused switch: "Git didn't refuse everything. Try `git switch` after editing a **different** file (e.g.
`README.md`). Why does that one work?" Answer: no conflict between the two branches' versions, so git carries the edit
along. This is the correction that makes the idea honest; the old lab implied git always refuses.

## Decide *(core of the lab)*

Scenario: *You're mid-edit on `team.yaml`. Your manager asks you to look at `main` for ten minutes. Compare:*

| Option | Try it | What you observe |
|---|---|---|
| Stash | `stash`, switch, look, `switch -`, `pop` | Clean, reversible, nothing in history |
| WIP commit | `commit -m "WIP"`, switch, look, switch back | Works; now a half-finished commit is in your history (and could be pushed) |
| New branch | `switch -c wip`, `commit`, switch | Safest for work you'll keep; more to clean up |

Students try **at least two**, then write one line: "I'd use ___ when ___." Reveal: stash for short, throwaway
interruptions; WIP commit/branch when the work should survive a lost terminal or be shared; never leave a stash for a
week.

## Check question (after step 4)

*You run `git stash` while on `feature-x`, switch to `main`, then run `git stash pop`. What happens?*

- A. Git refuses: the stash belongs to `feature-x`. ✘ Believes a stash is attached to a branch.
- B. The edit is applied to `main`'s working tree ✔
- C. The edit is applied to `feature-x` anyway. ✘ Believes stash remembers where it came from.
- D. The stash is deleted without applying. ✘ Confuses `pop` with `drop`.

## Modify

Step 6 variant: stash **two** different edits one after another, then `pop` the *older* one by name
(`stash@{1}`). Predict first which edit comes back. Answer: the one stashed first. (Reinforces that the stack is
newest-first.)

## Hints (tiers)

Steps 1 and 6 are goals.

- *Step 1.* (1) "Branches start from where you are." (2) "`switch` to `main`, then create and switch in one command." (3) `git switch main`, `git switch -c stash-demo`, edit, add, commit.
- *Bring both stashes back, oldest first.* (1) "`list` numbers entries, newest first." (2) "Name an entry: `stash@{n}`." (3) `git stash pop stash@{1}`, then `git stash pop`.

## Break-fix: pop on the wrong branch

Setup: `lab-prep 3` leaves a stash from a previous session on a branch that no longer exists (a one-off in the scripted
state, named so in `git stash list`). Brief: "Your stash list has an entry labelled `WIP on old-branch`. Apply it to a
branch called `stash-demo` **without** touching `main`." Success: `git branch --show-current` is `stash-demo`; `main`
clean. Hint 1: "Check where you are before you pop." Hint 2: "Switch to the branch first." Hint 3: commands.

## Troubleshooting table

Keep the checkout-overwritten row (`error: Your local changes to the following files would be overwritten by checkout`);
add: `error: could not restore untracked files from stash` (stash `-u` collision; remove the file first),
`CONFLICT … Merge conflict in roster/team.yaml` after `pop` (entry kept; resolve, then `git stash drop`).

## Exit

1. I wrongly predicted…  2. Before I `stash pop`, I'll check…  3. At work I'd park work with…

## Bonus

Stretch: `git stash -u` with a new untracked file, `git stash show -p`. No challenge.

## Touches

`lab3.md`; `lab-prep` (add the one-off stash for the break-fix; also create the `stash-demo` branch if absent);
`steps.sh`; milestones unchanged; cheat-sheet.

---

# Lab 4: Investigating history

**Goal.** Answer "who changed this, when, and why?" from the repository alone.
**Skills (6).** read the log and graph · filter · read a commit · attribute a line · search history for text · compare branches.
**Level.** L1 for new commands, then L3 for the case; `a..b` compare is L2.
**Cuts.** The command tour order (`log` → `show` → `blame` → …) becomes questions. The `--author/--since` practice
questions drop from three to two. The "Prefer the terminal?" sed for the last step stays.

## Header, fast lane, warm-up

- **Fast lane.** "Know `log`/`blame`/`-S`? Open the case file and solve it without the steps. If *Log*, *Show*, *Blame*
  and *Compare* are earned, go to the case." (`l4-log`..`l4-compare`.)
- **Warm-up.**
  1. How would you undo an edit you haven't staged? → `git restore file`.
  2. A change is committed but not pushed. Does anyone else have it? → No.
  3. What does `git stash pop` do that `apply` doesn't? → Removes the entry.

## The idea

A commit is a snapshot + author + message + parent pointer (picture: three commits, arrows to parents, one merge with
two arrows). "Every command today is a way of walking this chain." Unchanged except the diagram.

## The case *(new framing)*

`lab-history` gains one file in `~/lab/history-repo`: `CASE.md`, a ticket (not a commit):

> **INC-204.** Last Friday a deploy broke: requests timed out after five seconds. Separately, security says a client
> secret from this project showed up in a scan. Find out: (a) who changed the timeout and in which commit, (b) whether
> a credential is in this repo and when it went in and came out, (c) which features were merged and in what order,
> (d) who has the most commits.

Students answer in `~/lab/case-notes.txt` (free text). The labs' steps become **hints under each question**, not
numbered sections. The sections remain as tiers: tier 1 names the idea, tier 2 the command, tier 3 an example.

Stages: *See what changed* (read, filter) → *Record it* is not relevant here → *Find the cause* (blame, -S, gitleaks) →
*Compare* (branches). Use the workshop's labels where they fit; the sheet allows lab 4 to add *Investigate* because it's
a read-only lab.

## Questions and predictions

| # | Question | Predict first | Answer |
|---|---|---|---|
| Q1 | How many merge commits, and which branch merged first? | "Which will have been *started* first?" | Two; `feature/healthcheck` merged first although `feature/logging` started earlier. |
| Q2 | How many commits did Bob make, and which touched `config/app.yaml`? | — | (per history; verified against the fixture) |
| Q3 | Who owns the `timeout` line today, and is that the person who first set it? | "Will blame show the first author?" | No: Alice's *revert* owns it. `blame` shows the last touch. |
| Q4 | What happened to `timeout` over time? | — | 30 → 5 → 30 (`git log -p config/app.yaml`). Cause of INC-204 is the commit that set 5. |
| Q5 | Is a secret in this repo? When in, when out? | "The file looks clean. Is the secret gone?" | No. `-S"Dkx8Q~"` finds both commits; the "add" commit's diff shows it. |
| Q6 | Find any secret without knowing the string. | — | `gitleaks git -v .`, same commit. |
| Q7 | Compare your branch to `main`: added or deleted? What flips if you swap? | yes | Signs flip. |

## Investigate

After Q5: "Bob removed the secret in a later commit. Why isn't that a fix?" Answer: history keeps every snapshot; revoke
and rotate first. Keep the existing reveal text.

## Decide

Interleaved: "Which command answers each?" (matching, five lines; no running):

1. Who last touched line 12 → `blame`.
2. Every change ever made to one file → `log -p file`.
3. When a string first appeared → `log -S`.
4. What one commit changed → `show`.
5. How two branches differ → `diff a..b`.

Reveal gives the answers and, for each wrong common alternative, why (e.g. "`blame` can't show a deleted line").

## Check question (after Q3)

*`git blame` says Alice owns the `timeout` line. What does that tell you?*

- A. Alice wrote the line originally. ✘ Reads blame as "author", not "last change".
- B. Alice's commit was the most recent to change that line ✔
- C. Alice introduced the bug. ✘ Reads blame as fault.
- D. Alice is the repo owner. ✘ Confuses attribution with permissions.

## Modify

Q7 asks them to **change the port in a new branch and compare**, as today, then to make the *opposite* comparison.
Also: change a Q-answer command to answer a variant (`--author=Alice` instead of Bob).

## Hints (tiers)

Per question, as above. The secret hunt has: (1) "The file is clean *now*. What does the history keep?" (2) "Search
commits by the text they add or remove: pickaxe." (3) `git log -S"Dkx8Q~" --oneline`; `git show <hash>`.

## Break-fix

None (read-only lab). The secret hunt is the climax. Justification recorded here per contract: debugging happens in
labs 1 and 5; this lab's analogue is the case.

## Troubleshooting table

Keep it short: `fatal: bad revision 'x'` (hash typo or branch missing), `(END)` pager stuck (`q`), `gitleaks: command not found` (`dojo sensei why`; run from the repo).

## Exit

1. I was wrong that…  2. Next time I need to know who changed something, I'll start with…  3. A repo at work I'd search is…

## Bonus

Challenge **c2 (The Detective)**, unchanged.

## Touches

`lab4.md`; `lab-history` (add `CASE.md`, no commit changes); `steps.sh` (bots run hint-3 commands, write
`case-notes.txt`); milestones unchanged (they match `git log`/`show`/`blame`/`a..b`); `lab-prep 4` runs `lab-history`;
sensei table; cheat-sheet.

---

# Lab 5: Conflicts and undoing

**Goal.** Resolve a conflict you caused, and undo a mistake the right way for where it lives.
**Skills (5).** read conflict markers · resolve and finish a merge · reset (soft/hard) · revert · pick the right undo by where the commit is.
**Level.** L3 for loop skills, L1 for conflict, L2 for undo.
**Cuts.** Part B's repeated "Prefer the terminal?" sed blocks. `git merge --abort` stays but moves to a hint. The
reflog note moves here from lab 1 as a closing reveal.

## Header, fast lane, warm-up

- **Fast lane.** "Resolved conflicts before? Cause one on `Alice's` role, resolve it, then undo a commit with `revert`.
  If *Conflict*, *Resolved* and *Reverted* are earned, go to the capstone." (`l5-conflict`, `l5-resolved`, `l5-revert`.)
- **Warm-up (mixed review across 1–4, answers in reveal).**
  1. Put the loop in order. → switch -c, edit, add, commit, push, PR.
  2. Which command answers "who last changed this line?" → blame.
  3. Which undo works on an edit never staged? → `restore`.
  4. Where does `stash` keep your work? → Outside every branch, locally.

## Part A: productive failure opener *(new)*

**Before any explanation**, give the scenario in two sentences and the **goal only**: "Two branches both change
Alice's role. Merge one into the other so the result has her role set to *Principal Engineer*." Students set up both
branches (L3: they've done branches and commits; hints available), try the merge, and see what happens. A two-minute
**what did you try?** discussion: facilitator asks 3 students what they saw. Only then the idea slide / section.

- Prediction (before the merge): "Will git finish this on its own?" Answer: no, same line changed on both sides.
- Investigate: "Open the file. Which block is yours? Which is incoming?" Answer as today.
- Tier hints for resolving: (1) "Git wrote markers into the file. The file won't be valid until they're gone." (2)
  "Keep the version you want, delete all three marker lines, then tell git it's resolved." (3) edit, `git add`, `git
  commit`.
- Fallback (Q3): tier-1 hint after about 5 minutes of no progress; FACILITATOR.md says when to step in.

The old "The idea" section is kept, now read *after* the attempt, with a heading that says so: "What just happened".

## Check question (after resolve)

*Which is true of the commit that finishes a conflicted merge?*

- A. It has the same parent as the branch you merged into. ✘ Thinks a merge copies one side.
- B. It has two parents ✔
- C. It has no parent because it's a new combination. ✘ Confuses new content with new root.
- D. It can't be undone. ✘ Fear of merging.

## Part B: undoing

### Decide *(core of the lab)*

A four-row decision table drawn as scenarios; the student picks a tool for each and gives the deciding question
("has anyone else got it?"):

| Scenario | Answer |
|---|---|
| Edit not committed | `restore` |
| Committed, not pushed, you want the edit back to re-commit | `reset --soft HEAD~1` |
| Committed, not pushed, the change is worthless | `reset --hard HEAD~1` |
| Committed **and pushed** to `main` | `revert` |

Then they try the first of the committed pair on a throwaway branch (as today).

### Predictions

| Step | Prompt | Answer |
|---|---|---|
| `reset --soft` | "What will `git status` show?" | Staged. |
| `reset --hard` | "Will the line survive?" | No. |
| `revert` | "Is the original commit still in `git log`?" | Yes; plus a new "Revert" commit. |

### Check question

*A teammate pushed a bad commit to `main` an hour ago and others have pulled. You run `git reset --hard HEAD~1` and
force-push. What happens?*

- A. Everyone's repo updates and the commit vanishes. ✘ Thinks git syncs by itself.
- B. Others' clones still have the commit and now disagree with the server ✔
- C. The server refuses and nothing changes. ✘ (Often true for protected `main`, but not the lesson. Accept only as a
  partial: it explains *why* the branch is protected.)
- D. It works; force-push is always safe. ✘ Dangerous overconfidence.

### Modify

After the revert: "Revert **the revert**." Predict what happens to the line. Answer: it comes back; revert is just a
commit and can itself be reverted.

### Break-fix

Setup: `lab-prep 5` creates a local branch where the *latest commit was pushed* to `origin/undo-demo` (the student's
own copy, `<user>/sample-training-repo`). Brief: "Your last commit on `undo-demo` has a typo'd role and was pushed an
hour ago. Undo it **without rewriting history**." Success: `git log` keeps both commits, working tree has the old
text, `origin/undo-demo` is fast-forward from before. Hints: (1) "Has it been pushed?" (2) "Which command adds a new
commit?" (3) `git revert HEAD`, `git push`.

*Milestones:* `l5-revert` (core) unchanged; `l5-reset` (core, `reset --hard` on a non-`main` branch) stays in Part B
decide (the student does the reset demo).

## Troubleshooting table

Keep: `CONFLICT (content): Merge conflict in …`, `Automatic merge failed`, `error: you need to resolve your current
index first`, `fatal: You have not concluded your merge`. Add: `error: Your local changes would be overwritten by merge`
(commit or stash first), `Updates were rejected because the tip of your current branch is behind` (pull first).

## Exit *(final exit, with transfer)*

1. The part of today I predicted wrongly most often was…
2. Before any undo, the question I'll ask first is "has anyone else got it?" Write one example from your own work.
3. **Transfer.** "A teammate says: 'I think I committed our API key to the repo yesterday.' Write the first three things
   you'd do." (Answers in reveal: don't delete and recommit; revoke and rotate; search history with `-S`/gitleaks;
   decide whether to rewrite history with the team.)
4. One command from today I'll write on a sticky note.

## Bonus

**Capstone: The Great Merge** unchanged. It already is a transfer task (conflict, bad commit, stray file).

## Touches

`lab5.md`; `lab-prep` (`5`: also creates `undo-demo` pushed state for the break-fix); `steps.sh` (bots cause and
resolve the conflict, run the break-fix with hint-3 commands); `achievements/labs/lab5.json` unchanged;
`challenges/capstone.json` unchanged; cheat-sheet; FACILITATOR.md (when to step in during the opener).

---

## Cross-cutting

- **Per-lab bots.** Each bot follows the hint-3 commands so a faded lab can't pass by reading the page: the fast bots
  must produce every core milestone by commands alone.
- **Sensei.** Every lab keeps one troubleshooting table with backticked messages ≥ 10 characters; no hint/answer text
  outside reveals.
- **`dojo prep N`.** Labs 2, 3, 5 each need a small fixture (listed under *Touches*); lab 4 already builds from
  `lab-history`. Test with a fresh account, as the plan requires.
- **Check question count.** Lab 1: 2, lab 2: 1, lab 3: 1, lab 4: 1, lab 5: 2. Ten-to-fifteen-minute spacing is met
  only if labs aren't skimmed; timing (step 7) reviews it.
- **What I did not design yet.** Slides, cheat-sheet text and run-of-show are step 5, after the labs exist.
- **Known risk.** Lab 4's detective framing and lab 5's productive-failure opener are the two bets. If the pilot room
  finds either confusing, fall back to the original order inside the same lab; the questions and hints remain.
