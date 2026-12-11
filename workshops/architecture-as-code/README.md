# Architecture-as-Code

Describe a system as code with CALM (the Common Architecture Language Model), turn security controls into checks that
run on every pull request, and catch drift between the model and the cloud. About 3½ hours: a 35 minute talk, then
roughly 3 hours of labs. Prerequisites: git-fundamentals and tofu-basics; cloud-policy-as-code is recommended.

Status: the deck, labs 0-10, governance repo, terminal tools, Sensei answers and demo bots are written; class-size limits are still to be measured (AC-WP10). Plan: `docs/archive/ARCHITECTURE-AS-CODE-PLAN.md` at the repository root.

## Running it

```sh
./dojo architecture-as-code --dry-run    # what would build and start; checks manifests and image pins
./dojo architecture-as-code              # then open http://localhost:8080
```

Diagram previews need `[terminal] flavor = "code-server"` in `dojo.toml`. The Zellij flavour has no editor, so it
cannot render Mermaid previews.

## What's here

- [`workshop.env`](workshop.env): identity, Forgejo fork workflow, modules (`lab-prep dojo-cloud runner-pool sensei feedback`), limits.
- [`compose/docker-compose.override.yml`](compose/docker-compose.override.yml): CI runner tools (tofu, Node, the locked CALM CLI), the offline provider mirror and the route to Dojo Cloud.
- [`compose/terminal/Dockerfile`](compose/terminal/Dockerfile): terminal tools (still the scaffold stub).
- [`content/`](content/): slides, labs and the sample repo (scaffold placeholders).
- [`FACILITATOR.md`](FACILITATOR.md): the facilitator's guide .

## Achievements

The achievements module is not listed in `MODULES`. It is an operator switch (`[general] achievements` in `dojo.toml`,
or `ACHIEVEMENTS_ENABLED=1`); `./dojo` adds the module when it is on and the workshop has `achievements/catalog.json`.
cloud-policy-as-code works the same way. This pack's catalog is `achievements/` (33 lab milestones, a capstone and challenges c1 to c4); `ACHIEVEMENTS.md` is generated from it by `modules/achievements/catalog/render_md.py`.

## Sources and licence

The guide, tools, control library and templates come from
https://github.com/fiddler110/architecture-as-code-guide, vendored at commit
`b2c8283ec2f70cd848c25a1e8cb5a997af8cab25` (Apache-2.0, copyright 2026 fiddler110). Its NOTICE says:

> This is an independent guide and toolkit. It is not part of, or endorsed by, FINOS.
> It works with the Common Architecture Language Model (CALM) and its command-line tool (@finos/calm-cli), which are
> part of https://github.com/finos/architecture-as-code, Copyright 2023 FINOS, licensed under the Apache License,
> Version 2.0. The "FINOS" name belongs to its owner.

This workshop is likewise independent of FINOS and not endorsed by FINOS. It uses `@finos/calm-cli` 1.74.4, installed
from the guide's lockfile into the CI runner image.
