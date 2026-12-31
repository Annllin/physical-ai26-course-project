"""Rollout outcomes over the start positions, with the training data behind them.
usage: python fig_rollout.py out.png "label=rollout.jsonl=datasets/ann1208/<train ds>[,more ds]" [...]"""
import glob, json, sys
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle
import numpy as np
import pandas as pd

EVAL = {"fork": (7.05, 3.05), "knife": (6.95, 3.15)}
COL = {"fork": "#c2185b", "knife": "#ef6c00"}

def train_starts(roots):
    out = {"fork": [], "knife": []}
    for root in roots.split(","):
        df = pd.concat(pd.read_parquet(f) for f in sorted(glob.glob(f"{root}/data/*/*.parquet")))
        first = df[df.frame_index == 0]
        for k in out:
            out[k] += [v[:2] for v in first[f"object_position.{k}"]]
    return {k: np.array(v) for k, v in out.items()}

out, sets = sys.argv[1], [a.split("=", 2) for a in sys.argv[2:]]
fig, axes = plt.subplots(1, len(sets), figsize=(5.4 * len(sets), 4.8), squeeze=False)
for ax, (label, log, roots) in zip(axes[0], sets):
    eps = [json.loads(l) for l in open(log)]
    eps = [e for e in eps if e.get("type") == "episode" and e["status"] != "aborted"]
    ok = [e["status"] == "succeeded" for e in eps]
    tr = train_starts(roots)
    for k in ("fork", "knife"):
        ax.scatter(tr[k][:, 0], tr[k][:, 1], s=6, c=COL[k], alpha=.18, lw=0)
        ex, ey = EVAL[k]
        ax.add_patch(Rectangle((ex - .05, ey - .05), .1, .1, fill=False, ls="--", ec=COL[k]))
        for e, s in zip(eps, ok):
            x, y = e["factors"]["object_position"][k][:2]
            ax.scatter(x, y, s=30, marker="o" if s else "x", c=COL[k],
                       edgecolors="k" if s else None, lw=.6 if s else 1.2)
    ax.set_xlim(6.70, 7.20); ax.set_ylim(2.93, 3.27); ax.set_aspect("equal")
    ax.set_xlabel("x (m)"); ax.set_ylabel("y (m)")
    ax.set_title(f"{label}: {sum(ok)}/{len(ok)} succeeded\n(o success, x failure; faint dots = training starts)", fontsize=9)
    far = [s for e, s in zip(eps, ok) if e["factors"]["object_position"]["knife"][1] >= 3.15]
    print(f"{label}: {sum(ok)}/{len(ok)}; knife far {sum(far)}/{len(far)}; knife near {sum(ok) - sum(far)}/{len(ok) - len(far)}")
fig.tight_layout(); fig.savefig(out, dpi=150); print("wrote", out)
