# Lab 1: Read the room

**Time:** about 15 minutes. **Goal:** read a finished CALM model of a system you are standing in, the workshop lab stack, and say what is trusted and what is not. You write nothing in this lab.

> **Starting here?** Run `dojo prep 1`.

## 1. A model is just JSON

Look at `reference/topiary.md` (a picture) beside `reference/topiary.architecture.json` (the model it was drawn from). The picture was generated from the file with one command; you will run that command yourself in Lab 6.

```sh
cd ~/lab/architecture-as-code
```

In the editor, open `reference/topiary.md` and press the Markdown preview button (the Mermaid block draws as a picture in the VS Code flavour of the terminal; elsewhere you see the text it is drawn from).

A CALM model has three ideas:

| Idea | In the file | Means |
| --- | --- | --- |
| **node** | `nodes[]` with `unique-id`, `node-type`, `name`, `description` | a thing: an actor, a service, a network, a database |
| **relationship** | `relationships[]` | `connects` (A talks to B, with a `protocol`) or `composed-of` (a box contains things) |
| **flow** | `flows[]` | an ordered story over relationships (the model here has none; yours will) |

## 2. Find the trust boundaries

A **trust boundary** is a place where what is inside is treated differently from what is outside. In this model they are the networks, drawn as dashed boxes, and the `composed-of` relationships say what lives inside each.

**Your turn:** before you look, predict: how many networks does the lab stack have, and which one is the only one reachable from a browser?

```sh
rg -n '"node-type": "network"' -B2 -A1 reference/topiary.architecture.json
```

<!-- dojo-reveal: The networks -->

```text
13-    {
14:      "unique-id": "public",
15:      "node-type": "network",
16:      "name": "public network",
--
19-    {
20:      "unique-id": "lab",
21:      "node-type": "network",
22:      "name": "workshop_lab (internal)",
--
25-    {
26:      "unique-id": "web-lab",
27:      "node-type": "network",
28:      "name": "web_lab (internal)",
```

Three networks. Only `public` has no "internal" in its name: it holds only the gateway, so every browser request enters there.

<!-- /dojo-reveal -->

Now see which services sit inside each network:

```sh
rg -n '"composed-of"' -A4 reference/topiary.architecture.json | head -30
```

Expected:

```text
96:        "composed-of": {
97-          "container": "public",
98-          "nodes": [
99-            "gateway"
100-          ]
--
107:        "composed-of": {
108-          "container": "lab",
109-          "nodes": [
110-            "allocator",
111-            "web-terminal",
--
121:        "composed-of": {
122-          "container": "web-lab",
123-          "nodes": [
124-            "presentation"
125-          ]
--
132:        "composed-of": {
133-          "container": "sandbox",
134-          "nodes": [
135-            "runner",
136-            "cloud",
```

You should be able to say where `allocator`, `git-server` and `web-terminal` live, and which of them the browser can reach directly (none: only through the gateway).

## 3. Find what is said about your own terminal

The model carries facts in descriptions. Search for the promises made about the terminal you are typing in.

```sh
rg -n 'No internet|docker.sock' reference/topiary.architecture.json
```

<!-- dojo-reveal: The promise -->

```text
47:      "description": "Per-student code-server and terminal. No internet, no docker.sock"
```

<!-- /dojo-reveal -->

Notice what the file does **not** do: nothing in it checks that `web-terminal` really has no internet. The model *states* the design. Whether the running system matches is a different question, which Lab 9 answers for the app you build.

## 4. Trace the request path

Follow the `connects` relationships from `browser`:

```sh
rg -n '"unique-id": "(b-gw|gw-al|gw-wt)"' -A12 reference/topiary.architecture.json | rg 'unique-id|node"|protocol|description'
```

Expected:

```text
143:      "unique-id": "b-gw",
147-            "node": "browser"
150-            "node": "gateway"
154-      "protocol": "HTTPS",
155-      "description": "PUBLIC_BASE_URL"
158:      "unique-id": "gw-al",
162-            "node": "gateway"
165-            "node": "allocator"
169-      "protocol": "HTTP"
172:      "unique-id": "gw-wt",
176-            "node": "gateway"
179-            "node": "web-terminal"
183-      "protocol": "HTTP",
184-      "description": "after allocator auth-check"
```

The browser reaches only the gateway, over HTTPS; the gateway reaches the services over HTTP, and the terminal only after the allocator's auth check.

## Checkpoint

You can answer, from the file alone:

- Which node is the only way in? (`gateway`)
- Which network has no route out, and what runs in it? (`workshop_lab`: allocator, web-terminal, git-server, modules)
- What does the model say it cannot tell you? (whether any of it is true of the running system)

## Common mistakes

| You see | Cause / fix |
| ------- | ----------- |
| `rg: reference/topiary.architecture.json: No such file or directory` | You are in the wrong folder. `cd ~/lab/architecture-as-code` |
| The Markdown preview shows a code block, not a picture | The preview needs the Mermaid extension, which only the VS Code flavour of the terminal has. The text block is still the diagram's source |

**Next:** [lab2.md](lab2.md)
