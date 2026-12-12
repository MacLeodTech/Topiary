#!/usr/bin/env python3
"""Compare a CALM architecture with what is actually deployed. Exit 1 on drift.
Adapters: compose (compose.yaml) | terraform (`tofu show -json` of a state, a plan or a refresh-only plan).
Nodes opt in with metadata: [{"runtime": {...}}]."""
import json, sys, argparse

def runtime(node):
    for m in node.get("metadata", []):
        if "runtime" in m: return m["runtime"]
    return None

def compose_inventory(path):
    import yaml
    d = yaml.safe_load(open(path)); nets = d.get("networks", {}) or {}
    inv = {}
    for name, s in d["services"].items():
        n = s.get("networks", [])
        n = list(n) if not isinstance(n, dict) else list(n)
        inv[name] = {
            "networks": n,
            "internal-networks": [x for x in n if (nets.get(x) or {}).get("internal", False)],
            "mounts-docker-socket": any("docker.sock" in str(v) for v in s.get("volumes", [])),
            "reaches-external-network": any(not (nets.get(x) or {}).get("internal", False) for x in n),
        }
    return inv, nets

def _has_resources(m):
    return bool(m.get("resources")) or any(_has_resources(c) for c in m.get("child_modules", []))

def terraform_inventory(path):
    """Deployed values from `tofu show -json` output of a state (values), a plan or a refresh-only
    plan (prior_state.values = what the cloud returned at refresh). planned_values is the LAST choice:
    in a plan it is the desired config, not the deployment (AC-S3)."""
    d = json.load(open(path)); inv = {}
    root = {}
    for v in (d.get("values"), (d.get("prior_state") or {}).get("values"), d.get("planned_values")):
        r = (v or {}).get("root_module") or {}
        if _has_resources(r): root = r; break
    def walk(mod):
        for r in mod.get("resources", []): inv[r["address"]] = {"type": r["type"], **r["values"]}
        for c in mod.get("child_modules", []): walk(c)
    walk(root); return inv

def tf_get(values, path):
    """Dotted lookup that flattens lists: 'container.image', 'tags.exposure'. Literal keys win."""
    if path in values: return values[path]
    cur = [values]
    for part in path.split("."):
        cur = [i[part] for c in cur for i in (c if isinstance(c, list) else [c]) if isinstance(i, dict) and part in i]
    flat = [x for c in cur for x in (c if isinstance(c, list) else [c])]
    return None if not flat else (flat[0] if len(flat) == 1 else flat)

def check(arch, inv, kind):
    findings = []; nodes = {n["unique-id"]: n for n in arch["nodes"]}
    key = "compose-service" if kind == "compose" else "terraform-address"
    mapped = {}
    for nid, n in nodes.items():
        rt = runtime(n)
        if not rt: continue
        res = rt.get(key)
        if res not in inv: findings.append(f"MISSING  node '{nid}' maps to {res!r}, not deployed"); continue
        mapped[nid] = res
        for k, want in rt.items():
            if k == key: continue
            if kind == "compose" and k in inv[res] and inv[res][k] != want:
                findings.append(f"DRIFT    node '{nid}': {k} is {inv[res][k]} in deployment, model says {want}")
            if kind == "terraform":
                have = tf_get(inv[res], k)
                if have != want: findings.append(f"DRIFT    node '{nid}': {k} is {have!r} deployed, model says {want!r}")
    # Only resource types the model maps are policed: the resource group etc. are plumbing, not nodes.
    scoped = {inv[m]["type"] for m in mapped.values()} if kind == "terraform" else None
    for res in inv:
        if scoped is not None and inv[res]["type"] not in scoped: continue
        if res not in mapped.values(): findings.append(f"UNMODELLED  {res} is deployed but not in the architecture")
    if kind == "compose":   # every modelled connection needs a shared network
        for r in arch["relationships"]:
            c = r["relationship-type"].get("connects")
            if not c: continue
            a, b = c["source"]["node"], c["destination"]["node"]
            if a in mapped and b in mapped:
                if not set(inv[mapped[a]]["networks"]) & set(inv[mapped[b]]["networks"]):
                    findings.append(f"UNREACHABLE  '{r['unique-id']}' ({a}->{b}) but they share no network")
        # forbidden reachability: the model has no edge, yet they share a network
        edges = {(r["relationship-type"]["connects"]["source"]["node"], r["relationship-type"]["connects"]["destination"]["node"])
                 for r in arch["relationships"] if "connects" in r["relationship-type"]}
        ids = list(mapped)
        for i, a in enumerate(ids):
            for b in ids[i+1:]:
                if set(inv[mapped[a]]["internal-networks"]) & set(inv[mapped[b]]["internal-networks"]) and (a, b) not in edges and (b, a) not in edges:
                    findings.append(f"UNDOCUMENTED PATH  '{a}' and '{b}' share a network but the model has no relationship")
    return findings

if __name__ == "__main__":
    p = argparse.ArgumentParser(); p.add_argument("--arch", required=True)
    p.add_argument("--compose"); p.add_argument("--terraform"); a = p.parse_args()
    arch = json.load(open(a.arch))
    inv, kind = (compose_inventory(a.compose)[0], "compose") if a.compose else (terraform_inventory(a.terraform), "terraform")
    f = check(arch, inv, kind)
    print("\n".join(f) if f else "No drift: deployment matches the architecture"); sys.exit(1 if f else 0)
