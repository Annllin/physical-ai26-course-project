#!/usr/bin/env bash
# ACT training run.  usage: train.sh <dataset_name> <job_name> <steps> [extra lerobot-train flags...]
set -euo pipefail
source ~/cp-gen.sh
ds=$1; job=$2; steps=$3; shift 3
uv run lerobot-train \
  --dataset.repo_id=ann1208/$ds --dataset.root=datasets/ann1208/$ds \
  --policy.type=act --policy.device=cuda \
  --policy.chunk_size=100 --policy.n_action_steps=100 \
  --batch_size=8 --steps=$steps --save_freq=10000 --log_freq=100 --seed=1000 \
  --output_dir=outputs/train/$job --job_name=$job \
  --wandb.enable=false --policy.push_to_hub=false "$@"
