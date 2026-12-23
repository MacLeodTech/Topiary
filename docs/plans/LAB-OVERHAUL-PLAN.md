# Lab overhaul plan

Rewrite every workshop's labs so students have to think at each step, not just copy and paste their way to the end.
The research behind this is in [`../workshop-best-practices.md`](../workshop-best-practices.md); this plan turns it
into work. **git-fundamentals goes first, as the pilot.** Each later workshop reuses the pattern the pilot proves.
Open tasks are tracked in [`ROADMAP.md`](../../ROADMAP.md) §6.5.

**Where everything is:**
- **Research and rationale:** [`../workshop-best-practices.md`](../workshop-best-practices.md). §2 lists the core
  concepts, §13 is the lab checklist, and §14 audits the current labs. The "Research" column below cites its
  sections.
- **This plan:** decisions, the lab pattern, the git-fundamentals target and the steps.
- **Task list:** `ROADMAP.md` §6.5, rows LO0–LO7. Tick them off there, then move what's done to `RELEASES.md`.
- **Authoring rules:** [`../authoring.md`](../authoring.md) §3. It gets the "Lab design contract" in step 2.
- **Design sheets** (step 3): `docs/plans/lab-overhaul/<workshop>.md`, one file per workshop.
- **The pilot pack:** `workshops/git-fundamentals/` (labs in `content/lab/`, milestones in `achievements/labs/`,
  bots in `content/bots/steps.sh`, catch-up in `compose/terminal/lab-prep`).

## Decisions

| # | Decision | Date |
|---|---|---|
| LO-D1 | git-fundamentals is the pilot. Other workshops follow once its pattern has been through a review. | 2026-12-12 |
| LO-D2 | **Quality first; time is not a constraint for now.** Design the best labs, then decide on timing: one session, several, or a trim. | 2026-12-12 |
| LO-D2a | **Resolved 2026-12-12:** git-fundamentals runs as two sessions (talk + labs 1-2; recap + labs 3-5). Times still need a stopwatch dry run. | 2026-12-12 |
| LO-D6 | Next workshop through the pattern: tofu-basics, then vault-fundamentals, dns-as-code, cert-autorenewal, cloud-policy-as-code, the CTF series. | 2026-12-12 |
| LO-D3 | **Content first, tooling after.** Pass 1 uses only what exists today: `<!-- dojo-reveal -->` blocks, achievement milestones, `dojo check` challenges, sensei, `dojo prep N`. Tiered-hint commands, a prediction box in the lab reader, checks that teach and an `/admin` progress view come in Pass 2. | 2026-12-12 |
| LO-D4 | **Assume a mixed room.** Worked steps for beginners. A "fast lane" lets experienced students test out of a section, and harder bonus work keeps them busy. | 2026-12-12 |
| LO-D5 | The paused architecture-as-code workshop (RV39) gets the pattern when it resumes, not now. | 2026-12-12 |

## The lab pattern

Every rewritten lab is built from these blocks. Pass 1 builds all of them from Markdown and reveal blocks; Step 1
checks that the lab reader renders them.

| Block | What it looks like | Research (best-practices §) |
|---|---|---|
| **Header** | Goal, the 3–6 skills this lab builds, "Starting here? `dojo prep N`", and the lab's fading level (below). | §7 4C/ID, KLI |
| **Fast lane** | "Already comfortable with X? Do this task without the steps. If `dojo sensei check` shows the milestones done, skip to Y." | §4 expertise reversal |
| **Warm-up** | 1–3 questions on the previous lab, answered without notes, answers in a reveal. Lab 1 instead asks students what they already use to keep versions of their work. | §6 retrieval |
| **The idea** | A short mental-model section with a diagram, kept to what this lab needs. | §4 cognitive load, §5 notional machine |
| **Stages** | Steps grouped under the workshop's fixed stage labels (below). | §5 subgoal labels |
| **Predict** | "**Your turn:** before you run it, predict…", then the answer in a reveal. Used on key steps only, not every step. | §5 prediction |
| **Investigate** | A "why did that happen?" prompt after a surprising result, answer in a reveal. | §5 self-explanation |
| **Modify** | At least one step where the student changes something that already works. | §5 PRIMM |
| **Decide** | At least one point where the student compares two approaches, picks one, and checks the choice. | §3 compare-decide-iterate |
| **Check question** | One every 10–15 minutes: multiple choice where each wrong answer is a known misconception. The reveal says which misconception each wrong answer shows. | §8 formative assessment |
| **Hints (Pass 1)** | For a step given as a goal: up to three reveals, from a nudge, to the concept or command name, to the exact command. | §8 tiered hints |
| **Break-fix** | Where it fits, a seeded mistake to diagnose with the debugging routine: reproduce, read, hypothesise, test, verify. | §9 debugging |
| **Troubleshooting** | The "You see \| Cause / fix" table, kept. It also feeds `dojo sensei why`. | §9 |
| **Exit** | Three lines for students to answer: what did you predict wrong; what would you check first next time; where would you use this at work. Replaces the read-only Recap. | §9 metacognition, transfer |
| **Bonus** | The challenge (`dojo challenge start cN`) or a stretch task. | §4 mixed room |

### Fading levels

| Level | Steps look like | Used for |
|---|---|---|
| **L1 worked** | Full commands with expected output; prediction and why prompts on the key steps. | First contact with a skill |
| **L2 partly faded** | The last step of each stage is a goal ("now share it"), with the command in a hint reveal. | Second use of a skill |
| **L3 goal only** | A goal, success criteria, and a check to run; every command sits behind hints. | Skills already practised |

Fading follows skills, not lab numbers. A new skill introduced in lab 4 starts at L1 even though lab 4 is late in the
workshop.

## git-fundamentals: the target

**Stage labels** (reused in every lab):
1. *Get up to date*
2. *Make the change*
3. *See what changed*
4. *Record it*
5. *Share it*

The last stage, *Undo safely*, comes in labs 2 and 5.

**Mental model** for the whole workshop: four places your work lives (working tree, staging area, local repository,
Forgejo), plus "which of these does this command change?". Labs 1, 2, 3 and 5 come back to it.

| Lab | Today | Level after | Main additions (to be detailed in Step 2's design sheets) |
|---|---|---|---|
| 1 Core workflow | 9 worked steps; the wrong-branch drill is fully scripted | L1, with step 9 at L2 | Lab 1's warm-up and fast lane. Predict `git status` after the edit and after `add`. A decision: pick the better of two commit messages and say why. A check question: "after `git commit`, where does the commit exist?". Step 9 becomes break-fix with hints instead of a script. |
| 2 Reviewing and undoing | Concept plus 3 steps, recap | L1→L2 | Warm-up: put the lab 1 commands in order. A decision: discard, unstage or keep for a given situation. `.gitignore` given as a goal with hints. A check question on what "staged" means. Exit replaces Recap. |
| 3 Stashing | 6 worked steps | L2 | Predict what `git switch` does with uncommitted work. A decision: stash, commit a work-in-progress, or start a new branch, compared. Steps 5–6 given as goals. |
| 4 History | 6 command tours, a secret hunt | L1 for the new commands, then L3 | Reframe as a detective case. Students answer questions about the history ("who changed X, when, why?") and the commands are hints. The secret hunt stays as the climax. Interleaved questions (which command answers this?). |
| 5 Conflicts and undo | Conflict, then undo, both worked | L3 | Productive-failure opener: cause the conflict and try to resolve it *before* the explanation, which then builds on what students tried. A decision: revert or reset, pushed or not pushed. Mixed review across all labs. Final exit with the transfer prompt. |

**Slides** (after the labs): move the how-to syntax into the labs. Keep the "why" and the mental model, split into
blocks that sit between labs. Add the productive-failure opener, peer-instruction check questions, and a recall and
transfer slide to close. Timing waits on LO-D2.

## What each lab change touches

A lab rewrite is not done until all of these agree with the lab:

| Piece | Where | Why it breaks |
|---|---|---|
| Lab page | `workshops/git-fundamentals/content/lab/labN.md` | The thing being rewritten |
| Milestones | `achievements/labs/labN.json` | Matched against shell commands. New or other valid paths must still match (outcome over keystrokes). |
| Fast bots | `content/bots/steps.sh` | Bots type the exact lab commands. Faded steps use the hint answers. |
| Catch-up | `compose/terminal/lab-prep` | `dojo prep N` must produce the state the new lab N expects. |
| Practice repos | `compose/terminal/lab-history`, `content/sample-repo` | Lab 4 history and any seeded break-fix state |
| Sensei | the lab's "You see" table, headings | `dojo sensei why` / `ask` read them |
| Challenges | `achievements/challenges/c1.json`, `c2.json`, `capstone.json` | Only if the labs they follow change |
| Docs | `cheat-sheet.md` (lab and slides), `slides/lab-index.md`, `FACILITATOR.md`, pack `README.md`, `ACHIEVEMENTS.md`, `docs/workshops.md` | Titles, timings, lab order |

## Steps

Each step ends with a commit on the overhaul branch. Steps marked **[you]** need the user.

0. **Branch.** Cut `feat/lab-overhaul` from `main` and commit the docs there. The docs were written uncommitted on
   the paused `feat/architecture-as-code-workshop` branch: this plan, `docs/workshop-best-practices.md`, and edits
   to `docs/README.md`, `docs/plans/README.md`, `docs/authoring.md` and `ROADMAP.md`. `ROADMAP.md` and
   `docs/plans/README.md` already differ between that branch and `main`, so a plain `git switch` refuses. Instead:
   1. `git stash push -u` with only those paths;
   2. `git switch main`, then `git switch -c feat/lab-overhaul`;
   3. `git stash pop`. The hunks don't overlap, so they should apply cleanly. Check that the roadmap §6.5 section
      landed before "6.4 On hold";
   4. commit only those files.

   Don't touch the AC branch's own commits (RV39).
1. **Prove the pattern renders.** Write a throwaway sample lab that uses every block (several reveals in a row,
   reveals inside numbered steps, multiple-choice questions, stage headings). Check it in the lab reader on a live
   stack with Playwright screenshots, and confirm sensei `ask`/`why` still parse the page. Fix the pattern, not the
   reader, unless a reader change is unavoidable (the reader lives in `workshops/assets/`, so that is not an engine
   edit). `./dojo stop` when done.
2. **Write the standard. [you: review]** Add a "Lab design contract" section to `docs/authoring.md`: the blocks, the
   levels and the checklist, linked to the best-practices page. Rebuild
   `workshops/assets/template/content/lab/lab1.md` as a worked example of the pattern.
3. **Design sheets. [you: review, the main gate]** Write one page per git-fundamentals lab in
   `docs/plans/lab-overhaul/git-fundamentals.md`:
   - the skills and their levels;
   - the warm-up questions;
   - each prediction, with its answer;
   - the decide and modify tasks;
   - check questions, with the misconception behind each wrong answer;
   - hint tiers;
   - break-fix setup;
   - exit prompts;
   - what gets cut.

   Agreeing on these before writing is what keeps the rewrite from drifting.
4. **Rewrite labs 1–5, one lab per commit.** For each lab:
   - Update every piece in the "touches" table.
   - Run `./dojo git-fundamentals --test 2 --fast` and wait for the `~/.dojo-bot-done` markers. Bots must finish and
     earn every core milestone.
   - Take Playwright screenshots of the lab page (reveals closed and open).
   - Run `dojo prep N` from a fresh account and confirm the state.
   - `./dojo stop`.
5. **Slides, cheat-sheet and facilitator guide.** While the user is reviewing slides on a running stack, leave that
   stack alone: don't stop or restart it. Restructure the deck, run
   `workshops/assets/slide-overflow.sh git-fundamentals`, and write a new run-of-show (block order; timings marked as
   guesses).
6. **Student walk-through. [you]** Do a full pass as a student in a browser, both as a beginner and through the fast
   lane. Leave the stack up for it and stop it afterwards.
7. **Retro and timing. [you: decision]**
   - Fold the lessons into the contract.
   - Decide LO-D2: one session, two, or trims.
   - Record the outcome in `RELEASES.md`.
   - Order the next workshops in the roadmap. Proposed order: tofu-basics, vault-fundamentals, dns-as-code,
     cert-autorenewal, cloud-policy-as-code, then the CTF series (move on-page hints behind reveals or `dojo` hints;
     add a debugging routine; add a human-factors challenge).
8. **Pass 2: tooling.** Built 2026-12-12 on the branch (details in `docs/plans/lab-overhaul/pass2.md` and RELEASES):
   - done: checks that teach (P1); `dojo sensei hint` tiers and the stuck-radar flag (P2, P5); prediction box (P4);
     check-solve-check bot steps for c1, c2 and the capstone (P3); `quiz` module with a Quiz tab (P6); class progress
     grid inside the achievements admin tab, so no `engine/` edit (P7); the existing class board covers P8;
   - built after: `dojo sensei explain <command>` from a per-command table (`sensei/commands.json`); not built: solve scripts for the other
     workshops' challenges; a `quiz/questions.json` for each later workshop.
9. **Verification [you], next.** Before tofu-basics: hand review of Labs 1-8 (LO6), stopwatch dry run (LO7), the
   real `nano`/`vim` `rebase -i` flow, and a browser look at the new Pass 2 pieces: prediction boxes, `dojo quiz
   pre/post` typed by hand, the Quiz tab, the progress grid, `dojo sensei hint`, the radar's last-hint flag, the Sensei tab's missed-question and hint-use cards, `dojo sensei topics`/`explain`, the Sensei slide (the last before the labs) and Lab 1 "meet Sensei" warm-up.
   Then replace the guessed times (`workshop.env`, READMEs, `docs/workshops.md`, FACILITATOR), and decide the
   deferred nits: time in lab headers (done 2026-12-23, as estimates), splitting Labs 1 and 6 (decided against for now; the dry run decides).

## Done means (per lab)

- [ ] Every block in the pattern is present, or its absence is justified in the design sheet.
- [ ] The level matches the design sheet; no faded step leaks its command outside a hint.
- [ ] `--fast` bots finish and earn every core milestone. Any other valid path in the design sheet also matches.
- [ ] `dojo prep N` reproduces the expected starting state.
- [ ] Code fences are tagged with a language, reveals render, and nothing overflows (screenshot).
- [ ] Student text is still rendered with `textContent` only (no reader change that weakens this).
- [ ] Docs in the "touches" table updated.
