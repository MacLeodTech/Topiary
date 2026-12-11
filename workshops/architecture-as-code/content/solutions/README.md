# Solutions (used by `dojo prep`, never shown in labs)

`dojo prep N` lays down `lab1/` .. `lab(N-1)/` in order (later wins), so a late student starts lab N from the
end state of lab N-1. Each `labK/` holds the files as they stand at the END of lab K, relative to the repo root.

| Dir | State |
|---|---|
| lab0, lab1 | nothing: the fork and a read-only look around |
| lab2 | a finished model that passes `calm validate` and enforce.py (`architecture/architecture.json`) plus `src/`, `compose.yaml` and a canned `tests/fixtures/orders-plan.json` it describes, taken from the governance test fixture. WP5 replaces this with the real lab 2 answer |
| lab3 .. lab10 | empty placeholders: WP5 (3-6), WP6 (7, 8), WP7 (9), WP8 (10) fill them as their labs are written |
