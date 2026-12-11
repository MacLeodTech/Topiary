# architecture-as-code

The practice repository for **Architecture-as-Code**. It is seeded into Forgejo as `platform-team/architecture-as-code`
when the workshop starts. In Lab 0 you fork it and work in your fork.

| Path | What it is |
|---|---|
| `architecture/architecture.json` | The model of the orders platform. You build it in Lab 2 |
| `reference/` | A finished model of the lab stack itself, to read in Lab 1 |
| `network/` | The network model of Lab 10 (the capstone): you write the rule and close the bypass |
| `src/` | A little application (`ui`, `api`, `db`) that the controls inspect in Labs 4 and 8 |
| `tools/` | The checks: `enforce.py` (controls against the repository and the plan), `drift.py`, `paths.py`, `add_control.py` |
| `infra/` | OpenTofu for the two deployed parts of the model (`web` and `api`) |
| `tests/fixtures/` | Real `tofu show -json` output from Dojo Cloud, used until you plan your own |
| `check.sh` | One command, the same one CI runs: `./check.sh` |
| `governance/` | The security team's rules. Cloned by `dojo prep 0`, read-only, not committed |
