"""Per-cell training episodes and rollout success (knife and fork grids, lighting grid).
usage: cell_table.py <dataset_root> <rollout.jsonl>"""
import glob, json, sys
import numpy as np
import pandas as pd

AREA = {"fork": (6.98, 7.12, 2.98, 3.12), "knife": (6.88, 7.02, 3.08, 3.22)}
LIGHT = (2500, 8000, 3000, 6500)

def cell(v, box):
    x0, x1, y0, y1 = box
    i = int(np.clip((v[0] - x0) / (x1 - x0) * 3, 0, 2.999)); j = int(np.clip((v[1] - y0) / (y1 - y0) * 3, 0, 2.999))
    return i, j

root, log = sys.argv[1], sys.argv[2]
df = pd.concat(pd.read_parquet(f) for f in sorted(glob.glob(f"{root}/data/*/*.parquet")))
first = df[df.frame_index == 0]
eps = [json.loads(l) for l in open(log)]
eps = [e for e in eps if e.get("type") == "episode" and e["status"] != "aborted"]
for name, key, box, get in [
    ("fork", "object_position.fork", AREA["fork"], lambda e: e["factors"]["object_position"]["fork"]),
    ("knife", "object_position.knife", AREA["knife"], lambda e: e["factors"]["object_position"]["knife"]),
    ("light", "lighting.rect_light", LIGHT, lambda e: e["factors"]["lighting"]["rect_light"]),
]:
    tr = np.zeros((3, 3), int); ok = np.zeros((3, 3), int); n = np.zeros((3, 3), int)
    for v in first[key]:
        i, j = cell(v, box); tr[j, i] += 1
    for e in eps:
        i, j = cell(get(e), box); n[j, i] += 1; ok[j, i] += e["status"] == "succeeded"
    print(f"== {name}: rows j=2 (top, large y / color temp) .. j=0; cols i=0..2 (small to large x / intensity)")
    for j in (2, 1, 0):
        print("   " + "  ".join(f"train {tr[j, i]:3d} | roll {ok[j, i]}/{n[j, i]}" for i in range(3)))
    for j in (2, 1, 0):
        print(f"   row j={j}: train {tr[j].sum():3d}, rollout {ok[j].sum()}/{n[j].sum()}")
