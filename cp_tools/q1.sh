#!/usr/bin/env bash
# Instance 1 after policy 5: resume it to 6 passes (act_r5x, 310k steps), then evaluate it here (seeds 42 and 43).
set -uo pipefail
while ! grep -q '^EXIT=' ~/p5.log; do sleep 60; done
echo "== act_r5 done $(date +%T): $(grep 'train exit' ~/p5.log)"
cd ~/cp/outputs/train
mkdir -p act_r5x/checkpoints
cp -a act_r5/checkpoints/210000 act_r5x/checkpoints/210000
ln -sfn 210000 act_r5x/checkpoints/last
python3 - <<'PY'
import json, pathlib
p = pathlib.Path("act_r5x/checkpoints/210000/pretrained_model/train_config.json")
c = json.loads(p.read_text()); c["output_dir"] = "outputs/train/act_r5x"; c["job_name"] = "act_r5x"
p.write_text(json.dumps(c, indent=4)); print("resume config ready", c["steps"])
PY
cd ~/cp
pkill -f 'prune.sh act_r5$'
tmux new-session -d -s prune2 "bash ~/prune.sh act_r5x >> ~/prune.log 2>&1"
echo "== resume to 310000 $(date +%T)"
(source ~/cp-gen.sh && uv run lerobot-train --config_path=outputs/train/act_r5x/checkpoints/last/pretrained_model/train_config.json --resume=true --steps=310000 > ~/t5x.log 2>&1); echo "resume exit $?"
cd ~
for s in 42 43; do
  echo "== eval act_r5x seed $s $(date +%T)"
  ROLL_EXTRA="--seed $s" env -u LD_LIBRARY_PATH bash ~/rollout2.sh act_r5x r5x_s$s 50 10 ~/snap_r5x_s$s > ~/e_r5x_s$s.log 2>&1
  echo "   $(grep 'Final success' ~/e_r5x_s$s.log)"
done
echo EXIT=0
