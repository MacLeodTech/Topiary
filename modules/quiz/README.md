# quiz

A short pre/post quiz, so a facilitator can see what a class learned. The same questions run at the start
(`dojo quiz pre`) and at the end (`dojo quiz post`). It is not graded, ranks nobody and never counts toward
completion. Needed to find out whether the lab pattern (predict, decide, modify) teaches more than copy and paste.

- **Questions**: the workshop's `quiz/questions.json` (`{"title", "questions": [{"id", "q", "choices", "answer": index, "why"}]}`).
  A workshop without the file makes the service exit, so list `quiz` in `MODULES=` only where there is one.
- **Student**: `dojo quiz pre|post|status`; `--answers abcd...` gives every answer at once (the bots use it). The pre
  quiz shows only the score. The post quiz shows each answer, the right one and why, and the change since the pre
  quiz. One go per phase; a blank answer counts as wrong.
- **Identity**: the student's own Forgejo token (`~/.git-credentials`), checked with Forgejo, as for `dojo sensei`.
  The port is on the lab network only; nothing goes through the gateway.
- **Facilitator**: the **Quiz** tab (`/quiz-admin/`): average before/after and gain, % right per question (the questions
  that stay low are the ones to reteach), per-student scores, **Let them retake**, and a CSV export.
- **State**: `/data/quiz.json` on the `quiz_data` volume (`./dojo stop` removes it).
- Stdlib only. Tests: `cd modules/quiz && python3 -B -m unittest test_quiz`.
