#!/usr/bin/env bash
# After round 4 finishes: merge the fork-first datasets, verify, train policy 4 (epochs matched to policy 2), evaluate.
set -uo pipefail
while ! grep -q EXIT= ~/r4.log; do sleep 30; done
echo "== r4 done $(date +%T)"
(
source ~/cp-gen.sh
uv run python merge_ds.py cutlery-r4-forkfirst cutlery-r2b-topup cutlery-r3-far cutlery-r4-near 2>&1 | grep -E "MERGED|Error|Traceback"
uv run python scripts/store.py ingest --dataset datasets/ann1208/cutlery-r4-forkfirst 2>&1 | grep Wrote
uv run python scripts/store.py verify --store stores/cutlery-r4-forkfirst --spec my_specs/cutlery_arrangement/object_pose_iter3.ttl \
  my_specs/cutlery_arrangement/image_augmentation.ttl my_specs/cutlery_arrangement/object_property.ttl --format text > ~/verify_r4.txt 2>&1
echo "== verify exit $?"
grep -E "^\[|RESULT|VIOLATION" ~/verify_r4.txt
)
frames=$(python3 -c "import json; print(json.load(open('$HOME/cp/datasets/ann1208/cutlery-r4-forkfirst/meta/info.json'))['total_frames'])")
steps=$(python3 -c "print(int(round(2.7 * $frames / 8, -3)))")
echo "== train $(date +%T): $frames frames -> $steps steps (2.7 epochs, as policy 2)"
bash ~/train.sh cutlery-r4-forkfirst act_r4 "$steps" > ~/t4.log 2>&1; echo "train exit $?"
echo "== eval $(date +%T)"
env -u LD_LIBRARY_PATH bash ~/rollout.sh act_r4 r4 50 10 ~/snap_r4 > ~/e4.log 2>&1; echo "eval exit $?"
grep -E "Final success" ~/e4.log
echo EXIT=0
