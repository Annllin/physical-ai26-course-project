#!/usr/bin/env bash
# Iteration 6 on instance 1: improved expert (knife grasped at its origin, no retreat toward the robot).
# Collect round 7b here (round 7 is collected on instance 2 and copied here), merge, verify, train, evaluate.
set -uo pipefail
SM='_GRASP_RETREAT_PER_OBJECT={"fork": 0.025, "knife": 0.0}'
while ! grep -q DONE ~/e5.log 2>/dev/null; do sleep 30; done
echo "== collect r7b $(date +%T)"
(source ~/cp-sim.sh && python scripts/datagen/generate.py --task HCIS-CutleryArrangement-SingleArm-v0 --num_demos 144 --num_envs 8 \
  --device cuda --enable_cameras --headless --record --use_lerobot_recorder --lerobot_dataset_repo_id ann1208/cutlery-r7b-ret0 \
  --seed 14014 --cutlery_pick_order fork_first --sm_set "$SM" --attempt_log ~/attempts_r7b.jsonl > ~/r7b.log 2>&1); echo "r7b exit $?"
while [ ! -f ~/r7_ready ]; do sleep 30; done
echo "== r7 here $(date +%T)"
(
source ~/cp-gen.sh
uv run python merge_ds.py cutlery-r7-merged cutlery-r7-ret0 cutlery-r7b-ret0 2>&1 | grep -E "MERGED|Error|Traceback"
uv run python scripts/store.py ingest --dataset datasets/ann1208/cutlery-r7-merged 2>&1 | grep Wrote
uv run python scripts/store.py verify --store stores/cutlery-r7-merged --spec my_specs/cutlery_arrangement/object_pose_iter3.ttl \
  my_specs/cutlery_arrangement/image_augmentation.ttl my_specs/cutlery_arrangement/object_property.ttl --format text > ~/verify_r7.txt 2>&1
echo "== verify exit $?"
grep -E "^\[|RESULT|VIOLATION" ~/verify_r7.txt
)
touch ~/r7m_ready
frames=$(python3 -c "import json; print(json.load(open('$HOME/cp/datasets/ann1208/cutlery-r7-merged/meta/info.json'))['total_frames'])")
steps=$(python3 -c "print(int(round(4.0 * $frames / 8, -4)))")
echo "== train $(date +%T): $frames frames -> $steps steps (about 4 epochs)"
bash ~/train.sh cutlery-r7-merged act_r7 "$steps" --save_freq=50000 > ~/t7.log 2>&1; echo "train exit $?"
cd ~
for s in 42 43; do
  ROLL_EXTRA="--seed $s" env -u LD_LIBRARY_PATH bash ~/rollout2.sh act_r7 r7_s$s 50 10 ~/snap_r7_s$s > ~/e_r7_s$s.log 2>&1
  echo "== eval act_r7 seed $s: $(grep 'Final success' ~/e_r7_s$s.log)"
done
echo EXIT=0
