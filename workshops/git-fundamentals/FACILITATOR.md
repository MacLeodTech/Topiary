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
| **Session 1** Talk | ~30 (the *These labs ask you to think* slide closes it) | Why version control, the everyday workflow, pull requests. |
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
Slides, and **Sensei** (roster-PR status). The status strip (facilitator only; students never see service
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
- **Achievements** (if `ACHIEVEMENTS_ENABLED`): toasts on every surface, a class leaderboard on the landing
  page and an `/admin` tab. Off by default; nothing extra loads when off.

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
  the end of Lab 6. Ungraded; use it to judge the labs, not the students. A student can retake if you click **Let them retake**.
- `./dojo stop` wipes everything: every container and volume, all accounts and repos. Nothing is kept.
- If you learned something (a lab step that confused people, a timing that was wrong, a failure not in the
  table above), note it in `ROADMAP.md` (Manual checks) and fix the lab.
