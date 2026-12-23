# git-fundamentals: validation walkthrough (everything except the lab prose)

For the hand review (ROADMAP LO6) and the stopwatch run (LO7). It covers what the platform, the services and
the facilitator tools must do around the labs. Whether a lab's wording, predictions and hints teach well is
a separate read; the last section lists only the platform-touching points inside each lab.

**How to use it.** Tick boxes as you go. Write what you saw in the margin, not just a tick. Anything that
differs from "Expect" goes in the issue log at the end (lab, step, what you did, what you saw). Send me the log
and I'll turn it into fixes and re-run the affected bots.

**Evidence legend.** Each section says how much has been checked before you got here, so you know where to look hardest.

| Mark | Meaning |
|---|---|
| bot | the fast bots exercised it locally (`--test N --fast`) |
| unit | unit tests cover it; never seen live |
| live-cli | I ran it by hand in a real terminal on a live stack |
| **never seen** | nobody has looked at it in a browser, or as a human student |

---

## 0. Set-up

### 0.1 Three runs, three purposes

| Run | Command | Use it for |
|---|---|---|
| A. Clean student | `./dojo git-fundamentals` | The beginner pass and the timing run: you alone, no bots. Sections 1 to 8 and 11. |
| B. With a class | `./dojo git-fundamentals --test 3` (demo pacing, bots move slowly like people) | The facilitator views with live data: board, radar, Sensei PR queue, quiz averages. Section 9. |
| C. Fast bots | `./dojo git-fundamentals --test 2 --fast` | A regression check after any fix. Both bots write `~/.dojo-bot-done`; wait on that. |

Stop with `./dojo stop` after each run (it wipes every volume, so each run starts fresh). Keep one stack up
while you work through a section; do not restart it between steps unless the step says to.

### 0.2 Logins (default profile, checked locally)

| Who | Where | Username / password |
|---|---|---|
| Class login (the portal) | `/login` | `student` / `student` |
| Facilitator | `/login` | `admin` / `admin` |
| Terminal account | assigned after login (`student01`) | no password needed inside the terminal |

`student123` is only the terminal account password and `dojo-admin` belongs to the `home` profile; neither is the
portal login. If a login fails, run `./dojo config git-fundamentals` and look at `TTYD_PASSWORD` and
`FACILITATOR_PASSWORD`.

### 0.3 Two browser profiles

Use two profiles (or a normal and a private window). One is logged in as the facilitator at `/admin`, one as the
student at `/`. Cookies are shared inside a profile, so a single window cannot be both.

### 0.4 What to have open

- A timer you can lap (phone stopwatch is fine). Section 11 has the log.
- Browser dev tools **Console** open on the student window. Any red error, or a request that fails
  (Network tab, red rows), goes in the issue log even if the page looks fine.
- A plain text file for the issue log.

### 0.5 Start-up checks (Run A)

- [ ] `./dojo git-fundamentals` ends with the stack ready and prints the URL; no warnings about a manifest, a tab or a card.
- [ ] `podman ps` shows these healthy: `forge`, `terminal`, `allocator`, `gateway`, `sensei`, `quiz`, `achievements`, `feedback`, `presentation`.
- [ ] `/login` loads and the student login works; the wrong password is refused with a clear message, not a blank page.
- [ ] Facilitator login lands on `/admin` with every tab listed in section 8.

---

## 1. The portal and the reading surfaces (student window)

Evidence: **never seen** by a person; a scripted browser pass found no hint leaks and no mobile overflow.

### 1.1 Portal home (`/`)

- [ ] Cards: VS Code (or Terminal), Terminal, Forgejo, Slides, then Leaderboard and Feedback, plus the workspace card. Each opens. The labs are reached from the Slides area (the labs index), not from a card of their own: note whether a student can find the labs without being told.
- [ ] Every card's page loads inside the portal without a "refused to connect" frame, and no console error.
- [ ] The score widget (achievements) shows 0 for a new student and does not overlap other content.
- [ ] Refreshing keeps you logged in; opening `/` in a private window asks for login.

### 1.2 Slides (`/slides/presentation.md`)

- [ ] Open at slide 1 and walk to the end with the arrow keys. Note any slide that overflows, clips, or has unreadable code.
- [ ] **"Stuck? Sensei is in your terminal"** (the last slide before the labs, after "These labs ask you to think"): the code block fits 16:9, no horizontal scrollbar, the longest line is not clipped (it was close to the edge).
- [ ] The "These labs ask you to think" and Sensei slides close the talk; the "Session 2 opener" and "Before you go" slides exist (FACILITATOR depends on these names).
- [ ] Code colouring: bash commands and flags are coloured; `text` blocks are plain.
- [ ] Presenter keys work (`F` for full screen, `P` for notes if enabled). Print/PDF view is not needed.
- [ ] Open the same URL on a phone-width window (375px): readable or at least not broken.

### 1.3 Lab reader and the lab index

- [ ] The labs index lists Labs 1 to 8, in order. **The times agree everywhere a student can see them**: each lab's header, the table on the `labs.md` slide, `lab/README.md` in the terminal, and the labs index page. (`labs.md` still had the old 25 and 8 minutes until now; check for any other stale copy.) Labs 7 and 8 are marked optional.
- [ ] Open each lab: the page renders, headings link, there is no raw Markdown or HTML visible, and the `<!-- dojo-reveal -->` markers are not shown as text.
- [ ] **"Short on time?" boxes**: each of Labs 1 to 8 has one under its fast lane. Follow it once in a lab you have not done: the steps it names are enough to earn every core milestone for that lab (Labs 1 to 6; 7 and 8 have no core milestones), and nothing it skips is needed later.
- [ ] **Pair-up prompts**: Lab 1's check question and every Decide task say "Pair up" before the answers; FACILITATOR's *Running the thinking moments* table names the question to ask afterwards. Does the table match what happened in the room?
- [ ] **Reveals**: every "Hint", "What you should see" and "Compare your line" block is closed on load, opens on click, and closes again.
- [ ] **No hint leaks**: with every reveal closed, read the whole lab. No faded step (Level L2/L3) shows its exact command outside a reveal. This is the main thing a script cannot judge.
- [ ] **Prediction boxes**: where a step says "Predict", a text box appears. Type something, reload the page: the text is still there. Open the reveal: your text stays and the answer shows. Open the same lab in a second tab: the box is independent per lab and per step.
- [ ] Code fences have a copy button. Click it, paste into the terminal: the text is exact, with no stray prompt characters or smart quotes.
- [ ] Syntax colouring (Prism) works in `bash`, `yaml`, `text`; nothing is white-on-white.
- [ ] Tables, callouts and the `> **Starting here?**` and `> **Fast lane.**` boxes render as boxes, not as quoted text.
- [ ] Anchors: the fast-lane links ("jump to the decide task") land on the right heading.
- [ ] The lab reader has no Start or Reset buttons (a CLAUDE.md rule).
- [ ] Phone width (375px): no horizontal scroll on any lab. Zoom to 200%: still usable.
- [ ] `cheat-sheet.md`, `tmux-guide.md` and `zellij-guide.md` open and render.

### 1.4 What a student should never see

- [ ] No other student's name or work in the lab reader.
- [ ] No facilitator page reachable by the student account: while logged in as the student, open `/admin`, `/sensei-admin/`, `/quiz-admin/`, `/achievements-admin/`, `/feedback-admin/`. Expect a refusal or a login prompt each time, not content.

---

## 2. The terminal

Evidence: bot and live-cli; the terminal flavours and the pane layout are **never seen** by a person this round.

- [ ] Open the terminal tab as `student01`. It starts in `~` or `~/lab` and the prompt is readable.
- [ ] **Flavour.** `dojo.toml [terminal] flavor` is `code-server` (VS Code plus tmux) or `zellij`. Check whichever you run, and the other once if you can (`flavor` in `dojo.local.toml`, then `./dojo restart`).
  - [ ] VS Code: the explorer is on the left, the terminal panel works, `Ctrl+S` saves, `e roster/team.yaml` opens the file.
  - [ ] tmux (`Ctrl+b %` splits): the cheat sheet beside your work, as the lab README says.
  - [ ] zellij: panes and the floating Sensei pane (section 5.9).
- [ ] Copy and paste in the terminal: `Ctrl+Shift+V` pastes; `Ctrl+C` interrupts. This is what the Sensei answer tells students, so confirm it is true in your browser.
- [ ] `dojo` with no arguments lists the subcommands: `check`, `challenge`, `prep`, `sensei`, `quiz`, `fix-terminal`. Anything missing or showing an old name (`dojo-check`, `lab-prep`) is a bug.
- [ ] `dojo fix-terminal` restores the layout after you close a pane.
- [ ] Git is set up: `git config user.name` and `user.email` are set, and `git push` works without asking for a password (token in `~/.git-credentials`, mode `0600`).
- [ ] No internet from the terminal (`curl -m 3 https://example.com` fails) and no `docker`/`podman`.
- [ ] Close the browser tab, reopen the terminal: your session and files are still there (tmux survives a refresh).
- [ ] The prompt banner, VS Code message and zellij pane for Sensei replies: section 5.8.

### 2.1 `dojo prep N` for every lab

Run each from a fresh clone state and from after a previous lab. Evidence: bot.

| Command | Expect | Check |
|---|---|---|
| `dojo prep 2` | Sample repo cloned to `~/lab/sample-training-repo`, on `main` | [ ] |
| `dojo prep 3` | same, ready for stash | [ ] |
| `dojo prep 4` | the practice repo `lab-history` built, with case INC-204 | [ ] |
| `dojo prep 5` | repo ready for the conflict | [ ] |
| `dojo prep 6` | repo ready for merge, rebase, cherry-pick | [ ] |
| `dojo prep 7` | repo ready for `rebase -i`, plus the teammate clone | [ ] |
| `dojo prep 8` | `~/lab/toolkit` scaffold | [ ] |
| `dojo prep 1` | Accepted (Lab 1 starts from nothing; the lab says there is nothing to prepare) with a sensible message | [ ] |
| `dojo prep 0`, `dojo prep 9`, `dojo prep abc`, `dojo prep` | The usage line (`dojo prep <lab>  (1-8)`), not a stack trace | [ ] |
| run `dojo prep 3` twice | Safe to repeat; nothing is lost that you wanted | [ ] |

- [ ] Starting Lab 5 or Lab 6 straight after `dojo prep N`, with Lab 1 never done, works (FACILITATOR says "labs 2 to 8 do not depend on Lab 1").

---

## 3. Achievements (the score, the toasts, the certificate)

Evidence: bot (28 of 28 for the expert bot); the screens are **never seen**. This is the section most worth doing slowly, because bots run the milestone commands by script and a person types them differently.

### 3.1 Milestones fire when a person does the step naturally

Do each lab's steps by hand and watch the widget or toast. 28 core milestones count toward the certificate (Labs 1 to 6 and the post-quiz); the rest are bonus.

| Lab | Core milestones (title: what triggers it) | Bonus | Seen? |
|---|---|---|---|
| 1 (10) | Cloned Around: `git clone` · Branching Out: `switch -c` or `checkout -b` · Read Before You Commit: `diff` or `status` after an edit · Commit to the Bit: `commit` · Pushed It Real Good: push of a non-`main` branch · Pull Request Pending: PR opened · Tidy Desk: `fetch --prune` · Deleted Without Regrets: `branch -d` · Merged, Baby!: PR merged · Wrong Branch, Right Fix: `reset --hard` on `main` or `branch -f main` | Under the Hood (`cat-file -p`), From Scratch (`init`) | [ ] |
| 2 (3) | The Undo Button: `restore <file>` · Never Mind: `restore --staged` or `reset` · Ignorance Is Bliss: writes `.gitignore` | Out of Sight (`rm --cached`), Surgical Strike (`add -p`), Second Thoughts (`--amend`) | [ ] |
| 3 (2) | Hide the Evidence: `stash` · Back From the Dead: `stash pop` or `apply` | Pick a Stash (`stash@{N}`) | [ ] |
| 4 (4) | Historian: `log` with a filter flag · Crime Scene Investigator: `show` · The Blame Game: `blame` · Spot the Difference: `diff a..b` or `log a..b` | Pickaxe (`-S`/`-G`), Flag Planter (`tag`), Time Tourist (detached HEAD), Binary Detective (`bisect`) | [ ] |
| 5 (4) | Conflict Zone: a merge exits non-zero with a conflict · The Peacemaker: `commit` completes the merge · Time Traveller: `revert` · Nuclear Option: `reset --hard` on a branch other than `main` | Memory Lane (`reflog`) | [ ] |
| 6 (4) | Join Forces: merge succeeds on a non-`main` branch · Replay: `rebase <branch>` · Cherry Picker: `cherry-pick` · Reconciled: `pull --rebase` or `--no-rebase` | Rebase Rescue (`rebase --continue`) | [ ] |
| Wrap-up (1, required) | Show What You Learned: `dojo quiz post` completes (exit 0). A failed or repeated attempt, and `dojo quiz pre`, do not count. The certificate needs this one whatever the percentage | none | [ ] |
| 7 (0) | none are core | Spring Cleaning, Fixer Upper, Auto Pilot, Rewind, On a Lease, Stale Info | [ ] |
| 8 (0) | none are core | Shortcut, Second Desk, Repo in a Repo, Fill It In, Gatekeeper, Travelling Light, Only What I Need, Sweep Up | [ ] |

Things to confirm while you do it:

- [ ] **Each milestone fires when you type the lab's command and not before.** A trigger that fires early (for example "Read Before You Commit" after a bare `git status` with no edit) is a loose rule; a trigger that never fires is a broken one. Record the exact command you typed for any miss.
- [ ] **Do it the other valid way** where the lab offers two (`git switch -c` and `git checkout -b`; `reset` and `restore --staged`; `pull --rebase` and `--no-rebase`). Each should count.
- [ ] **A failing command does not award.** Run `git commit` with nothing staged (exit 1): no "Commit to the Bit".
- [ ] **A typo then the right command** still awards once, and awards only once on repeats.
- [ ] A toast pops up when a milestone is earned, is readable, and goes away on its own. Two milestones at once do not hide each other.
- [ ] The score widget updates without a page reload (within a few seconds).
- [ ] The two Lab 5 achievements are told apart: Time Traveller (`revert`, core) and Memory Lane (`reflog`, bonus; renamed 2026-12-23 because both were called Time Traveller).
- [ ] Funny "moments" (for example "Lost in Translation" on `fatal: not a git repository`) pop on the right trigger and never on a normal command.

### 3.2 `dojo check`, `dojo challenge`, and the bonus challenges

- [ ] `dojo check` with no argument shows your score and the available challenges.
- [ ] **Challenge c1 (The Hotfix)** at the end of Lab 1: `dojo challenge start c1` builds `~/lab/challenge-repo`; `dojo check c1` before you solve it fails with a message that tells you which part failed (checks that teach), not just "no".
- [ ] `dojo check hint c1` gives a hint and does not give the answer.
- [ ] Solve it, `dojo check c1` passes and the score rises; run it again, the score does not rise a second time.
- [ ] `dojo challenge reset c1` deletes the repo and starts again (and warns it loses uncommitted work).
- [ ] **Challenge c2 (The Detective, Lab 4)** and the **capstone (The Great Merge, Lab 5)**: same steps as c1.
- [ ] Challenge text does not appear in `dojo sensei ask` results (the index skips challenge sections on purpose). Try `dojo sensei ask "the hotfix"`.

### 3.3 Leaderboard, wall, certificate (student side)

- [ ] **Leaderboard card** (`/achievements/`): your row, score and rank are right; other students' pseudonymous names show, not their usernames.
- [ ] The class board refreshes by itself.
- [ ] **Certificate** (`/achievements/certificate`): not available below 80% (23 of 28), and **not available without the post-quiz even at 100% of the rest**. Test both: earn 27 milestones but skip `dojo quiz post` and check the page says "You must also earn: Show What You Learned" (the widget on the landing page says the same); take the quiz and check the certificate unlocks. The certificate shows the student's name correctly and prints cleanly.
- [ ] The wall page (`/achievements/wall`, a room-wide "wall of shame" of funny moments) loads for a signed-in student and shows only what a student should see about others.
- [ ] No page shows another student's real username or terminal output.

---

## 4. Sensei: the teaching surfaces (the class helper)

Evidence: unit (98 tests) and live-cli for each command; the facilitator cards are **never seen** in a browser. Run these in the terminal tab (Sensei reads the tmux screen for `why` and `explain`).

Use real student wording. Where I give a sentence in quotes, type it, then try your own version.

### 4.1 Taught up front

- [ ] The Sensei slide (last before the labs) shows the commands; the Lab 1 **"Warm-up: meet Sensei"** runs `topics`, `ask`, `explain`, `hint` in that order and the commands all work as the warm-up says.
- [ ] The warm-up's questions and reveal table make sense to someone who has never used Sensei. Time it; it is new in Lab 1 and the likeliest cause of Lab 1 running long.

### 4.2 `ask`

- [ ] `dojo sensei ask "what is a branch"` returns a short answer, then "More in the labs" pointers.
- [ ] Wording variants reach the right answer: "how do I undo my last commit", "I committed on main by mistake", "how do I hide a file from git", "who changed this line", "what does HEAD mean".
- [ ] **Everyday questions**: "what do I do next", "how do I paste in the terminal", "I missed the last lab", "my terminal is frozen", "which folder am I in", "how do I edit team.yaml", "what does ls do", "I closed my tab", "what can sensei do". Each should answer, in plain words.
- [ ] **Not stolen by the everyday answers**: "how do I copy a commit to another branch" must go to cherry-pick, "my branch is behind origin" to pull, "how do I delete a file from git" to the git answer.
- [ ] **Lab-aware**: with progress inside Lab 5, ask "how do I undo an edit". The Lab 5 section is listed first and tagged `(your lab)`; other labs' sections still appear.
- [ ] Gibberish ("zebra kubernetes ingress") gives an honest "I couldn't find that", offers `topics` and `hand`, and shows "Did you mean" titles when a close one exists.
- [ ] A prediction answer never leaks: ask for something a "What you should see" reveal contains. The reveal text must not come back.
- [ ] The answer renders (glow or plain) without escape codes or broken tables.

### 4.3 `explain`

- [ ] `dojo sensei explain git rebase -i HEAD~3` shows what it does, each flag, and "To undo".
- [ ] A command the table lacks (`explain git frobnicate`) says so.
- [ ] **No arguments**: run `git status`, then `dojo sensei explain`. It reports "your last command was: git status" and explains it. Also try after a compound line (`cd ~ && git status`), and after `clear` (expect "I couldn't find a command above that").
- [ ] Outside the terminal tab (no tmux) the message tells you to type the command.

### 4.4 `why`

Trigger each error for real, then run `dojo sensei why` straight after:

| Cause it | Expect it to recognise |
|---|---|
| `git push` on a new branch | no upstream branch |
| push to `main` | protected branch |
| a push rejected after someone else pushed | the remote has commits you don't |
| a merge conflict | merge conflict |
| `git switch` with a dirty file | uncommitted changes in the way |
| `git pull` when branches diverged | diverged branches (Lab 6) |
| `git pull --rebase` with an unstaged edit | rebase or pull refused |
| `git push --force-with-lease` after a teammate pushed | stale lease (Lab 7) |
| a hook that blocks your commit | hook stopped your commit (Lab 8) |
| `git stash pop` that conflicts | stash pop hit a conflict |
| a command that doesn't exist | command not found |

- [ ] Each is recognised with a cause and a fix, and points at the right lab section.
- [ ] An error it does not know says so and suggests `hand`. Check the Sensei tab afterwards: it should appear under "Questions Sensei could not answer".

### 4.5 `topics`, `check`, `status`

- [ ] `topics` lists answers, commands and errors; the list is not empty and reads sensibly.
- [ ] `check` lists the current lab's milestones, which are done, and the step each needs. It matches what the leaderboard says.
- [ ] After finishing every core step, `check` says everything is done.

### 4.6 `hint`

- [ ] `dojo sensei hint` with no number lists the current lab's goals that have hints.
- [ ] `hint 1` three times gives three tiers: a nudge, then the steps, then the exact command; the fourth call says that was the last.
- [ ] The tier you reached is remembered after you close the terminal and come back.
- [ ] The hint text equals the lab's own Hint 1/2/3; Sensei never gives more than the page does.
- [ ] `hint --lab lab1` works when the lab can't be guessed.

### 4.7 Raising a hand (`hand`, `inbox`)

- [ ] `dojo sensei hand "I can't push"` says your hand is up. In the facilitator window the request appears in **Raised hands** with your message, your last screen of output, and Sensei's own guess.
- [ ] Reply from the facilitator tab. It reaches the student: `dojo sensei inbox` shows it.
- [ ] Limits: a 4th open request is refused (three at most), and two inside 20 seconds are refused with a clear message.
- [ ] Mark one done in the tab; it leaves the open list.

### 4.8 Replies pushed to the student

- [ ] Prompt banner: after a facilitator reply, the next prompt (within a few seconds) shows a banner once, not repeatedly.
- [ ] VS Code flavour: a message with a Reply button appears.
- [ ] Zellij flavour: a floating pane appears and can be dismissed.

### 4.9 Sensei reviews the Lab 1 roster pull request

Evidence: bot. The behaviours below involve real merges, so check them by hand.

- [ ] Add yourself to `roster/team.yaml`, push a branch, open a PR. Within about 5 seconds Sensei comments and merges it ("rubber-stamped").
- [ ] **Milestone "Merged, Baby!"** fires after the merge.
- [ ] A PR that edits something else, removes someone, or adds two names is **not** merged. Sensei comments why, once. The PR appears flagged "needs you" in the facilitator tab. Push a fix: it is picked up.
- [ ] **Stale branch**: with two students merging near the same time, the second PR is brought up to date by Sensei (a merge commit on the student's own branch), and `git branch -d` works afterwards.
- [ ] `dojo sensei status`, `review`, `approve` behave as their help text says (relevant to dns-as-code; here just confirm they don't crash).

---

## 5. The quiz (pre and post)

Evidence: bot (pre 1/10, post 10/10 by script), unit; typing it interactively and the Quiz tab are **never seen**.

- [ ] `dojo quiz pre` asks 10 questions one by one. Typing a letter, an invalid letter and a blank each behave sensibly (blank counts as wrong, an invalid one re-asks or says so).
- [ ] After the pre quiz it shows only the score, not the answers.
- [ ] A second `dojo quiz pre` is refused (one go per phase).
- [ ] `dojo quiz status` shows pre and post.
- [ ] Run `dojo quiz post` after a lab: it shows each answer, the right one, why, and the change since pre.
- [ ] Questions read clearly with no "none of the above" traps; the correct choice is not always the same letter.
- [ ] **Quiz tab** (facilitator): average before and after, gain, % right per question, per student scores. The questions that stay low are the ones to reteach: check this reads as useful, not noisy.
- [ ] **Let them retake** resets that student's phases and they can answer again.
- [ ] CSV export opens and has one row per student.

---

## 6. Feedback

Evidence: live service call; the form is **never seen**.

- [ ] The Feedback card opens a form with the rating questions and a comment box.
- [ ] Submit with ratings only, comment only, and both: each is accepted; submit nothing: refused with a message.
- [ ] Submit twice: the second replaces the first (the service keeps one answer per student).
- [ ] Facilitator **Feedback** tab shows counts, means, and the comments; the comment text is shown as text (type `<b>x</b>` in a comment and confirm it displays literally, not bold).
- [ ] JSON and CSV exports download and open.

---

## 7. The student's safety rails

- [ ] **Student-controlled text is never executed.** Put `<script>alert(1)</script>` and `<img src=x onerror=alert(1)>` into: a roster name, a Sensei `hand` message, a Sensei `ask` question that misses, a feedback comment. View each in the facilitator tabs. Expect literal text and no alert.
- [ ] **Identity**: `dojo sensei`, `dojo quiz` and `dojo check` work only for the logged-in terminal's own token. A request with no token is refused (`curl` the service from inside the terminal without `Authorization`: expect 401).
- [ ] Students cannot reach the services' admin pages (section 1.4).
- [ ] One student's `dojo sensei hand` does not appear in another student's inbox.

---

## 8. The facilitator workspace (`/admin`)

Evidence: all tabs load behind the gateway (live-cli); the contents are **never seen** in a browser.

### 8.1 Every tab loads and frames

- [ ] Tabs present: Roster, VS Code (or Terminal), Forgejo, Slides, Sensei, Quiz, Achievements, Feedback. A tab that is blank, refuses to frame, or shows the student login is a bug.
- [ ] The status strip shows Sensei, Quiz, Achievements, Feedback green. Stop one container (`podman stop workshop_quiz`) and the strip turns red for it; start it again and it recovers.
- [ ] The facilitator can reach everything a student can: the lab, slides, the student's terminal, Forgejo.

### 8.2 Roster

- [ ] Shows every student and their state.
- [ ] Any per-student reset offered works and warns before destroying work ("Achievements: challenge progress", "Also clear their achievements and score").

### 8.3 Sensei tab (new cards: never seen)

- [ ] **Raised hands** lists open requests first, with message, screen and reply box.
- [ ] **Pull requests** shows each roster PR, its state, and the "N need you" line; "Merge anyway" works and is the only override.
- [ ] **Questions Sensei could not answer**: miss a few `ask` questions as different students. They are grouped under the lab the student was on, ranked by how many students asked. (Lab grouping was empty in my live test because the bot had finished every step; check that it fills in for a student mid-lab.)
- [ ] **Draft answers from these** button: click it. A box fills with JSON with `answers`, `patterns` and `commands`. Each draft has an empty `markdown` or `explain`. Copy it, finish one answer, paste into `workshops/git-fundamentals/sensei/answers.json`, `./dojo restart sensei`, and ask the same question: it now answers. Left unfinished, a draft changes nothing for students.
- [ ] **Where the class needs hints**: after a few `hint` calls it lists the goals, "N asked, M reached the last hint".
- [ ] **Stuck radar**: a student with a run of failing commands, or busy but no new milestone for 10 minutes, or quiet, appears with a reason. Anyone who asked for a last hint is flagged for 15 minutes. Finished students are not listed. (Needs Run B, or you playing a stuck student.)

### 8.4 Achievements tab

- [ ] **Class progress by lab**: one row per student, one column per lab, counts match section 3.1.
- [ ] **Award points**: give a student points with a reason; their score changes and the **Log** records who, when, why.
- [ ] **Challenge checks** lists attempts and results.
- [ ] Exports: scores and unlocks (JSON and CSV) download and open.

### 8.5 Quiz and Feedback tabs

- [ ] As sections 5 and 6.

---

## 9. With a class (Run B: `--test 3`)

The bots are peers. You are `student01`. Evidence: bot, but mostly **never seen** by a person.

- [ ] **Branch names**: your branch and the bots' (`testuserN/roundX-...`) never collide; if you pick the same name as someone else on the shared server, the push is refused with a message a student can act on. (This two-student collision is untested.)
- [ ] **Roster PRs**: all three bots and you add yourselves to the same file. Sensei merges them one at a time, resolves stale branches, and nobody's entry is lost. Open `roster/team.yaml` on `main` at the end: every name present, once.
- [ ] **Leaderboard**: ranks update as bots earn milestones; your name is distinguishable; ties are shown sensibly.
- [ ] **Radar and hands**: raise your hand while bots work; the request is not lost in the noise.
- [ ] **Load**: with three bots and you, the terminal and portal stay responsive (no multi-second stalls on typing or page loads).
- [ ] Peer review in Lab 1/Lab 3 style steps (if any ask you to look at someone else's PR) works when the other person is a bot.

---

## 10. Resilience

- [ ] `./dojo restart sensei` mid-lab: your tier of hints, the missed-question list and your Sensei commands carry on (state is saved to `sensei_data`).
- [ ] `./dojo restart` (whole stack, keeps volumes): your terminal files, repos, score and quiz are still there; the portal comes back.
- [ ] Browser refresh in the lab reader keeps your prediction text; refresh in the terminal keeps the session.
- [ ] Re-running `dojo prep N` or `dojo challenge start c1` does not make a mess when you have partial work.
- [ ] Kill a long-running command (`Ctrl+C`), close the pager (`q`), leave an editor: no stuck state afterwards.
- [ ] Sensei gone (`podman stop workshop_sensei`): `dojo sensei ask` says it cannot reach Sensei plainly, and the rest of the lab still works.
- [ ] Achievements gone: commands still work; milestones that fired while it was down are caught up after it returns (the sweep). Check the score afterwards.
- [ ] `./dojo stop` removes everything: `podman ps` is empty and `podman volume ls` shows no `engine_` volumes left.

---

## 11. Timing (the stopwatch run)

Time Run A as a first-time student, reading everything, doing the predictions honestly. Record per lab:

| Lab | Header estimate | Fast lane? | Start | End | Actual (min) | Where you stalled | Longer than claimed? |
|---|---|---|---|---|---|---|---|
| Talk (slides 1 to the lab hand-off) | ~30 | n/a | | | | | |
| 1 | ~30 | | | | | | |
| 2 | ~16 | | | | | | |
| *Session 1 total (target ~80)* | | | | | | | |
| Session 2 opener | ~5 | n/a | | | | | |
| 3 | ~12 | | | | | | |
| 4 | ~25 | | | | | | |
| 5 | ~20 | | | | | | |
| 6 | ~20 | | | | | | |
| *Session 2 total (target ~90 with close)* | | | | | | | |
| 7 (optional) | ~25 | | | | | | |
| 8 (optional) | ~25 | | | | | | |

Also note: the Lab 1 Sensei warm-up on its own; the longest single step in each lab; and whether Labs 1 and 6 should be split or trimmed (the deferred decision). Once these are real, send them to me and I'll replace the guesses in the lab headers, `lab/README.md`, `FACILITATOR.md`, `workshop.env` and `docs/workshops.md`.

---

## 12. Platform-touching points inside each lab (not the prose)

The only lab content to read here is where the lab leans on a service. The wording of everything else is the general read.

| Lab | Check |
|---|---|
| 1 | The warm-up and the Sensei slide agree with what Sensei actually does. Step 7: the PR link in the push output works. Step 9 break-fix: the milestone fires. The "Your own machine" section: `git init`, `git remote add`, `git config` in `~/lab/scratch` leave the sample repo alone, and `rm -rf ~/lab/scratch` cleans up. The `~/.git-credentials` bonus shows mode `-rw-------`. |
| 2 | `git add -p` works in the terminal (interactive prompts survive tmux). The secret-in-a-file section: ignoring does not untrack a tracked file; students see the difference. |
| 3 | The Decide task: the WIP-commit and new-branch options (bot now covers them) clean up as the lab says (`git reset HEAD~1`, `git branch -D wip`). The two-stash modify: `stash@{1}` quoting works in the shell you use (zsh may need quotes). |
| 4 | `dojo prep 4` builds the practice repo; the five case questions are answerable only from it. `git bisect` run, then `bisect reset`. Detached HEAD: students are told how to get back. The bonus c2 does not leak. |
| 5 | Conflict markers show up in the editor you use. The reflog recovery finds the commit that `reset --hard` lost. The pushed-typo break-fix uses `revert`, not `reset`. |
| 6 | The diverged pull: `git pull` without a setting prints the "divergent branches" hint, and `dojo sensei why` recognises it. Rebase conflict then `rebase --continue`. |
| 7 | **Real `nano` or `vim` for `git rebase -i`**: the todo file opens, the edit takes, the squash message editor opens next. The bots bypass the editor, so this is the one flow never actually typed. `--force-with-lease` against the teammate clone shows the "stale info" rejection. |
| 8 | Alias, worktree and submodule land under `~/lab/toolkit` and the cleanup removes them and `alias.lg`. The hook blocks a commit containing `DO NOT COMMIT`, then `--no-verify` skips it. Shallow and sparse clones work against the local Forgejo. |

---

## 13. Issue log

Copy this block per problem.

```text
#  : 
Where        : (lab / step / page / command)
Did          : 
Expected     : 
Saw          : (paste the output, or a screenshot path)
Severity     : blocks a student | confusing | cosmetic | idea
Repeatable   : always | sometimes | once
```

Severity guide: *blocks a student* is a step they cannot get past or a score that does not count; *confusing* is
wording or behaviour that would make a beginner stop and ask; *cosmetic* is layout or colour; *idea* is not a defect.

## 14. What to send back, and what happens next

- Send the issue log, the timing table, and which sections you did not get to.
- I fix in this order: blocks-a-student, confusing, then the rest. After each batch I re-run Run C (fast bots) and the unit tests, and tell you what was and was not re-checked.
- When the timings are real I update every place that holds the guessed times.
- Once you are happy, the tofu-basics overhaul (LO8) starts from this pattern. I will not start it before you say so.
