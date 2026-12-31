"""Training-loss curves from lerobot-train logs.  usage: python fig_loss.py out.png label=log [label=log ...]"""
import re, sys
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

pat = re.compile(r"(\d+)/(\d+) \[[^\]]*\]INFO \S+ \S+ ot_train\.py:\d+ step:\S+ .*?loss:([\d.]+)")
out, runs = sys.argv[1], [a.split("=", 1) for a in sys.argv[2:]]
fig, ax = plt.subplots(figsize=(7, 3.6))
for label, path in runs:
    text = open(path, errors="replace").read().replace("\r", "\n")
    pts = np.array([(min(int(s) + 1, int(n)), float(l)) for s, n, l in pat.findall(text)])
    if not len(pts):
        print("no points in", path); continue
    ax.plot(pts[:, 0], pts[:, 1], lw=.6, alpha=.35)
    k = 10
    sm = np.convolve(pts[:, 1], np.ones(k) / k, mode="valid")
    ax.plot(pts[k - 1:, 0], sm, lw=1.6, label=f"{label}: final loss {pts[-5:, 1].mean():.3f}",
            color=ax.lines[-1].get_color())
    print(label, len(pts), "points; final avg", pts[-5:, 1].mean())
ax.set_yscale("log"); ax.set_xlabel("training step"); ax.set_ylabel("training loss (L1 + KL, log scale)")
ax.grid(alpha=.3, which="both"); ax.legend(fontsize=8)
fig.tight_layout(); fig.savefig(out, dpi=150); print("wrote", out)
