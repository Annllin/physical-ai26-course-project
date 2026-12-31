"""Merge local LeRobot datasets.  usage: merge_ds.py <out_name> <in_name> [<in_name> ...]"""
import sys
from lerobot.datasets.dataset_tools import merge_datasets
from lerobot.datasets.lerobot_dataset import LeRobotDataset

out, ins = sys.argv[1], sys.argv[2:]
dss = [LeRobotDataset(f"ann1208/{n}", root=f"datasets/ann1208/{n}") for n in ins]
merged = merge_datasets(dss, output_repo_id=f"ann1208/{out}", output_dir=f"datasets/ann1208/{out}")
print("MERGED", out, "episodes", merged.meta.total_episodes, "frames", merged.meta.total_frames,
      "from", [(n, d.meta.total_episodes) for n, d in zip(ins, dss)])
