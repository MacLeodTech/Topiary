#!/usr/bin/env python3
"""Graph policy over a CALM architecture: every simple path from SRC to DST must pass through a node satisfying a predicate."""
import json, sys, argparse
ap=argparse.ArgumentParser(); ap.add_argument("--arch",required=True); ap.add_argument("--from",dest="src",required=True)
ap.add_argument("--to",dest="dst",required=True); ap.add_argument("--must-pass-type",action="append",default=[]); ap.add_argument("--must-pass-id",action="append",default=[])
a=ap.parse_args(); d=json.load(open(a.arch)); nt={n["unique-id"]:n["node-type"] for n in d["nodes"]}
g={}
for r in d["relationships"]:
    c=r["relationship-type"].get("connects")
    if c: g.setdefault(c["source"]["node"],[]).append((c["destination"]["node"],r["unique-id"]))
bad=[];total=0
def dfs(n,path,rels):
    global total
    if n==a.dst:
        total+=1
        p=path
        if any(t not in {nt[x] for x in p} for t in a.must_pass_type) or any(i not in p for i in a.must_pass_id): bad.append((p,rels))
        return
    for m,rid in g.get(n,[]):
        if m not in path: dfs(m,path+[m],rels+[rid])
dfs(a.src,[a.src],[])
print(f"{total} path(s) from {a.src} to {a.dst}")
for p,r in bad: print("VIOLATION path skips required hop:", " -> ".join(p))
sys.exit(1 if bad else 0)
