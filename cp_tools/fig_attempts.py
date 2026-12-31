"""Scripted-policy attempts: start positions coloured by success, and failure modes.
usage: python fig_attempts.py out.png label=attempts.jsonl [label=...]"""
import json, sys
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle
import numpy as np

EVAL = {"fork": (7.05, 3.05), "knife": (6.95, 3.15)}
PLATE = (7.0, 2.9)
BASE = (7.0, 2.4)

def mode(a):
    """Why an attempt failed, from where the objects ended up."""
    if a["success"]:
        return "success"
    plate = np.array(a["end"]["plate"])
    out = []
    for k, sign in (("fork", -1), ("knife", +1)):
        s, e = np.array(a["start"][k]), np.array(a["end"][k])
        d = e - plate - np.array([sign * .12, 0])
        if np.abs(d).max() <= .05:
            continue
        out.append(f"{k} not moved" if np.linalg.norm(e - s) < .01 else f"{k} off target")
    return ", ".join(out) or "other"

out, sets = sys.argv[1], [a.split("=", 1) for a in sys.argv[2:]]
fig, axes = plt.subplots(1, len(sets), figsize=(5.2 * len(sets), 4.6), squeeze=False)
for ax, (label, path) in zip(axes[0], sets):
    rows = [json.loads(l) for l in open(path)]
    modes = {}
    for a in rows:
        modes[mode(a)] = modes.get(mode(a), 0) + 1
    ok = sum(a["success"] for a in rows)
    print(f"{label}: {ok}/{len(rows)} success; modes {modes}")
    for k, c in (("fork", "#c2185b"), ("knife", "#ef6c00")):
        ex, ey = EVAL[k]
        ax.add_patch(Rectangle((ex - .05, ey - .05), .1, .1, fill=False, ls="--", ec=c))
        for a in rows:
            x, y = a["start"][k]
            ax.scatter(x, y, s=22, marker="o" if a["success"] else "x", c=c if a["success"] else "#222",
                       lw=1)
    for r in (.75, .80):
        ax.add_patch(plt.Circle(BASE, r, fill=False, ec="#1565c0", lw=.7, ls=":"))
        ax.text(BASE[0] - .2, BASE[1] + np.sqrt(r**2 - .04) + .004, f"{r:.2f} m from base", fontsize=6.5, color="#1565c0")
    ax.set_xlim(6.82, 7.18); ax.set_ylim(2.93, 3.27); ax.set_aspect("equal")
    ax.set_xlabel("x (m)"); ax.set_ylabel("y (m)")
    ax.set_title(f"{label}: {ok}/{len(rows)} succeeded\n(o = success, coloured by object; x = failed attempt)", fontsize=9)
fig.tight_layout(); fig.savefig(out, dpi=150); print("wrote", out)
