# Lab 3: Break it on purpose

**Time:** about 15 minutes. **Goal:** break your model three different ways and learn to read the error. The skill is reading the **path**, not the message: the message is often vague, the path says exactly where.

> **Starting here?** Run `dojo prep 3`. All commands run in `~/lab/architecture-as-code`.

Every break is one small edit. After each one, run the same command, read the output, then **undo the edit** with `git checkout architecture/architecture.json` before the next break.

```sh
cd ~/lab/architecture-as-code
git status --short    # should print nothing: commit lab 2's model first if it does
```

A shorter command than `./check.sh` is enough for now. It runs only the validation step, hides the `info` lines, and keeps the first lines:

```sh
v() { calm validate -a architecture/architecture.json -u governance/url-map.json -f pretty 2>&1 | rg -v 'info|^$|at line|^ +[0-9]+ \||^ +\|' | head -${1:-8}; }
```

## 1. A missing name

Delete the line `"name": "Web tier",` from the `web` node.

**Your turn:** predict what the error will say, and which part of it tells you *which* node.

```sh
v
```

<!-- dojo-reveal: The missing name -->

```text
Summary
- Errors: yes (1)
- Warnings: no (0)
- Info/Hints: 0
ERROR issues:
- In architecture.json (/home/student01/lab/architecture-as-code/architecture/architecture.json):
  ERROR json-schema: must have required property 'name'
    path: /nodes/web
```

The message says a property is missing but not on what. The `path`, `/nodes/web`, names the node by its `unique-id`. In a real pipeline the path is what you show the developer.

<!-- /dojo-reveal -->

Undo: `git checkout architecture/architecture.json`.

## 2. A dangling relationship

In `r-web-api`, change the destination node from `api` to `apii` (a typo).

```sh
v
```

<!-- dojo-reveal: The dangling relationship -->

```text
Summary
- Errors: yes (1)
- Warnings: no (0)
- Info/Hints: 0
ERROR issues:
- In architecture.json (/home/student01/lab/architecture-as-code/architecture/architecture.json):
  ERROR connects-relationship-references-existing-nodes-in-architecture: 'apii' does not refer to the unique-id of an existing node.
    path: /relationships/r-web-api/relationship-type/connects/destination/node
```

This time the rule has a readable name, `connects-relationship-references-existing-nodes-in-architecture`, and the path goes all the way down to the field. These are CALM's built-in *spectral* rules, separate from the JSON schema.

<!-- /dojo-reveal -->

Undo it, then also try `./check.sh`: it stops at step 1 and never reaches the repository checks. Validation is the gate in front of everything else.

## 3. A protocol outside the list

Change the `protocol` of `r-api-db` from `JDBC` to `SQLNET`.

```sh
v 10
```

<!-- dojo-reveal: The protocol -->

```text
Summary
- Errors: yes (1)
- Warnings: no (0)
- Info/Hints: 0
ERROR issues:
- In architecture.json (/home/student01/lab/architecture-as-code/architecture/architecture.json):
  ERROR json-schema: must be equal to one of the allowed values (expected one of ["HTTP","HTTPS","FTP","SFTP","JDBC","WebSocket","SocketIO","LDAP","AMQP","TLS","mTLS","TCP"])
    path: /relationships/r-api-db/protocol
    schema: #/defs/protocol/enum
```

The list is closed. A protocol CALM does not know (BGP, IPsec, syslog, a database wire protocol) has to be modelled as `TCP` with the real name in the `description`.

<!-- /dojo-reveal -->

Undo it.

## 4. What validation does not catch

Change `"node-type": "database"` on `orders-db` to `"node-type": "databse"` (misspelled), and run `v 5`.

<!-- dojo-reveal: A misspelled type -->

```text
Summary
- Errors: no (0)
- Warnings: no (0)
- Info/Hints: 0
No issues found.
```

Nothing. CALM lets you invent node types, so a typo is just a new type. The tool checks *shape*, not *meaning*. Remember this for Lab 4: if you want a rule enforced, somebody has to write it down as a control.

<!-- /dojo-reveal -->

Undo it. Then confirm you are back to green:

```sh
git status --short
./check.sh 2>&1 | rg 'done|Errors'
```

```text
- Errors: no (0)
3/3 done: design and repository agree
```

## Checkpoint

- You can point at the `path:` line of an error and say which node or relationship it means.
- You know `./check.sh` stops at the first failing step.
- `git status` is clean.

## Common mistakes

| You see | Cause / fix |
| ------- | ----------- |
| `is not valid JSON` | Your edit broke the JSON itself (a missing quote or comma). `calm` does not get as far as the model. Undo with `git checkout architecture/architecture.json` |
| `must have required property 'name'` | The node at the path (`/nodes/<id>`) is missing a required property. Add it back |
| `'apii' does not refer to the unique-id of an existing node.` | A relationship points at a node id that does not exist. Fix the spelling to match a node's `unique-id` |
| `must be equal to one of the allowed values (expected one of ["HTTP","HTTPS",...` | The `protocol` is not on the closed list |
| `v: command not found` | You opened a new terminal and lost the shell function. Paste the `v() { ... }` line again |
| `error: pathspec 'architecture/architecture.json' did not match any file(s) known to git` | You are not in `~/lab/architecture-as-code` |

**Next:** [lab4.md](lab4.md)
