# CALM CLI lock (optional, off by default)

`package.json` and `package-lock.json` are copied unchanged from
https://github.com/fiddler110/architecture-as-code-guide (`cli/`, commit
`b2c8283ec2f70cd848c25a1e8cb5a997af8cab25`, Apache-2.0). They pin `@finos/calm-cli` 1.74.4
(https://github.com/finos/architecture-as-code, Apache-2.0) and every dependency with integrity hashes.

The runner Dockerfile uses them only when a workshop's overlay sets `NODE_IMAGE` and `CALM_CLI=1`
(see `../Dockerfile`). To bump: replace both files from a newer guide commit and update the commit above.
