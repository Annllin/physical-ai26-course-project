#!/usr/bin/env bash
# Evaluate a checkpoint on the graded eval file.  usage: rollout.sh <job> <name> [episodes] [num_envs] [snapshot_dir]
set -uo pipefail
source ~/cp-sim.sh
job=$1; name=$2; n=${3:-50}; envs=${4:-10}; snap=${5:-}
ckpt=outputs/train/$job/checkpoints/last/pretrained_model
extra=(); [ -n "$snap" ] && extra=(--snapshot_dir "$snap" --snapshot_every 120)
before=$(ls outputs/rollout/*.jsonl 2>/dev/null | wc -l)
python scripts/rollout.py --task=eval/cutlery_arrangement_eval.py --policy_type=lerobot-act \
  --policy_checkpoint_path="$ckpt" --device=cuda --enable_cameras --headless \
  --eval_rounds="$n" --num_envs="$envs" --seed 42 "${extra[@]}"
code=$?
newest=$(ls -t outputs/rollout/*.jsonl | head -1)
cp "$newest" ~/rollout_$name.jsonl && echo "rollout log -> ~/rollout_$name.jsonl (from $newest)"
exit $code
