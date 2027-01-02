"""Success of scripted attempts by knife row.  usage: band.py attempts.jsonl [...]"""
import json, sys
for f in sys.argv[1:]:
    rows = [json.loads(l) for l in open(f)]
    c = {"near": [0, 0], "mid": [0, 0], "far": [0, 0]}
    for r in rows:
        y = r["start"]["knife"][1]
        b = "near" if y < 3.1267 else ("mid" if y < 3.1733 else "far")
        c[b][0] += r["success"]; c[b][1] += 1
    tot = sum(r["success"] for r in rows)
    print(f"{f}: {tot}/{len(rows)}  " + "  ".join(f"{b} {v[0]}/{v[1]}" for b, v in c.items()))
