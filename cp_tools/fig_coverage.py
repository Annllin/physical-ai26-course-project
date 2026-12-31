"""Start-state coverage figure for one or more LeRobot datasets (first frame of every episode).
usage: python fig_coverage.py out.png label=datasets/ann1208/<name> [label=...]"""
import glob, sys
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle
import numpy as np
import pandas as pd

EVAL = {"fork": (7.05, 3.05), "knife": (6.95, 3.15)}          # eval nominal, +-5 cm
SPEC = {"fork": (6.98, 7.12, 2.98, 3.12), "knife": (6.88, 7.02, 3.08, 3.22)}
PLATE = (7.0, 2.9)
COLORS = {"fork": "#c2185b", "knife": "#ef6c00"}

def starts(root):
    df = pd.concat(pd.read_parquet(f) for f in sorted(glob.glob(f"{root}/data/*/*.parquet")))
    first = df[df.frame_index == 0].sort_values("episode_index")
    return {k: np.stack(first[f"object_position.{k}"].to_numpy()) for k in ("fork", "knife")}, \
        np.stack(first["lighting.rect_light"].to_numpy())

out, sets = sys.argv[1], [a.split("=", 1) for a in sys.argv[2:]]
fig, axes = plt.subplots(len(sets), 2, figsize=(10, 4.1 * len(sets)), squeeze=False,
                         gridspec_kw={"width_ratios": [1.25, 1]})
for row, (label, root) in enumerate(sets):
    pos, light = starts(root)
    ax = axes[row][0]
    for k in ("fork", "knife"):
        ex, ey = EVAL[k]
        ax.add_patch(Rectangle((ex - .05, ey - .05), .1, .1, fill=False, ls="--", lw=1.2, ec=COLORS[k]))
        x0, x1, y0, y1 = SPEC[k]
        ax.add_patch(Rectangle((x0, y0), x1 - x0, y1 - y0, fill=True, alpha=.08, lw=0, fc=COLORS[k]))
        ax.scatter(pos[k][:, 0], pos[k][:, 1], s=12, c=COLORS[k], label=f"{k} start (n={len(pos[k])})")
    for sx, name in ((-.12, "fork goal"), (.12, "knife goal")):
        ax.add_patch(Rectangle((PLATE[0] + sx - .05, PLATE[1] - .05), .1, .1, fill=False, ec="#555", lw=.8, hatch="///"))
        ax.text(PLATE[0] + sx, PLATE[1] - .065, name, ha="center", va="top", fontsize=7, color="#555")
    ax.add_patch(plt.Circle(PLATE, .09, fill=False, ec="#999", lw=.8)); ax.text(*PLATE, "plate", ha="center", fontsize=7, color="#777")
    ax.set_xlim(6.68, 7.25); ax.set_ylim(2.78, 3.27); ax.set_aspect("equal")
    ax.set_xlabel("x (m)"); ax.set_ylabel("y (m)")
    ax.set_title(f"{label}: object start positions\n(dashed = evaluation range, shaded = spec area)", fontsize=9)
    ax.legend(fontsize=7, loc="upper left")
    ax = axes[row][1]
    ax.add_patch(Rectangle((2500, 3000), 5500, 3500, fill=True, alpha=.08, fc="#1565c0", ec="#1565c0", ls="--"))
    for i in (1, 2):
        ax.axvline(2500 + i * 5500 / 3, c="#bbb", lw=.6); ax.axhline(3000 + i * 3500 / 3, c="#bbb", lw=.6)
    ax.scatter(light[:, 0], light[:, 1], s=12, c="#1565c0")
    ax.set_xlim(2200, 8300); ax.set_ylim(2800, 6700)
    ax.set_xlabel("light intensity"); ax.set_ylabel("color temperature (K)")
    ax.set_title(f"{label}: lighting per episode\n(shaded = evaluation range = spec, 3x3 cells)", fontsize=9)
fig.tight_layout(); fig.savefig(out, dpi=150); print("wrote", out)
