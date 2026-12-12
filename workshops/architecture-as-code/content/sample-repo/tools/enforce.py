#!/usr/bin/env python3
"""Run the enforcement checks declared inside an architecture's controls against a repository.

Each control config may carry  "enforcement": [ {check: ...}, ... ].  Exit 1 on any violation.

Checks
  forbid-pattern          paths[], exclude[]?, regex, message     no matching file may contain the regex
  require-pattern         paths[], regex, message                 at least one matching file must contain it
  forbid-file             paths[], message                        no file may match these globs
  compose-socket-holders  message                                 only modelled nodes may mount docker.sock
  compose-images-pinned   require-digest?, message                every compose image has a tag (not latest), or a digest
  tf-attribute            resource-type, address?, attribute, equals|in, message
                                                                  every such resource (or just the one at `address`) in the plan JSON must match; attribute may be dotted
                                                                  (container.image, tags.exposure; lists are flattened)
  paths-must-traverse     from, to, must-pass-type[]?, must-pass-id[]?, message
                                                                  every path in the model must cross these hops
"""
import json, re, sys, argparse
from pathlib import Path

def controls(arch):
    for kind, items in (("node", arch.get("nodes", [])), ("relationship", arch.get("relationships", [])), ("flow", arch.get("flows", []))):
        for el in items:
            for domain in (el.get("controls") or {}).values():
                for req in domain.get("requirements", []):
                    cfg = req.get("config") or {}
                    if cfg.get("enforcement"):
                        yield kind, el["unique-id"], cfg.get("control-id", "?"), cfg["enforcement"]

def _excluded(rel, e):
    # "dir/**" means everything below dir (Path.match treats ** as a single *, so it misses nested files)
    if e.endswith("/**"):
        return rel.startswith(e[:-2])
    return Path(rel).match(e) or rel == e

def files(repo, patterns, exclude=()):
    seen = set()
    for p in patterns:
        for f in sorted(repo.glob(p)):
            rel = f.relative_to(repo).as_posix()
            if f.is_file() and rel not in seen and not any(_excluded(rel, e) for e in exclude):
                seen.add(rel); yield rel, f

def graph_paths(arch, src, dst):
    g = {}
    for r in arch.get("relationships", []):
        c = r["relationship-type"].get("connects")
        if c: g.setdefault(c["source"]["node"], []).append(c["destination"]["node"])
    out = []
    def dfs(n, path):
        if n == dst: out.append(path); return
        for m in g.get(n, []):
            if m not in path: dfs(m, path + [m])
    dfs(src, [src]); return out

def _has_resources(m):
    return bool(m.get("resources")) or any(_has_resources(c) for c in m.get("child_modules", []))

def tf_root(plan, order=("values", "planned_values", "prior_state")):
    """Pick the resource tree out of `tofu show -json` output. Shapes seen on Dojo Cloud (AC-S3):
    state -> values; plan -> planned_values (what the config WILL be); refresh-only plan ->
    planned_values is EMPTY and the refreshed cloud values sit in prior_state.values."""
    for k in order:
        v = plan.get(k) or {}
        if k == "prior_state": v = v.get("values") or {}
        root = v.get("root_module") or {}
        if _has_resources(root): return root
    return {}

def tf_resources(plan, order=("values", "planned_values", "prior_state")):
    res = []
    def walk(m):
        res.extend(m.get("resources", []))
        for c in m.get("child_modules", []): walk(c)
    walk(tf_root(plan, order)); return res

def tf_get(values, path):
    """Dotted lookup that flattens lists: 'container.image' -> every container's image;
    'tags.exposure' -> that tag. Returns a list (empty when absent)."""
    cur = [values]
    for part in path.split("."):
        nxt = []
        for c in cur:
            for item in (c if isinstance(c, list) else [c]):
                if isinstance(item, dict) and part in item: nxt.append(item[part])
        cur = nxt
    return [x for item in cur for x in (item if isinstance(item, list) else [item])] if cur else []

def run(arch, repo, compose=None, tfshow=None):
    out, ran = [], 0
    nodes = {n["unique-id"]: n for n in arch.get("nodes", [])}
    for kind, eid, cid, checks in controls(arch):
        for c in checks:
            ran += 1; t = c["check"]; tag = f"{cid} ({kind} '{eid}')"; msg = c.get("message", "")
            if t == "forbid-pattern":
                rx = re.compile(c["regex"])
                for rel, f in files(repo, c["paths"], c.get("exclude", [])):
                    for n, line in enumerate(f.read_text(errors="ignore").splitlines(), 1):
                        if rx.search(line): out.append(f"VIOLATION {tag}: {msg}  [{rel}:{n}] {line.strip()[:80]}")
            elif t == "require-pattern":
                rx = re.compile(c["regex"])
                if not any(rx.search(f.read_text(errors="ignore")) for _, f in files(repo, c["paths"])):
                    out.append(f"VIOLATION {tag}: {msg}  [no match for /{c['regex']}/ in {c['paths']}]")
            elif t == "forbid-file":
                for rel, _ in files(repo, c["paths"]): out.append(f"VIOLATION {tag}: {msg}  [{rel}]")
            elif t in ("compose-socket-holders", "compose-images-pinned"):
                import yaml
                cp = repo / (compose or "compose.yaml")
                if not cp.exists(): out.append(f"VIOLATION {tag}: {msg}  [{cp.name} not found]"); continue
                svc = (yaml.safe_load(cp.read_text()) or {}).get("services", {})
                if t == "compose-socket-holders":
                    allowed = {(m.get("runtime") or {}).get("compose-service") for n in nodes.values() for m in n.get("metadata", []) if (m.get("runtime") or {}).get("mounts-docker-socket")}
                    for name, s in svc.items():
                        if any("docker.sock" in str(v) for v in s.get("volumes", [])) and name not in allowed:
                            out.append(f"VIOLATION {tag}: {msg}  [service '{name}' mounts docker.sock]")
                else:
                    for name, s in svc.items():
                        img = s.get("image")
                        if not img: continue
                        digest = "@sha256:" in img
                        tag_part = img.split("/")[-1].split("@")[0]
                        has_tag = ":" in tag_part and not tag_part.endswith(":latest")
                        if not (digest or (has_tag and not c.get("require-digest"))):
                            out.append(f"VIOLATION {tag}: {msg}  [service '{name}' image '{img}']")
            elif t == "tf-attribute":
                if not tfshow: out.append(f"VIOLATION {tag}: {msg}  [no --tfshow plan JSON given]"); continue
                found = [r for r in tf_resources(json.load(open(tfshow))) if r["type"] == c["resource-type"] and c.get("address", r["address"]) == r["address"]]
                if not found: out.append(f"VIOLATION {tag}: {msg}  [no {c.get('address') or c['resource-type']} in plan]")
                for r in found:
                    vals = tf_get(r["values"], c["attribute"]) or [None]   # absent or unknown at plan time -> None -> violation
                    for v in vals:
                        ok = (v == c["equals"]) if "equals" in c else (v in c["in"])
                        if not ok: out.append(f"VIOLATION {tag}: {msg}  [{r['address']}: {c['attribute']} = {v!r}]")
            elif t == "paths-must-traverse":
                ps = graph_paths(arch, c["from"], c["to"])
                if not ps: out.append(f"VIOLATION {tag}: {msg}  [no path {c['from']} -> {c['to']} in the model]")
                for p in ps:
                    types = {nodes[x]["node-type"] for x in p if x in nodes}
                    if any(x not in types for x in c.get("must-pass-type", [])) or any(x not in p for x in c.get("must-pass-id", [])):
                        out.append(f"VIOLATION {tag}: {msg}  [path skips a required hop: {' -> '.join(p)}]")
            else:
                out.append(f"VIOLATION {tag}: unknown check type '{t}'")
    return ran, out

if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--arch", required=True); ap.add_argument("--repo", required=True)
    ap.add_argument("--compose", help="compose file, relative to --repo (default compose.yaml)")
    ap.add_argument("--tfshow", help="path to `terraform|tofu show -json` output")
    a = ap.parse_args(); ran, v = run(json.load(open(a.arch)), Path(a.repo), a.compose, a.tfshow)
    print("\n".join(v) if v else f"All {ran} enforcement checks pass"); sys.exit(1 if v else 0)
