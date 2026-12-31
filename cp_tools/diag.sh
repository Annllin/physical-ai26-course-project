#!/usr/bin/env bash
# Scripted-policy diagnostic: no recording, attempt log only.  usage: diag.sh <order> <attempts> <seed>
set -uo pipefail
source ~/cp-sim.sh
order=$1; n=$2; seed=$3; log=~/diag_${order}.jsonl
rm -f "$log"
python scripts/datagen/generate.py --task HCIS-CutleryArrangement-SingleArm-v0 --num_demos "$n" --num_envs 8 \
  --device cuda --enable_cameras --headless --seed "$seed" --cutlery_pick_order "$order" --attempt_log "$log"
