"""Upload a trained checkpoint folder as a public model repo.  usage: push_model.py <job> <repo_name> <dataset_name> <success_text>"""
import json
import sys
from huggingface_hub import HfApi

job, name, ds, result = sys.argv[1:5]
repo = f"ann1208/{name}"
folder = f"outputs/train/{job}/checkpoints/last/pretrained_model"
steps = json.load(open(f"{folder}/train_config.json"))["steps"]
api = HfApi()
api.create_repo(repo, repo_type="model", private=False, exist_ok=True)
card = f"""---
library_name: lerobot
tags: [lerobot, act, robotics, cutlery-arrangement, isaac-sim, franka]
datasets: [{"ann1208/" + ds}]
---
# ACT policy for Cutlery Arrangement (Physical AI course project)

ACT (LeRobot `--policy.type=act`, chunk size 100, {steps:,} steps, batch 8) trained on
[ann1208/{ds}](https://huggingface.co/datasets/ann1208/{ds}).
Evaluation on `eval/cutlery_arrangement_eval.py` (50 episodes, seed 42): {result}.

Run with the course repository's `scripts/rollout.py --policy_type=lerobot-act --policy_checkpoint_path=<this folder>`.
"""
api.upload_folder(folder_path=folder, repo_id=repo, repo_type="model", commit_message=f"{job}: last checkpoint (step {steps})")
api.upload_file(path_or_fileobj=card.encode(), path_in_repo="README.md", repo_id=repo, repo_type="model", commit_message="model card")
print(f"PUSHED https://huggingface.co/{repo} commit {api.model_info(repo).sha}")
