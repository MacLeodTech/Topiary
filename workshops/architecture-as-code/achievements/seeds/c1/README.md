# Challenge c1: fix a generated skeleton

`architecture.json` came straight out of `calm generate` from the security team's skeleton pattern, so every node and
relationship has the right id, type and wiring, and every name and description is still a `[[ PLACEHOLDER ]]`.

Fill them in (a real name and a one-sentence description each, no empty strings), then check it the way `./check.sh`
does, strictly, against the pattern in your lab repo:

    calm validate -p ~/lab/architecture-as-code/governance/patterns/sample-app.skeleton.pattern.json -a architecture.json --strict

When it passes, commit and push `main`, then `dojo check c1`.
