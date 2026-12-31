"""Push a local LeRobot dataset to the Hub (public) and print the commit of main.  usage: push_ds.py <name>"""
import sys
from huggingface_hub import HfApi
from lerobot.datasets.lerobot_dataset import LeRobotDataset

name = sys.argv[1]
repo = f"ann1208/{name}"
ds = LeRobotDataset(repo, root=f"datasets/{repo}")
ds.push_to_hub(tags=["LeRobot", "cutlery-arrangement", "isaac-sim", "franka"], private=False)
info = HfApi().dataset_info(repo)
print(f"PUSHED https://huggingface.co/datasets/{repo} commit {info.sha} episodes {ds.meta.total_episodes}")
