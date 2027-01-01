#!/usr/bin/env bash
# Evaluate a checkpoint on the graded eval file.  usage: [ROLL_EXTRA="--policy_action_horizon 25"] [CKPT=040000] rollout.sh <job> <name> [episodes] [num_envs] [snapshot_dir]
set -uo pipefail
source ~/cp-sim.sh
job=$1; name=$2; n=${3:-50}; envs=${4:-10}; snap=${5:-}
ckpt=outputs/train/$job/checkpoints/${CKPT:-last}/pretrained_model
extra=(); [ -n "$snap" ] && extra=(--snapshot_dir "$snap" --snapshot_every 120)
marker=$(mktemp); sleep 1
python scripts/rollout.py --task=eval/cutlery_arrangement_eval.py --policy_type=lerobot-act \
  --policy_checkpoint_path="$ckpt" --device=cuda --enable_cameras --headless \
  --eval_rounds="$n" --num_envs="$envs" --seed 42 "${extra[@]}" ${ROLL_EXTRA:-}
code=$?
# the log of this run: started after the marker and written for this checkpoint (other rollouts may run at the same time)
newest=$(python3 -c "
import json, os, sys
m = os.path.getmtime(sys.argv[1]); c = sys.argv[2]
fs = [os.path.join('outputs/rollout', f) for f in os.listdir('outputs/rollout') if f.endswith('.jsonl')]
fs = [f for f in fs if os.path.getmtime(f) >= m and json.loads(open(f).readline()).get('checkpoint') == c]
print(max(fs, key=os.path.getmtime) if fs else '')" "$marker" "$ckpt")
rm -f "$marker"
[ -n "$newest" ] && cp "$newest" ~/rollout_$name.jsonl && echo "rollout log -> ~/rollout_$name.jsonl (from $newest)"
exit $code
