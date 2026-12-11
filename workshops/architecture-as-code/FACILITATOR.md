# architecture-as-code: facilitator guide

The technical reference is [`README.md`](README.md). About 3½ hours: a 30 minute talk (25 slides, speaker notes in
`content/slides/presentation.md`), then Labs 0-10 (about 3 hours, 25 minutes for the longest).

## Before the session

1. `./dojo setup` if there is no `.env`; set `PUBLIC_BASE_URL`, `GATEWAY_TOKEN`, `STUDENT_COUNT`.
2. **Terminal flavour must be `code-server`** (`[terminal] flavor = "code-server"` in `dojo.toml`). The Zellij flavour has no
   editor, so Mermaid diagram previews (Labs 1, 2, 6) show as text.
3. `./dojo architecture-as-code`. Wait for **Forgejo**, **Terminals**, **Slides**, **Dojo Cloud** and the runner pool
   to go green in the `/admin` status strip. The start hook creates the `security-team` org and its
   `aac-governance` repository (branch-protected) before any student arrives.
4. Rehearse with the fast bots before the class: `./dojo test architecture-as-code -n 2` (stops the stack when done).
   Rehearse as a student in a private window: Labs 0, 2 and 7 at least.
5. Check the facilitator view: `/admin` has Roster, VS Code, Terminal, Forgejo, Slides and the Dojo Cloud tab.

## Running the talk

Open `/slides/presentation.md`. Say the limits out loud, they are on the slides:

- **A model is a description.** Valid is not the same as true. Labs 7-9 close the gap in three steps: gate it in a pull
  request, bind it to the code, compare it with the cloud.
- **Who owns the gate (Lab 7).** The controls live in the separate `security-team` org and CI clones them fresh, so a
  student cannot weaken them. The workflow runs from the student's own fork, and the fork's owner can edit it (`|| true`).
  Lab 7 section 5 has them try it. A green check means "your own gate passed", not "security signed off". Real teams add
  a review rule for `.forgejo/` or an org-run workflow; this pack does not set that up.
- **Two container groups only.** `web` and `api` are deployed per student in Dojo Cloud (Lab 9); every other node is
  modelled only. Labs never create a third group.

## During

- Pair people who write code with people who do not in Labs 1 to 3. JSON is the main bounce risk.
- **Read the path, not the message.** Lab 3's point. `dojo sensei why` explains the validator errors that students meet
  (`must be equal to constant`, `Mapped file does not exist`, `must have required property`, `Direct URL loading is
  restricted`, `pattern-has-nodes-relationships`).
- Watch for: running `calm` outside `~/lab/architecture-as-code` or without `-u governance/url-map.json`; a missing
  `governance/` (`dojo prep 0`); in Lab 7 a pull request with no check yet (wait about 10 seconds; runners queue when
  everyone pushes together); a merge `405`, which is the gate working; Lab 9 applies are real `tofu apply`s, so expect
  Dojo Cloud to be busy when everyone starts at once.
- Lab 10 is the capstone: a pattern passes while a bypass route exists. Let them find it with `tools/paths.py` before
  you explain.
- Lagging student: `dojo prep N` brings them to the start of lab N. It never runs destroy.
- Achievements (optional): `[general] achievements = true` adds the module. See `ACHIEVEMENTS.md`.

## Gaps to know

- Pre-1.0 upstream: the `calm` CLI is pinned and installed with `--ignore-scripts`; `./dojo test architecture-as-code`
  before each class catches a change.
- Not yet measured at class size (AC-WP10): runner-pool and terminal memory limits are starting values in `workshop.env`.

## After

`./dojo stop` wipes everything, including every deployed container group.
Students keep nothing offline; ask them to copy their model out of the Forgejo fork if they want it.
