# Lab 5: Patterns

**Time:** about 20 minutes. **Goal:** use a **pattern** two ways: to *generate* a starting skeleton, and to *check* a finished model against the security team's baseline. Then delete a required component and read the failure.

> **Starting here?** Run `dojo prep 5`. All commands run in `~/lab/architecture-as-code`.

## Controls, patterns: which is which

A **control** is one requirement on one element. A **pattern** is a JSON Schema for the **whole model**: it can require nodes, relationships and controls. Patterns can only *require*: "no direct route from the customer to the API" cannot be written as a pattern (Lab 10 uses a graph rule for that).

```sh
cd ~/lab/architecture-as-code
ls governance/patterns
```

```text
network.pattern.json
sample-app.pattern.json
sample-app.skeleton.pattern.json
```

| Pattern | Job |
| --- | --- |
| `sample-app.skeleton.pattern.json` | Positional on purpose, so `calm generate` can build a starting point from it |
| `sample-app.pattern.json` | The **baseline** every orders model must meet: seven named nodes, and the security controls on `web`, `api` and `orders-db` |
| `network.pattern.json` | Web traffic must pass the WAF (the capstone) |

## 1. Generate a skeleton

```sh
calm generate -p governance/patterns/sample-app.skeleton.pattern.json -o generated.json > /dev/null 2>&1
rg -c '\[\[' generated.json
rg -n '\[\[' generated.json | head -4
```

```text
20
6:      "name": "[[ NAME ]]",
7:      "description": "[[ DESCRIPTION ]]"
12:      "name": "[[ NAME ]]",
13:      "description": "[[ DESCRIPTION ]]"
```

(`generated.json` is git-ignored.) The skeleton has the right ids, types and connections, and a placeholder wherever you must say something.

**Your turn:** predict: does a skeleton full of placeholders pass validation? Does it pass `--strict`, the way `check.sh` runs it?

```sh
calm validate -p governance/patterns/sample-app.skeleton.pattern.json -a generated.json -f pretty > /dev/null 2>&1; echo "plain: $?"
calm validate -p governance/patterns/sample-app.skeleton.pattern.json -a generated.json --strict -f pretty > /dev/null 2>&1; echo "strict: $?"
```

<!-- dojo-reveal: Plain and strict -->

```text
plain: 0
strict: 1
```

A placeholder is a valid string, so plain validation passes and only reports a warning (`String placeholder detected in architecture`). `--strict` makes warnings fail, so a skeleton cannot be merged until somebody has filled it in. That is the reason `check.sh` is strict.

<!-- /dojo-reveal -->

Fill every placeholder with real words (any text editor, or `sed`), then validate again:

```sh
calm validate -p governance/patterns/sample-app.skeleton.pattern.json -a generated.json --strict -f pretty 2>&1 | rg -v info
```

```text
Summary
- Errors: no (0)
- Warnings: no (0)
- Info/Hints: 0

No issues found.
```

## 2. Break the skeleton

Delete the `waf` node from `generated.json` (the whole `{ ... }` block, and its trailing comma). Validate again:

```sh
calm validate -p governance/patterns/sample-app.skeleton.pattern.json -a generated.json --strict -f pretty 2>&1 | rg 'Errors|ERROR|path:' | head -8
```

<!-- dojo-reveal: Without the WAF -->

```text
- Errors: yes (10)
ERROR issues:
  ERROR json-schema: must NOT have fewer than 7 items
    path: /nodes
  ERROR json-schema: must be equal to constant (expected "waf")
    path: /nodes/web/unique-id
  ERROR json-schema: must be equal to constant (expected "net:waf")
    path: /nodes/web/node-type
```

This pattern is **positional**: the third node must be `waf`. With `waf` gone, `web` slides into its place and every node after it is "wrong". Ten errors, one cause. Read the first (`must NOT have fewer than 7 items`), not the pile. That is why the skeleton is for generating and the baseline, which is not positional, is for checking.

<!-- /dojo-reveal -->

## 3. Check your real model against the baseline

Your model from Lab 4 should already meet the baseline:

```sh
calm validate -p governance/patterns/sample-app.pattern.json -a architecture/architecture.json -u governance/url-map.json --strict -f pretty 2>&1 | rg 'Errors|No issues'
```

```text
- Errors: no (0)
No issues found.
```

**Your turn:** make it fail. Remove the `audit-log` node, its `r-api-audit` relationship, the `audit-log` entry in `c-platform`, and the last flow transition. (A **dangling** reference would be a different error; keep the model otherwise valid.) Then count errors by path:

```sh
calm validate -p governance/patterns/sample-app.pattern.json -a architecture/architecture.json -u governance/url-map.json --strict -f pretty 2>&1 | rg 'Errors|path: /nodes/[a-z-]+/unique-id' | sort | uniq -c | sort -rn
```

<!-- dojo-reveal: The baseline failure -->

```text
      1 - Errors: yes (8)
      1     path: /nodes/web/unique-id
      1     path: /nodes/waf/unique-id
      1     path: /nodes/orders-platform/unique-id
      1     path: /nodes/orders-db/unique-id
      1     path: /nodes/idp/unique-id
      1     path: /nodes/customer/unique-id
      1     path: /nodes/api/unique-id
```

Seven of the eight errors say "this node is not the one I am looking for": the pattern is saying *no node here is `audit-log`*. The one that tells you what is wrong is the last:

```sh
calm validate -p governance/patterns/sample-app.pattern.json -a architecture/architecture.json -u governance/url-map.json --strict -f pretty 2>&1 | rg -A3 'must contain at least 1 valid item'
```

```text
  ERROR json-schema: must contain at least 1 valid item(s)
    path: /nodes
    at line 6, col 12 (/home/student01/lab/architecture-as-code/architecture/architecture.json)
    schema: #/properties/nodes/allOf/6/contains
```

`/nodes` "must contain at least one" item matching requirement number 6 in the pattern's list (counting from 0: customer, idp, waf, web, api, orders-db, **audit-log**). Open `governance/patterns/sample-app.pattern.json` and count.

<!-- /dojo-reveal -->

Restore your model (`git checkout architecture/architecture.json`).

## 4. Make the baseline part of `check.sh`

Right now `./check.sh` only checks the baseline when you pass `PATTERN=...`, which people forget. Edit `check.sh` so that validation **always** uses `governance/patterns/sample-app.pattern.json` unless `PATTERN` says otherwise. (One line: the `calm validate` command in step 1. In shell, `${VAR:-default}` supplies a default.)

```sh
./check.sh 2>&1 | rg 'Errors|enforcement|done'
```

```text
- Errors: no (0)
All 6 enforcement checks pass
== 3/3 done: design and repository agree
```

Prove it bites: temporarily rename the `idp` node's `unique-id` and run `./check.sh`. It must fail at step 1. Undo, then commit:

```sh
git add check.sh && git commit -m "check.sh always checks the baseline pattern" && git push
```

## Checkpoint

- You generated a skeleton, saw it fail `--strict`, filled it and passed it.
- You deleted a required component and found the error that names it.
- `./check.sh` fails if the model leaves the baseline.

## Optional challenge: Fix the skeleton

You generated a skeleton and read why strict mode refuses it. Now finish one: `dojo challenge start c1` makes `~/lab/challenge-c1` with a generated skeleton full of placeholders. Fill every one, validate it strictly, push `main`, then `dojo check c1`.

## Common mistakes

| You see | Cause / fix |
| ------- | ----------- |
| `String placeholder detected in architecture.` | A `[[ NAME ]]` or `[[ DESCRIPTION ]]` is still in the file. Fill it in. It is only a warning without `--strict` |
| `must NOT have fewer than 7 items` | The pattern needs at least seven nodes and the model has fewer. Find which are missing by `unique-id` |
| `must be equal to constant (expected "waf")` | In the positional skeleton, node number N must have a fixed id. A node is missing or out of order. Fix the first one and re-run |
| `must contain at least 1 valid item(s)` | The model has no element matching one of the pattern's requirements. The `schema:` line's index counts that requirement from 0 |
| `must have required property 'layering'` | A required control domain key is missing on a node. Add the control with `tools/add_control.py` (it uses the domain keys the baseline expects) |
| `pattern-has-nodes-relationships: Should have nodes and relationships as top level properties` | You wrote a pattern with neither a `nodes` nor a `relationships` property. Declare both, even as `{"type": "array"}` |
| `calm: command not found` | Use the workshop terminal |

**Next:** [lab6.md](lab6.md)
