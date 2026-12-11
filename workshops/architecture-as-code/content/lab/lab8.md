# Lab 8: Enforcement in the repo

**Time:** about 25 minutes. **Goal:** see how a control reaches into the source code (a forbidden pattern and a layer rule), write a new layer rule yourself, plant violations, and watch CI name the file and line.

> **Starting here?** Run `dojo prep 8`. All commands run in `~/lab/architecture-as-code`.

## The idea

A control in the model says *what must be true*. An `enforcement` entry says *how to check it in this repository*. `./check.sh` reads every `enforcement` block in the model and runs it against your files. That is the whole bridge from "the document says the UI never touches the database" to "this line in `src/ui/views.py` breaks it".

| `check` | Fails when |
| --- | --- |
| `forbid-pattern` | a file matching `paths` contains the `regex` |
| `forbid-file` | a file matching `paths` exists |
| `require-pattern` | no file matching `paths` contains the `regex` |

(The same tool also checks Terraform plans, Lab 9.) You already have four controls from Lab 4. Two of them reach into `src/`.

```sh
rg -n -B3 -A8 '"forbid-pattern"' architecture/architecture.json | head -60
```

Find the `SEC-LAYER-01` entry under `web`. Its `paths` are `src/ui/**/*.py` and its `regex` matches a `from db` or `import db` line.

## 1. Plant a layer violation

The UI must not import the database layer. Add the forbidden line at the top of the UI file:

```sh
sed -i '1i from src.db import models' src/ui/views.py
./check.sh 2>&1 | rg VIOLATION
```

<!-- dojo-reveal: What you see -->

```text
VIOLATION SEC-LAYER-01 (node 'web'): UI must not import the db layer  [src/ui/views.py:1] from src.db import models
```

<!-- /dojo-reveal -->

Read the shape: the control, the model element that owns it, the rule's message, then **`[file:line]`** and the offending text. That `file:line` is what CI will show too. Undo it:

```sh
git checkout src/ui/views.py
./check.sh > /dev/null 2>&1; echo $?
```

```text
0
```

## 2. Bind a new rule: the API must not import the UI

Layers go one way: UI calls API calls database. Nothing forbids the API importing the UI yet.

**Your turn:** predict: if you add `from src.ui import views` to `src/api/handlers.py` right now, does `./check.sh` fail?

<!-- dojo-reveal: Prediction -->

No. A control checks only what its `enforcement` says, and no entry mentions `src/api/`. Rules you didn't write down aren't enforced.

<!-- /dojo-reveal -->

Add the rule as a **second entry** in the `SEC-LAYER-01` `enforcement` list under `web`, after the existing one (mind the comma):

```json
{
  "check": "forbid-pattern",
  "paths": ["src/api/**/*.py"],
  "regex": "^\\s*(from|import)\\s+(src\\.)?ui\\b",
  "message": "The API must not import the UI layer"
}
```

The security team's requirement schema lets a model add entries but insists on at least one `forbid-pattern`, and it still checks every entry's shape. Run it:

```sh
./check.sh 2>&1 | rg -v info | tail -4
```

```text
No issues found.
== 2/3 repository enforcement
All 7 enforcement checks pass
== 3/3 done: design and repository agree
```

Seven, where there were six: your rule counts.

## 3. Plant three violations at once

Edit `src/api/handlers.py`: the new layer rule, a committed cloud key (`SEC-SECRET-01`), and TLS verification turned off (`SEC-TLS-01`). Run the three commands in order, so the line numbers below match:

```sh
git checkout -b enforce
git commit -qam "Enforce the layer rule in the API"
sed -i '2i from src.ui import views' src/api/handlers.py
sed -i '1i AWS_KEY = "AKIAIOSFODNN7EXAMPLE"' src/api/handlers.py
sed -i 's/timeout=5)   # TLS verification stays on/timeout=5, verify=False)/' src/api/handlers.py
./check.sh 2>&1 | rg VIOLATION
```

<!-- dojo-reveal: What you see -->

```text
VIOLATION SEC-SECRET-01 (node 'orders-platform'): Private key or cloud access key committed  [src/api/handlers.py:1] AWS_KEY = "AKIAIOSFODNN7EXAMPLE"
VIOLATION SEC-LAYER-01 (node 'web'): The API must not import the UI layer  [src/api/handlers.py:3] from src.ui import views
VIOLATION SEC-TLS-01 (relationship 'r-web-api'): TLS certificate verification must not be disabled  [src/api/handlers.py:15] r = requests.get("https://inventory.internal/stock", timeout=5, verify=False)
```

<!-- /dojo-reveal -->

Three controls, three different owners in the model (the platform, the web node, a relationship), one file. All are reported in one run, so you fix them in one pass.

**Your turn:** `SEC-SECRET-01` excludes `architecture/` and `governance/` when it scans. Why would it, and what would go wrong without that?

<!-- dojo-reveal: Why the exclusions -->

The rule's own text contains `AKIA...` and `PRIVATE KEY` as the thing to look for. The security team's repository and your model hold those patterns on purpose; scanning them would report the rule as a violation of itself.

<!-- /dojo-reveal -->

## 4. Let CI report it

```sh
git commit -am "Plant violations (do not merge)"
git push -u origin enforce
curl -s --netrc -H 'Content-Type: application/json' \
  -d '{"head":"enforce","base":"main","title":"Enforce the layer rule"}' \
  http://git-server:3000/api/v1/repos/$USER/architecture-as-code/pulls | rg -o '"number":[0-9]+' | head -1
```

When the check turns red (about 15 seconds), open its log: the **Actions** tab, or **Details** on the pull request. The same three `VIOLATION` lines appear, with the same `file:line`. A reviewer who never opens your terminal sees exactly where to look.

## 5. Fix it

Remove the three lines you added, commit and push to the same branch:

```sh
git checkout main -- src/api/handlers.py
git commit -m "Remove the planted violations"
git push
```

The check re-runs and goes green. Close the pull request without merging, or merge it: the model change (the new rule) is the part worth keeping, and `git checkout main -- src/api/handlers.py` restored the file.

## What a text rule can and can't see

`forbid-pattern` is a regular expression over text, not a parser. It catches the line you'd write by accident. It does not catch `importlib.import_module("src.ui")`, a key split across two lines, or `verify = False` inside a helper that lives in a path you did not list. Treat these checks as a **tripwire for common mistakes**, not proof the layers hold. A real layering tool reads the import graph.

## Checkpoint

- `./check.sh` reports a violation with `[file:line]` for each of three controls.
- You added an `enforcement` entry of your own, and the check count went from 6 to 7.
- The pull request check went red, with the same file and line as your terminal, then green.

## Optional challenge: Find the planted secret

A credential was committed once and "removed" in a later commit. `dojo challenge start c2` makes `~/lab/challenge-c2`; find the commit that introduced it, write its short hash and author in `answer.txt`, push `main`, then `dojo check c2`.

## Common mistakes

| You see | Cause / fix |
| ------- | ----------- |
| `must NOT have additional properties` at an `enforcement` entry | A misspelt key. Entries take `check`, `paths`, `regex`, `message` |
| `Unexpected token` or a JSON parse error from `calm` | A missing comma between the two `enforcement` entries, or one too many after the last |
| `All 6 enforcement checks pass` after your edit | The new entry is not under `SEC-LAYER-01`'s `enforcement`, or the file was not saved |
| The planted import is not reported | The `paths` glob does not match the file (`src/api/**/*.py`), or the regex needs the line to start with `from`/`import` |
| `VIOLATION ... [src/api/handlers.py:2]` instead of `:3` | You ran the planting commands in a different order. The line moves by one; the rule is the same |
| `nothing to commit` when you commit the model | The edit was not saved. Check `git status` |

**Next:** Lab 9 compares the model with what is really deployed.
