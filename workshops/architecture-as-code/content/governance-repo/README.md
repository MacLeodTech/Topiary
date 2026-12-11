# aac-governance

Owned by the security team. Everything in this repository is a rule that every architecture in the class must meet.
You can read and clone it, but you cannot push to it. To ask for a change, open an issue.

| Path | What it is |
|---|---|
| `schemas/` | One requirement schema per control (SEC-TLS-01 and friends) and the shared check definitions |
| `controls/examples/` | One tested, ready-to-use control config per control (`tools/add_control.py` copies from here) |
| `url-map.json` | Maps each `https://controls.example.invalid/...` control URL to a file here. Paths are relative to this file |
| `patterns/sample-app.pattern.json` | The baseline every orders-app model must match |
| `patterns/sample-app.skeleton.pattern.json` | A positional version that `calm generate` can turn into a starting skeleton |
| `patterns/network.pattern.json` | Web traffic must pass the WAF (the capstone) |
| `tests/run.sh` | Regression tests: every control passes on a clean sample and fails when violated (16 checks) |

Validate a model offline, with no network:

```sh
calm validate -a architecture/orders.architecture.json -p governance/patterns/sample-app.pattern.json -u governance/url-map.json
```

The `.invalid` host can never resolve, so the map is the only way a control URL is found.

Source: control library and tests from https://github.com/fiddler110/architecture-as-code-guide at commit
`b2c8283ec2f70cd848c25a1e8cb5a997af8cab25` (Apache-2.0).
