# Solutions (used by `dojo prep`, never shown in labs)

`dojo prep N` lays down `lab1/` .. `lab(N-1)/` in order (later wins), so a late student starts lab N from the
end state of lab N-1. Each `labK/` holds the files as they stand at the END of lab K, relative to the repo root.

| Dir | State |
|---|---|
| lab0, lab1 | nothing: the fork and a read-only look around |
| lab2 | the finished orders model, `architecture/architecture.json` (8 nodes, 6 connections, the `place-order` flow, `runtime` metadata on `web` and `api`), valid and passing `./check.sh` |
| lab3 | nothing: lab 3 breaks the model and restores it |
| lab4 | the model plus the library controls, and `team-controls/` (the student's own requirement schema) |
| lab5 | `check.sh` checks the baseline pattern by default |
| lab6 | `views/review.md`, the docify template |
| lab7 | nothing: lab 7 changes the model on a branch and puts it back |
| lab8 | the model with a second `SEC-LAYER-01` enforcement entry (the API must not import the UI) |
| lab9 | the model with `tags.data-class` added to the `runtime` metadata of `web` and `api` |
| lab10 | `network/paths-rule.sh` and `network/network.architecture.json` with the bypass closed (nothing later uses it, so `dojo prep` never lays it down) |
