#!/usr/bin/env bash
# After round 3 finishes: merge, verify, train policy 3, evaluate it.
set -uo pipefail
while ! grep -q EXIT= ~/r3.log; do sleep 30; done
echo "== r3 done $(date +%T)"
(
source ~/cp-gen.sh
uv run python merge_ds.py cutlery-r3-merged cutlery-r2-merged cutlery-r3-far 2>&1 | grep -E "MERGED|Error|Traceback"
uv run python scripts/store.py ingest --dataset datasets/ann1208/cutlery-r3-merged 2>&1 | grep Wrote
uv run python scripts/store.py verify --store stores/cutlery-r3-merged --spec my_specs/cutlery_arrangement/object_pose_iter3.ttl \
  my_specs/cutlery_arrangement/image_augmentation.ttl my_specs/cutlery_arrangement/object_property.ttl --format text > ~/verify_r3m.txt 2>&1
echo "== verify exit $?"
grep -E "^\[|RESULT|VIOLATION" ~/verify_r3m.txt
)
echo "== train $(date +%T)"
bash ~/train.sh cutlery-r3-merged act_r3 40000 > ~/t3.log 2>&1; echo "train exit $?"
echo "== eval $(date +%T)"
bash ~/rollout.sh act_r3 r3 50 10 ~/snap_r3 > ~/e3.log 2>&1; echo "eval exit $?"
grep -E "Final success" ~/e3.log
echo EXIT=0
