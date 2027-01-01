#!/usr/bin/env bash
# Instance 2: round 5b collection, and the evaluation queue (checkpoints copied in from instance 1).
set -uo pipefail
while ! grep -q EXIT= ~/setup.log; do sleep 30; done
tmux new-session -d -s r5b "source ~/cp-sim.sh && python scripts/datagen/generate.py --task HCIS-CutleryArrangement-SingleArm-v0 --num_demos 120 --num_envs 8 --device cuda --enable_cameras --headless --record --use_lerobot_recorder --lerobot_dataset_repo_id ann1208/cutlery-r5b-full --seed 9009 --cutlery_pick_order fork_first --attempt_log ~/attempts_r5b.jsonl > ~/r5b.log 2>&1; echo EXIT=\$? >> ~/r5b.log"
echo "== r5b started $(date +%T)"
# evaluation queue: one line per job in ~/evalq ("<job> <name> <horizon>"), run in order, done ones listed in ~/evaldone
touch ~/evalq ~/evaldone
while :; do
  job=$(grep -v -x -F -f ~/evaldone ~/evalq | head -1)
  if [ -z "$job" ]; then sleep 30; continue; fi
  set -- $job
  echo "== eval $1 as $2, horizon $3 $(date +%T)"
  ROLL_EXTRA="--policy_action_horizon $3" bash ~/rollout2.sh "$1" "$2" 50 10 ~/snap_$2 > ~/e_$2.log 2>&1
  echo "   $(grep 'Final success' ~/e_$2.log)"
  echo "$job" >> ~/evaldone
done
