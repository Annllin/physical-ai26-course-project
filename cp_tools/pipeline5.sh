#!/usr/bin/env bash
# Iteration 5 on instance 1: wait for round 5 (here) and round 5b (collected on instance 2, copied here),
# merge with the fork-first set, verify, train longer.  Evaluations run on instance 2.
set -uo pipefail
while ! grep -q EXIT= ~/r5.log; do sleep 30; done
echo "== r5 done $(date +%T)"
while [ ! -f ~/r5b_ready ]; do sleep 30; done
echo "== r5b here $(date +%T)"
(
source ~/cp-gen.sh
uv run python merge_ds.py cutlery-r5-merged cutlery-r4-forkfirst cutlery-r5-full cutlery-r5b-full 2>&1 | grep -E "MERGED|Error|Traceback"
uv run python scripts/store.py ingest --dataset datasets/ann1208/cutlery-r5-merged 2>&1 | grep Wrote
uv run python scripts/store.py verify --store stores/cutlery-r5-merged --spec my_specs/cutlery_arrangement/object_pose_iter3.ttl \
  my_specs/cutlery_arrangement/image_augmentation.ttl my_specs/cutlery_arrangement/object_property.ttl --format text > ~/verify_r5.txt 2>&1
echo "== verify exit $?"
grep -E "^\[|RESULT|VIOLATION" ~/verify_r5.txt
)
frames=$(python3 -c "import json; print(json.load(open('$HOME/cp/datasets/ann1208/cutlery-r5-merged/meta/info.json'))['total_frames'])")
steps=$(python3 -c "print(int(round(4.0 * $frames / 8, -4)))")
echo "== train $(date +%T): $frames frames -> $steps steps (about 4 epochs)"
bash ~/train.sh cutlery-r5-merged act_r5 "$steps" > ~/t5.log 2>&1; echo "train exit $?"
echo EXIT=0
