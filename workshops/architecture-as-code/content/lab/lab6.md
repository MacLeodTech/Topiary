# Lab 6: Views

**Time:** about 15 minutes. **Goal:** produce different pictures of the same model for different readers: the whole system, a security view with the trust-critical nodes highlighted, and the place-order flow as a sequence diagram. You never draw anything by hand.

> **Starting here?** Run `dojo prep 6`. All commands run in `~/lab/architecture-as-code`.

## The idea

The model is the source of truth; a diagram is a **view** of it. `calm docify` turns a model plus a **template** (a Markdown file with `{{widget ...}}` calls) into Markdown that contains Mermaid diagrams. Different readers get different templates over one model.

| Widget | Produces |
| --- | --- |
| `{{block-architecture this}}` | a flowchart of nodes, relationships and boundaries |
| `{{block-architecture this highlight-nodes="a,b"}}` | the same, with some nodes emphasised |
| `{{flow-sequence this flow-id="..."}}` | a sequence diagram of one flow |

## 1. A first template

Create `views/review.md`:

```sh
mkdir -p views
```

with this content, then generate:

```text
# Security review: orders platform

## The whole system

{{block-architecture this}}
```

```sh
calm docify -a architecture/architecture.json -u governance/url-map.json -t views/review.md -o out/views > /dev/null 2>&1
ls out/views
rg -c '```mermaid' out/views/output.md
```

```text
output.md
1
```

`out/views/output.md` has a front-matter header and one Mermaid block. Open it in the editor's Markdown preview (the VS Code flavour of the terminal draws Mermaid; elsewhere you read the text).

## 2. Show only what the reviewer needs

Add a second section to the template. The security reviewer cares about the two nodes the whole design leans on: the firewall everything must cross, and the identity provider the API trusts. **Highlight** them:

```text
## Where traffic is inspected and identity is checked

{{block-architecture this highlight-nodes="waf,idp"}}
```

**Your turn:** which of the model's boxes (the dashed groups) will these two nodes sit in or outside of? Predict, then generate and read the Mermaid text.

<!-- dojo-reveal: Where they sit -->

Both sit **outside** the `orders-platform` boundary: the platform team does not own them. The highlighted nodes show up with a different `classDef highlight` style. A convention worth keeping across projects: *highlight means "look here for the security argument"*.

<!-- /dojo-reveal -->

## 3. A custom palette

Colour comes through four roles only: `boundary`, `node`, `iface` and `highlight`. You cannot colour by node type or by control status; only these roles. Give the highlight a strong red by adding `theme-colors` to the widget (all four roles are needed when there is no `theme`):

```text
{{block-architecture this highlight-nodes="waf,idp" theme-colors='{"boundary":{"fill":"#e3f2fd","stroke":"#1976d2"},"node":{"fill":"#fff3e0","stroke":"#f57c00"},"iface":{"fill":"#f3e5f5","stroke":"#7b1fa2"},"highlight":{"fill":"#ffcdd2","stroke":"#c62828","strokeWidth":"3"}}'}}
```

Write `strokeWidth` as `"3"`, not `"3px"`: `calm` appends the unit itself, and `"3px"` becomes `3pxpx`, which is invalid CSS.

```sh
calm docify -a architecture/architecture.json -u governance/url-map.json -t views/review.md -o out/views > /dev/null 2>&1
rg 'classDef highlight' out/views/output.md
```

```text
classDef highlight fill:#fdf7ec,stroke:#f0c060,stroke-width:1px,color:#000000;
classDef highlight fill:#ffcdd2,stroke:#c62828,stroke-width:3px,color:#000000;
```

The first line is the plain diagram, the second is your palette.

## 4. The flow as a sequence diagram

Add the story you wrote in Lab 2:

```text
## Placing an order

{{flow-sequence this flow-id="place-order"}}
```

```sh
calm docify -a architecture/architecture.json -u governance/url-map.json -t views/review.md -o out/views > /dev/null 2>&1
rg -c '```mermaid' out/views/output.md
rg '^sequenceDiagram' out/views/output.md
```

```text
3
sequenceDiagram
```

Three diagrams from one file: the whole system, the highlighted security view, and the flow. The text of each message is the `description` of the flow's transitions, so those sentences are what a non-engineer reads. If a message looks wrong, fix the **model**, not the diagram.

## 5. Keep it in the repo

`out/` is generated and git-ignored; the **template** is the thing to keep.

```sh
git add views && git commit -m "Add a security review view" && git push
```

## Limits worth knowing

- Layout is automatic: you cannot place a node. Models of more than about 15 nodes draw tall; use `focus-nodes="..."` or `focus-flows="..."` to cut them down.
- A node belongs to one `composed-of` box, so a node cannot sit in two boundaries.
- Turning diagrams into image files needs a Chromium browser, which this terminal does not have. The Markdown with Mermaid in it is the output; GitHub and Forgejo draw it too.

## Checkpoint

- `out/views/output.md` has three Mermaid blocks.
- Your palette shows in the second `classDef highlight` line.
- `views/review.md` is committed.

## Common mistakes

| You see | Cause / fix |
| ------- | ----------- |
| `Invalid context for widget 'flow-sequence'` | The `flow-id` does not match a flow in the model. Use the flow's `unique-id` exactly (`place-order`) |
| `ENOENT: no such file or directory, open 'views/review.md'` | The template path is wrong, or you are not in `~/lab/architecture-as-code` |
| `Loader DirectUrlDocumentLoader failed fatally loading document: https://controls.example.invalid/...` | `docify` needs `-u governance/url-map.json` to resolve control URLs, like `validate` |
| `stroke-width:3pxpx` in the output | `strokeWidth` was written `"3px"`. Write `"3"` |
| The preview shows the diagram as a code block | Only the VS Code flavour of the terminal has the Mermaid preview. The text is still valid Mermaid |
| `Error generating template: CALM model file not found` | The `-a` path is wrong. Give it relative to where you run the command |

**Next:** you have a model, controls, a pattern and views. Lab 7 puts the same `check.sh` in a pull request gate.
