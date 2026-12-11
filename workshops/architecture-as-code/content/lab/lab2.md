# Lab 2: Your first model

**Time:** about 20 minutes. **Goal:** describe a small ordering system as a CALM model that validates: eight nodes, their connections, one flow, and the facts that tie two of the nodes to real cloud resources. By the end `./check.sh` is green and `calm docify` has drawn your model.

> **Starting here?** Run `dojo prep 2`. All commands run in `~/lab/architecture-as-code`.

## The system

A **customer** places an order. The request crosses a **web application firewall**, reaches a **web tier**, then an **orders API**. The API checks the customer's token with an **identity provider**, stores the order in a **database**, and writes an entry to an **audit log**. Everything except the customer, the identity provider and the firewall is part of one **orders platform** system.

Only two of these really run, as container groups on Dojo Cloud: the web tier and the API (look at `infra/main.tf`). The rest are modelled but not deployed. A model can describe more than you deploy; that is fine and common.

## 1. The starting point

`architecture/architecture.json` is a skeleton: the system, a customer, an API, and one direct connection between them. It already has one control (no secrets in source). Check it:

```sh
cd ~/lab/architecture-as-code
./check.sh 2>&1 | rg -v info
```

```text
== 1/3 calm validate (schema, pattern, control configs)
Summary
- Errors: no (0)
- Warnings: no (0)
- Info/Hints: 0

No issues found.
== 2/3 repository enforcement
All 2 enforcement checks pass
== 3/3 done: design and repository agree
```

(The `rg -v info` hides the `info` lines `calm` prints about each file it loads. They are fine.) A model with `CHANGE ME` texts still validates: **valid is not the same as good**.

## 2. Fill in the nodes

Every node needs a `unique-id`, a `node-type`, a `name` and a `description`. Make the model have exactly these nodes. **The ids matter**: the security team's pattern (Lab 5) looks them up by id.

| `unique-id` | `node-type` | Name | Note |
| --- | --- | --- | --- |
| `orders-platform` | `system` | Orders platform | already there; keep its `controls` |
| `customer` | `actor` | Customer | already there |
| `idp` | `system` | Identity provider | not deployed |
| `waf` | `net:waf` | Web application firewall | not deployed |
| `web` | `service` | Web tier | deployed |
| `api` | `service` | Orders API | already there; deployed |
| `orders-db` | `database` | Orders database | not deployed |
| `audit-log` | `data-asset` | Audit log | not deployed |

Replace every `CHANGE ME` with a real sentence. Shape of one node (yours will have your own ids and words):

```json
{
  "unique-id": "some-id",
  "node-type": "service",
  "name": "Some name",
  "description": "One sentence saying what it does"
}
```

## 3. Connect them

Remove the direct `r-customer-api` connection (a customer must not reach the API without crossing the firewall) and add these. A `connects` relationship has a source, a destination and a `protocol` from a **closed list** (`HTTP`, `HTTPS`, `FTP`, `SFTP`, `JDBC`, `WebSocket`, `SocketIO`, `LDAP`, `AMQP`, `TLS`, `mTLS`, `TCP`).

| `unique-id` | From | To | Protocol |
| --- | --- | --- | --- |
| `r-customer-waf` | `customer` | `waf` | `HTTPS` |
| `r-waf-web` | `waf` | `web` | `HTTPS` |
| `r-web-api` | `web` | `api` | `HTTPS` |
| `r-api-idp` | `api` | `idp` | `HTTPS` |
| `r-api-db` | `api` | `orders-db` | `JDBC` |
| `r-api-audit` | `api` | `audit-log` | `TLS` |

```json
{
  "unique-id": "r-example",
  "description": "What this connection is for",
  "protocol": "HTTPS",
  "relationship-type": {
    "connects": {
      "source": { "node": "from-id" },
      "destination": { "node": "to-id" }
    }
  }
}
```

The `c-platform` relationship (`composed-of`) says what is inside the system box. List `web`, `api`, `orders-db` and `audit-log` in it. The customer, the identity provider and the firewall stay outside.

**Your turn:** predict: why is `idp` outside the platform box?

<!-- dojo-reveal: Why outside -->

The platform team does not run the identity provider and the platform does not own the firewall: they sit across a trust boundary. A box in a model is a statement about ownership and trust, and Lab 6 will draw it.

<!-- /dojo-reveal -->

## 4. Tell the story: a flow

A **flow** is an ordered path over relationships. Add a top-level `flows` array with one flow, `place-order`, that walks the six connections in the order above (1 to 6):

```json
"flows": [
  {
    "unique-id": "some-flow",
    "name": "Some name",
    "description": "What happens",
    "transitions": [
      { "relationship-unique-id": "r-example", "sequence-number": 1, "description": "A sentence a non-engineer could follow" }
    ]
  }
]
```

## 5. Say which resources are real

`web` and `api` are deployed, so they carry `metadata` that Lab 9 compares with the cloud. Add to each:

```json
"metadata": [
  { "runtime": { "terraform-address": "azurerm_container_group.web", "container.image": "...", "ip_address_type": "...", "tags.exposure": "..." } }
]
```

Read the real values from `infra/main.tf`: the address is the resource's `type.name`, `container.image` and `ip_address_type` come from the resource, and `tags.exposure` from its tags (the `api` overrides the shared tags with `merge`). Use `azurerm_container_group.api` for the API.

## 6. Validate and draw it

```sh
./check.sh 2>&1 | rg -v info
```

Expected:

```text
== 1/3 calm validate (schema, pattern, control configs)
Summary
- Errors: no (0)
- Warnings: no (0)
- Info/Hints: 0

No issues found.
== 2/3 repository enforcement
All 2 enforcement checks pass
== 3/3 done: design and repository agree
```

Now generate the documentation site from your model. `-u` tells `calm` where the control URLs live (the same map `check.sh` uses):

```sh
calm docify -a architecture/architecture.json -u governance/url-map.json -o out/site > /dev/null 2>&1
ls out/site/docs/*
```

```text
out/site/docs/index.md

out/site/docs/flows:
place-order.md

out/site/docs/nodes:
api.md
audit-log.md
customer.md
idp.md
orders-db.md
orders-platform.md
waf.md
web.md

out/site/docs/relationships:
c-platform.md
r-api-audit.md
r-api-db.md
r-api-idp.md
r-customer-waf.md
r-waf-web.md
r-web-api.md
```

One page per node, relationship and flow, and `index.md` holds a Mermaid diagram of the whole system. Open `out/site/docs/index.md` and `out/site/docs/flows/place-order.md` in the editor's Markdown preview. `out/` is git-ignored.

Commit your model:

```sh
git add architecture && git commit -m "Model the orders platform" && git push
```

## Checkpoint

- `./check.sh` ends with `3/3 done`.
- `out/site/docs/nodes` has eight files and `out/site/docs/flows/place-order.md` exists.
- `git status` is clean after the commit.

## Common mistakes

| You see | Cause / fix |
| ------- | ----------- |
| `is not valid JSON` | A comma too many or too few, or a missing quote. The message gives the line and column |
| `must have required property 'name'` | A node (the path names it, for example `/nodes/web`) has no `name`. Every node needs `unique-id`, `node-type`, `name`, `description` |
| `'apii' does not refer to the unique-id of an existing node.` | A relationship names a node that is not there. Check the spelling of `source.node` and `destination.node` against the node ids |
| `Duplicate unique-id detected.` | Two nodes (or relationships) share an id. Ids must be unique across the whole file |
| `'r-api-dbb' does not refer to the unique-id of an existing relationship.` | A flow transition names a relationship that does not exist. Copy the id exactly |
| `must be equal to one of the allowed values (expected one of ["HTTP","HTTPS",...` | The `protocol` is not on the closed list. Pick the closest (`TCP` plus a description is the usual fallback) |
| `Node with ID 'cache' is not referenced by any relationships.` | A warning: a node nobody connects to. `check.sh` runs with `--strict`, so warnings fail it. Connect it or remove it |
| `Loader DirectUrlDocumentLoader failed fatally loading document: https://controls.example.invalid/...` | A `calm` command needs `-u governance/url-map.json` so the control URLs resolve to local files |

**Next:** [lab3.md](lab3.md)
