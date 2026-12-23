# git-fundamentals: facilitator guide

For the person running the session. The technical reference is [`README.md`](README.md); the deck's
speaker notes carry the talking points. This guide is the practical part: before, during, after, and
what to do when something breaks.

**Honest status:** the simplest pack. It's content only, with no overlay and the engine as-is. Exercised end to end
with the demo bots and the student-reset live pass; the per-lab times below are the labs' own estimates
(`content/lab/README.md`), written before the lab overhaul (labs now ask students to predict, decide and modify), not
measured against a room. Expect each lab to run longer than before. Do the rehearsal and time it.

## The sessions at a glance (two sessions, about 165 minutes for the talk and Labs 1-6, plus about 50 for the optional Labs 7-8; all guesses until a dry run)

Decided 2026-12-12: run it as two sittings. The times are guesses (pre-overhaul estimates, plus the Lab 6, Lab 7, Lab 8 and reflog material added in the coverage pass), so time both with a stopwatch before promising an end time. Labs 7 and 8 are optional: run them as a third slot, or let students do them self-paced. If session 2 runs long, move Lab 6 to that slot as well; it reads on its own after Lab 5.

| Block | Minutes | What |
| ----- | ------- | ---- |
| **Session 1** Talk | ~30 (the *These labs ask you to think* and *Stuck? Sensei is in your terminal* slides close it) | Why version control, the everyday workflow, pull requests. |
| Lab 1 | ~30 | The core workflow: clone → branch → edit → commit → push → PR. Adds themselves to `roster/team.yaml`. Step 9 is a short drill: commit on `main` by mistake, move the commit to a branch, reset `main`. Ends with *Inside a commit* and a short section on `git config`, `git init` and `git remote` for their own machines |
| Lab 2 | ~16 | Reviewing and undoing before you commit: restore, unstage, `git add -p`, `commit --amend`, `.gitignore`, and the secret that wouldn't ignore |
| **Session 2** Recap | ~5 | The deck's *Session 2 opener* slide: four cold-recall questions in pairs. Gaps tell you what to revisit |
| Labs 3-6 | ~77 | 12 + 25 + 20 + 20 (guesses). Stashing; history (log/blame/show/-S on the `lab-history` practice repo, plus tags, detached HEAD and `bisect`); merge conflicts, undoing a pushed change and finding a lost commit with `reflog`; how branches combine (fast-forward, merge commit, rebase, cherry-pick, and what `pull` really does) |
| Labs 7-8 (optional) | ~50 | 25 + 25. Lab 7: tidy history with `rebase -i`, `--fixup`/`--autosquash`, `ORIG_HEAD`, and `--force-with-lease` against a teammate clone. Lab 8: a tour of alias, `worktree`, `submodule`, a pre-commit hook, shallow and sparse clones, `git clean`. Labs 3-8 together are about 125 minutes, too long for one sitting: use a third slot or self-paced |
| Close | ~5-10 | The deck's *Before you go: recall and transfer* slide: three recall questions and the leaked-key transfer question; take two or three answers aloud. Then what surprised them (usual: rebase vs merge, what a PR really is, that `pull` is two commands) |

If the room does everything in one sitting, skip the *Session 2 opener* slide. Anyone who missed a lab runs `dojo prep N` for the lab they start at; labs 2 to 8 do not depend on Lab 1's commit.

**Labs 1 to 6 are the workshop and are best done in order** (Lab 1 first, then 2-6 go deeper each; Labs 7 and 8 are optional). In a shorter
slot, Lab 1 alone is the whole everyday workflow; drop from Lab 6 back. In a hard 60-minute slot, Lab 1
step 9 (the wrong-branch drill) is the one piece to cut. Nothing later depends on it, and the recipe is
in the cheat sheet under **Committed on the wrong branch** for them to read afterwards. Cutting it costs
one milestone (`l1-rescue`), which still leaves a class above the 80% completion bar. It is worth keeping
if you can: in the room it is the question that comes up most, and it is the only place students see that
a branch is a label, not a container.

Step 9 tells the student to commit on `main` on purpose, so with achievements on the whole class earns the
`f-main` "Living Dangerously" unlock there. That is deliberate and worth no points. Nobody is in trouble.

**Sensei (the only module here)** auto-merges the Lab 1 roster PR: a student adds their entry to
`roster/team.yaml`, opens a PR, and Sensei reviews it against the rules (allowed files, YAML parses,
their own entry present, nothing else removed) and merges a good one with a friendly comment, flags a bad
one. The `/admin` **Sensei** tab lists every roster PR (merged, waiting, failing and why) with **merge
anyway** and **comment**. Challenge PRs are never touched.

## Before the session

**A day ahead**

1. `./dojo setup` if there is no `.env` (or `--default` for the stock
   `student`/`student123`, `admin`/`admin` logins). It must carry `PUBLIC_BASE_URL` (what students type,
   including the port if not 80/443) and `GATEWAY_TOKEN`. Set `STUDENT_COUNT`.
2. **No password to announce.** Each student's terminal is signed in to Forgejo with their own token, so
   no lab asks for one. If you ever need it, **Password** on the student's Roster tile shows it.
3. Build and start: `./dojo git-fundamentals`. Open `/admin` and check the status strip (top right):
   **Forgejo**, **Terminals** and **Slides** green (Ready). Terminals is the slowest (it is creating every
   student account), so yellow there for up to a minute is normal, not a fault.
4. **Size the machine:** `./dojo capacity git-fundamentals --students 30`. This pack adds no backend, so
   it is the lightest of the series; the terminals are the whole memory line.
5. **Rehearse as a student.** Open the landing page in a private window. You get a real student account,
   the same experience the room will have. Do Lab 1, confirm the roster PR is auto-merged by Sensei and
   appears on the `/admin` Sensei tab, then `./dojo stop` and start clean. (Your facilitator workspace
   never takes a student slot, so it does not show what students see.)
6. Skim the deck once with its speaker notes on.

**On the day, 15 minutes before**

- Start the stack, then confirm `/` (landing page cards: VS Code, Terminal, Forgejo, Slides), `/slides`
  and `/admin` (strip all green).
- Keep `/admin` on a second screen: the **Roster** is a live view of every student's terminal.

## During the session

**What you can see.** `/admin` tabs: Roster (every student's live terminal), VS Code, Terminal, Forgejo,
Slides, **Sensei** (roster PRs, raised hands, the stuck radar, the questions Sensei could not answer, where the class
asked for hints), **Quiz** (before and after, per question), **Achievements** (class progress by lab, awards, the log)
and **Feedback**. The status strip (facilitator only; students never see service
health) is one chip per service: green **Ready**, yellow **Starting**, red **Down** (hover for the reason).

- **Lagging student:** `dojo prep <N>` in their terminal sets up what lab N needs from the earlier ones.
  It is safe to re-run and never undoes their own work.
- **Merge conflicts (Lab 5)** are the step people get stuck on. It is deliberately the hardest lab; expect
  questions, and that a wall of "conflict" messages is the lesson, not a fault. Lab 5 opens with the conflict
  *before* any explanation (goal and hints only, about 5 minutes): let them struggle, step in only if a
  student is stuck past the third hint, and save the explanation for the "What just happened" section.
- **Every lab now has hints, reveals and a break-fix.** Hints and answers are hidden behind "Reveal" blocks; tell
  the class to try first. A student asking "what do I type?" is the cue to point at the first hint tier.
- **Lab 4 is a case.** Each student has a `CASE.md` ticket (INC-204) in the practice repo and writes answers to
  `~/lab/case-notes.txt`. Alice's commit count differs with or without merges (6 vs 8); both are right if they say which.
- **Achievements** (`ACHIEVEMENTS_ENABLED`, on by default): toasts on every surface, a class leaderboard on the
  landing page and an `/admin` tab. The certificate comes at 80% of the 28 core milestones (23: Labs 1 to 6 plus taking the post-quiz) and
  **requires** the post-quiz (`dojo quiz post`, *Show What You Learned*): the score does not matter, taking it does,
  so the class cannot skip the one measure of what it learned. Milestones measure commands run, not understanding:
  for that, read the **Quiz** tab (pre/post) and the Decide and Exit answers.
- **Short on time?** Every lab has a *Short on time?* box under its fast lane: the steps to keep, still earning every
  core milestone. Tell a student who is falling behind to follow it, not to rush the predictions.

### Running the thinking moments

The labs only teach if students commit to an answer before the reveal. The page cannot make them, so you do.
Three moves, in this order, every lab:

1. **Before** the first predict or Decide task: "Write it down before you open anything." A line in the prediction
   box counts. Walk the room and ask "what did you expect?", not "what did you type?".
2. **Pair up** (every Decide task, and Lab 1's check question): one minute with a neighbour, then cold-call two
   pairs who *disagreed*. A disagreement teaches more than agreement, so ask for it: "Who picked something different?"
3. **After** the reveal: ask the one question under the whole set, then move on. Do not re-explain the answer.

| Lab | Pair-up task | The question to ask the room afterwards |
| --- | ------------ | --------------------------------------- |
| 1 | Check question: where does a commit exist after `git commit`? | "What does `git push` add?" The usual wrong answer is C (on both): they treat a commit as a save to the server |
| 2 | Decide: which undo? | "Do I still want this edit?" If yes, never discard it |
| 3 | Decide: stash, WIP commit or branch | Each pair finishes "I'd use ___ when ___" and one is read out |
| 4 | Decide: which command? | Item 6 (a check started failing somewhere in 40 commits, no text to search for): who said `bisect`, and why not `log -S`? |
| 5 | Decide: which undo? (after the opening conflict) | "Has anyone else got it?" Then ask who has reset something they had already pushed |
| 6 | Decide: merge or rebase | Item 2 (a teammate pulled your branch): why merge? "Rebase your own unpushed work, merge everything shared" |
| 7 | Decide: rewrite or leave it | Item 3 (a branch you and two teammates push to): who said rewrite, and what does it break for the others? Then item 2: why not fix a typo already on `main`? |
| 8 | Decide: which tool | Item 3 (`console.log` caught before the commit exists): a hook, but why back it with CI? Because `--no-verify` skips it |

If the room goes quiet, skip the pair-up rather than the prediction: a student who predicted silently has still
done the work. The **Sensei** tab's *Where the class needs hints* card tells you afterwards which tasks they leaned on.

**Updating content mid-session.** Slide and lab files are bind-mounted: edits to `content/slides/` show up
immediately; a new file in `content/lab/` reaches students' `~/lab` on their next terminal restart, and a
file a student has already edited is never overwritten.

## When something breaks

| Symptom | Likely cause and fix |
| ------- | -------------------- |
| `git push` asks for a password | The token is missing from `~/.git-credentials` (`ls -l` to check). As a stop-gap, **Password** on their Roster tile shows the Forgejo password to type |
| `git push` rejected, or it goes to `training/sample-training-repo` | They cloned the team repo instead of their own copy. Check `git remote -v` in the repo |
| Roster PR never merges | The **Sensei** tab says why (wrong file, YAML doesn't parse, entry missing). Fix the PR, or **merge anyway** if the content is fine |
| One student's terminal is wedged | `/admin` Roster, **Release** on their tile; their next visit reassigns an account (the same one if still free) |
| Student has made a mess of their repo | Roster tile → **Reset** puts them back to stack-start (optionally clearing their achievements/score), keeps the seat |
| Terminals chip stays yellow/red | Account creation is slow on first start; give it a minute. If still red, `./dojo logs web-terminal \| tail -40` |

## After the session

- **Quiz results** (the **Quiz** tab, before `./dojo stop`): average before and after, % right per question (the low
  ones are what to reteach) and a CSV export. Students take `dojo quiz pre` at the top of Lab 1 and `dojo quiz post` at
  the end of Lab 6. Taking the post-quiz is required for the certificate, but the score is not graded: use it to judge the labs, not the students. A student can retake if you click **Let them retake** (the milestone stays earned).
- `./dojo stop` wipes everything: every container and volume, all accounts and repos. Nothing is kept.
- If you learned something (a lab step that confused people, a timing that was wrong, a failure not in the
  table above), note it in `ROADMAP.md` (Manual checks) and fix the lab.
