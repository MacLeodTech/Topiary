# Lab 7: The pull request gate

**Time:** about 25 minutes. **Goal:** see the same `./check.sh` you run in your terminal run on every pull request, watch it block a change that breaks a control, fix it, and understand exactly what the gate does and does not protect.

> **Starting here?** Run `dojo prep 7`. All commands run in `~/lab/architecture-as-code`.

## The idea

Until now only you ran the checks, so only you knew. A **gate** makes the check part of merging: a pull request cannot go into `main` until the check is green. The gate here is one workflow file in your fork, `.forgejo/workflows/architecture.yml`, and it runs the **same** `./check.sh` as your terminal. There is no second copy of the rules in CI to drift away from yours.

## 1. Read the gate

```sh
cat .forgejo/workflows/architecture.yml
```

Read the three steps under `steps:`.

| Step | What it does |
| --- | --- |
| Checkout | Clones your fork and checks out the exact commit the pull request is about |
| Fetch the security team's rules | Clones `security-team/aac-governance` into `governance/`, fresh, every run |
| Check | Runs `./check.sh` |

**Your turn:** `governance/` is git-ignored, so your branch never contains it. Where does the job get the rules from, and why does that matter for who can change them?

<!-- dojo-reveal: Where the rules come from -->

From the `security-team` repository, cloned by the job itself, not from your branch. You can't push there (Lab 4), so a pull request can't carry a weakened control into the gate. Hold that thought for section 5.

<!-- /dojo-reveal -->

The file is named `architecture` and its job `check`, so Forgejo reports the result as the status **`architecture / check (pull_request)`**. `dojo prep 0` made that status mandatory on `main`.

## 2. Break a control in a pull request

You will make the data tier public, the lie from Lab 4, but this time in a branch.

```sh
git checkout main && git pull -q
git checkout -b data-public
sed -i 's/"equals": "Private"/"equals": "Public"/' architecture/architecture.json
git commit -am "Make the data tier public"
git push -u origin data-public
```

**Your turn:** predict: will the push itself fail? Will `./check.sh` on your machine fail? What will the pull request show?

<!-- dojo-reveal: Prediction -->

The push succeeds (only `main` is protected, and only against merging an unchecked pull request). `./check.sh` locally fails at step 1 with `must be equal to constant`. The pull request is where the gate bites: the check runs, goes red, and the merge is blocked.

<!-- /dojo-reveal -->

Open the pull request in Forgejo (your fork, **Pull requests**, **New pull request**, base `main`, compare `data-public`), or from the terminal:

```sh
curl -s --netrc -H 'Content-Type: application/json' \
  -d '{"head":"data-public","base":"main","title":"Make the data tier public"}' \
  http://git-server:3000/api/v1/repos/$USER/architecture-as-code/pulls | rg -o '"number":[0-9]+' | head -1
```

## 3. Watch it go red

The check starts within a few seconds. Watch it on the pull request page, or poll the status:

```sh
curl -s --netrc http://git-server:3000/api/v1/repos/$USER/architecture-as-code/commits/data-public/status | rg -o '"(state|context)":"[^"]*"'
```

```text
"state":"failure"
"context":"architecture / check (pull_request)"
```

(While it runs the state is empty or `"pending"`.) Open the details: on the pull request, **Details** next to the failed check, or the repository's **Actions** tab. The log ends with the same error you read in Lab 4, now with the file and line:

```text
== 1/3 calm validate (schema, pattern, control configs)
Summary
- Errors: yes (2)
...
ERROR issues:
- In architecture.json (...):
  ERROR control-requirement-validation: must be equal to constant
    path: /nodes/orders-db/controls/data/requirements/0/config/enforcement/0/equals
    at line 176, col 31 (...)
```

The merge button is blocked while the check is red. Trying to get round it through the API fails the same way:

```sh
curl -s --netrc -o /dev/null -w '%{http_code}\n' -X POST -H 'Content-Type: application/json' \
  -d '{"Do":"merge"}' http://git-server:3000/api/v1/repos/$USER/architecture-as-code/pulls/1/merge
```

```text
405
```

(Use your pull request's number in place of `1`.)

## 4. Fix it and go green

Put the value back, commit, push to the **same branch**:

```sh
sed -i 's/"equals": "Public"/"equals": "Private"/' architecture/architecture.json
git commit -am "Data tier stays private"
git push
```

The push re-runs the check on the new commit. It goes green, and the pull request can be merged:

```text
"state":"success"
```

Merge it from the page (**Merge**), then `git checkout main && git pull -q`.

## 5. Who owns the gate?

Be precise about what you just built, because it is easy to oversell.

- The **controls** can't be weakened by you: they live in `security-team/aac-governance` and the job clones them fresh.
- The **workflow** is a file in *your fork*, and you own your fork. A pull request runs the workflow as it is **in the branch**, so whoever opens the pull request can change the gate that judges it.

**Your turn:** make the data tier public again on a new branch, and also edit the workflow so the last step reads `./check.sh || true`. Push, open a pull request, and predict the colour.

<!-- dojo-reveal: Prediction -->

**Green.** The log still prints the same `ERROR` lines, because `calm` still ran and still failed, but `|| true` throws the exit code away, so the job succeeds and the merge is allowed. Nothing in this workshop stops you: **the fork's owner can edit the workflow.** Close that pull request without merging.

<!-- /dojo-reveal -->

This is a real limit, not a bug in the lab. In a real team you close it outside the fork: a protected branch that needs a **review from someone else** on any change to `.forgejo/` or `.github/` (a code-owners rule), or a workflow the organisation runs for every repository that the repository can't edit. This workshop does not set that up, so treat a green check here as "the owner's own gate passed", not "the security team signed off".

## Checkpoint

- You saw `architecture / check (pull_request)` go red on a control violation and green after the fix.
- You merged a green pull request.
- You can say in one sentence what the gate protects (the controls) and what it doesn't (the workflow in your own fork).

## Common mistakes

| You see | Cause / fix |
| ------- | ----------- |
| No check appears on the pull request | Wait about 10 seconds: a runner picks the job up. If nothing appears after a minute, check that `.forgejo/workflows/architecture.yml` is in the branch and has `on: pull_request` |
| `no governance/ here: run dojo prep 0` in the CI log | The *Fetch the security team's rules* step was removed or failed. Restore it: the job needs `governance/` to exist |
| `405` when merging | The check is red or still running. Read its log, fix, push to the same branch |
| The check is red on a fork that worked before | The log names the file and line (or the JSON `path:`) that failed. Run `./check.sh` locally to see the same message |
| `fatal: could not read Username` or `Authentication failed` in the log | You edited the clone URL in the workflow. Restore the `git clone` lines from section 1 |
| The check goes green although a control is broken | Read the workflow for `|| true` or a removed step: see section 5 |

**Next:** Lab 8 binds the controls to the code in the repository, so CI points at the file and line.
