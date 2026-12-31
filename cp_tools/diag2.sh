#!/usr/bin/env bash
# Scripted-policy diagnostic with state-machine overrides.  usage: diag2.sh <name> <attempts> <seed> [--sm_set ...]
set -uo pipefail
source ~/cp-sim.sh
name=$1; n=$2; seed=$3; shift 3; log=~/diag_${name}.jsonl
rm -f "$log"
python scripts/datagen/generate.py --task HCIS-CutleryArrangement-SingleArm-v0 --num_demos "$n" --num_envs 8 \
  --device cuda --enable_cameras --headless --seed "$seed" --cutlery_pick_order fork_first --attempt_log "$log" "$@"
