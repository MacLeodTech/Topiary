# Lab 10: The uninspected path

**Time:** about 25 minutes. **Goal:** the capstone. A network model says every request is inspected, but one route might skip the inspection. Write a graph rule that proves it either way, find the route that breaks it, and close it.

> **Starting here?** Run `dojo prep 10`. All commands run in `~/lab/architecture-as-code`.

## The idea

Lab 5 said a **pattern** can only *require* things: "this flow exists". It cannot say "there is **no** way around the firewall", because a way around is a *path* through the whole graph, not a thing in one place. That needs a different kind of check: take every route from one node to another and ask what each route crosses.

`tools/paths.py` does exactly that over the relationships in a model. It lists every simple path from `--from` to `--to` and fails if any of them avoids a node you require, by type (`--must-pass-type`) or by id (`--must-pass-id`). The rule you write today is one command line.

## 1. Read the network

The model of the orders platform's network is `network/network.architecture.json`. Print what it says:

```sh
python3 - <<'PY'
import json
d = json.load(open("network/network.architecture.json"))
for n in d["nodes"]:
    print(n["unique-id"].ljust(10), n["node-type"])
print()
for r in d["relationships"]:
    c = r["relationship-type"]["connects"]
    print(r["unique-id"].ljust(4), c["source"]["node"], "->", c["destination"]["node"])
PY
```

<!-- dojo-reveal: What you see -->

```text
internet   actor
waf        net:waf
firewall   net:firewall
app        service
reports    service
orders-db  database

a5   internet -> waf
a9   waf -> firewall
a6   firewall -> app
a7   app -> orders-db
a8   internet -> reports
a10  reports -> orders-db
```

<!-- /dojo-reveal -->

**Your turn:** the design intent is "the internet reaches the database only through the WAF and the firewall". Before you run anything, draw the graph on paper and trace every route from `internet` to `orders-db`. How many are there?

## 2. What the pattern says

The security team's `network.pattern.json` requires a documented flow called `user-to-app` that passes the WAF. Check this model against it with the same `check.sh` you already use:

```sh
PATTERN=governance/patterns/network.pattern.json \
ARCH=network/network.architecture.json \
./check.sh 2>&1 | rg -v info
```

<!-- dojo-reveal: What you see -->

```text
== 1/3 calm validate (schema, pattern, control configs)
Summary
- Errors: no (0)
- Warnings: no (0)
- Info/Hints: 0

No issues found.
== 2/3 repository enforcement
All 0 enforcement checks pass
== 3/3 done: design and repository agree
```

<!-- /dojo-reveal -->

**Your turn:** it passes. Does that mean no request can skip the WAF? What does the pattern actually look at?

<!-- dojo-reveal: Answer -->

Only the documented `user-to-app` flow, which is a story someone wrote down. A relationship that is in the model but in no flow is invisible to it. Documentation passing is not the same as the design being safe.

<!-- /dojo-reveal -->

## 3. Count the routes

Ask `paths.py` for every route from the internet to the database, with no requirement yet:

```sh
python3 -B tools/paths.py --arch network/network.architecture.json --from internet --to orders-db
```

<!-- dojo-reveal: What you see -->

```text
2 path(s) from internet to orders-db
```

<!-- /dojo-reveal -->

Compare it with your drawing.

## 4. Write the rule

**Your turn:** create `network/paths-rule.sh`. It must run `tools/paths.py` on the network model from `internet` to `orders-db` and require **both** a WAF and a firewall on every route. Use `python3 -B tools/paths.py --help` to find the options (`--must-pass-type` can be given twice, and the types are the ones you printed in Section 1). Start it with a `cd` to the repository root so it works from any folder:

```sh
#!/usr/bin/env bash
cd "$(dirname "$0")/.."
# your paths.py command here
```

Make it executable and run it:

```sh
chmod +x network/paths-rule.sh
network/paths-rule.sh; echo "exit: $?"
```

<!-- dojo-reveal: What you see -->

```text
2 path(s) from internet to orders-db
VIOLATION path skips required hop: internet -> reports -> orders-db
exit: 1
```

<!-- /dojo-reveal -->

The violation prints the whole route, so you do not have to hunt for it: the route skips the hop you required.

**Your turn:** which relationship opens the bypass? Why did the pattern in Section 2 not see it, and what would the `reports` service have to be, in real life, for this to be a problem?

<!-- dojo-reveal: Answer -->

`a8`, `internet -> reports`. It is in no flow, so the pattern ignores it. In real life it is anything published on the side: a status page, a metrics endpoint, a partner feed. If it can read the database (`a10`), whoever reaches it from the internet reaches the data without the WAF or the firewall looking at them.

<!-- /dojo-reveal -->

## 5. Close it

There are two honest fixes: take the route away, or make it cross the inspection like everything else. Pick one, edit `network/network.architecture.json`, and run the rule again until it exits `0`. The rule itself is the only test you need.

```sh
network/paths-rule.sh; echo "exit: $?"
```

<!-- dojo-reveal: What you see -->

```text
2 path(s) from internet to orders-db
exit: 0
```

<!-- /dojo-reveal -->

If you re-routed the relationship, the number of routes is the same but each now crosses both nodes; if you deleted it, one route is gone. Either way the model still validates:

```sh
PATTERN=governance/patterns/network.pattern.json \
ARCH=network/network.architecture.json \
./check.sh 2>&1 | rg 'Errors|done'
```

<!-- dojo-reveal: What you see -->

```text
- Errors: no (0)
== 3/3 done: design and repository agree
```

<!-- /dojo-reveal -->

Commit the rule and the fix, and push:

```sh
git add network && git commit -m "Every path from the internet crosses the WAF and the firewall" && git push
```

## 6. Make it a gate

The rule is a script that exits non-zero, so it can sit next to `./check.sh` in the pull request gate from Lab 7, or be added to `check.sh` itself. **Your turn:** what stops someone from removing the rule from the repository in the same pull request that adds a bypass? (Think about who owns `governance/`, and what you learned about the workflow in Lab 7.)

<!-- dojo-reveal: Answer -->

Nothing, if the rule lives in the application repository: the author controls both. The strong version keeps the rule in `governance/`, where the security team reviews it, and only calls it from the repository. Same lesson as Labs 4 and 7: a control that the person being checked can edit is a suggestion.

<!-- /dojo-reveal -->

## Checkpoint

- `network/paths-rule.sh` exits `1` on the starting model, naming the route, and `0` after your fix.
- You can say why the pattern passed while a bypass existed.
- Your fix is pushed to your fork's `main`.

## Challenges

Two checks read your fork and a repo of your own. When you are ready:

```sh
dojo check capstone
dojo challenge start c4
```

`capstone` reads the rule and the fixed model on your fork's `main`. `c4` is a different network with its own bypass, in `~/lab/challenge-c4`: find it with your rule, name it in `answer.txt`, fix the model, push, then `dojo check c4`. Earlier challenges: `c1` (after Lab 5), `c2` (after Lab 8) and `c3` (after Lab 9).

When you finish the workshop, free your two container groups: `tofu -chdir=infra destroy -auto-approve`.

## Common mistakes

| You see | Cause / fix |
| ------- | ----------- |
| `0 path(s) from internet to ...` and exit `0` | The node id is wrong: `--from` and `--to` take the `unique-id` (`orders-db`), not the name. A rule that finds no path passes silently, so check the count |
| `error: the following arguments are required: --arch` | The command lost its options: check the line breaks (`\`) in the script |
| `No such file or directory: 'network/network.architecture.json'` | You ran the script's command from the wrong folder. Keep the `cd "$(dirname "$0")/.."` line |
| `Permission denied` running `network/paths-rule.sh` | Run `chmod +x network/paths-rule.sh` |
| The violation names a different route than you expected | The model has changed since you read it; run Section 1 again |
| `exit: 0` but the bypass is still in the file | The rule needs both `--must-pass-type net:waf` and `--must-pass-type net:firewall`: one of them is missing |
| `must have required property 'name'` after editing | A node you added lacks `name` or `description` (Lab 3) |
| `dojo check capstone` says it isn't right yet | The rule or the model is not pushed to `main` of your fork: `git status`, then `git push` |

**This is the last lab.** Well done.
