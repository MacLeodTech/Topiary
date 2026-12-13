# Pass 2: tooling

Planned from what Pass 1 on git-fundamentals showed. Do the non-engine items first; the `/admin` view needs the user's OK.

| # | Item | Touches | Why (friction seen) |
|---|---|---|---|
| P1 (done) | Checks that teach: `dojo check` prints one PASS/FAIL line per criterion with the fix | `modules/achievements`, workshop checks | A bare fail gives a stuck student nothing to try |
| P2 (done) | `dojo sensei hint` with three tiers, plus "explain what that did" | `modules/sensei` | Hints now live in lab reveals only; sensei answers are not tiered |
| P3 | Solve scripts with a check-solve-check test per challenge | each workshop's `bots/` | Bots cover the happy path; Decide tasks and check questions are untested |
| P4 (done) | Prediction box in the lab reader (local only, never sent) | `workshops/assets/lab-reader.js` | Students skip "Predict first" with no cost; keep `textContent` only |
| P5 (done) | Stuck radar offers the next hint tier | `modules/sensei` | Facilitators cannot see who is stuck on a hint |
| P6 | Pre/post quiz | new module | Needed to know whether the pattern teaches more |
| P7 | `/admin` class progress view **(engine edit, ask first)** | `engine/` | Facilitator sees milestones per student |
| P8 | Opt-in leaderboard | achievements | Lowest priority |

Open question for P4/P7: the lab reader logs "Unexpected token '<'" console errors on every lab page (a JSON fetch answered with HTML). Not caused by the lab content; find the request first.

Status 2026-12-12: P1, P2, P4, P5 are built (the "explain what that did" half of P2 is now `dojo sensei explain <command>`, a per-command table in the workshop's `sensei/commands.json`). The console error was not reproduced on the lab reader after the batch; only facilitator-only toast 403s appear.

Status 2026-12-12 (second batch): P3, P6, P7, P8 handled. P7 was built inside the achievements module (no engine edit). P8 is the existing board. See RELEASES.
