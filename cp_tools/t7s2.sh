#!/usr/bin/env bash
# Instance 2: second-seed training of the iteration-6 policy, then its evaluation (seeds 42 and 43).  usage: t7s2.sh <steps>
cd ~/cp
bash ~/train.sh cutlery-r7-merged act_r7s2 "$1" --seed=2000 --save_freq=50000 > ~/t7s2.log 2>&1; echo "train exit $?" >> ~/e7s2.log
for s in 42 43; do
  ROLL_EXTRA="--seed $s" bash ~/rollout2.sh act_r7s2 r7s2_s$s 50 10 ~/snap_r7s2_s$s > ~/e_r7s2_s$s.log 2>&1
  echo "seed $s: $(grep 'Final success' ~/e_r7s2_s$s.log)" >> ~/e7s2.log
done
echo DONE >> ~/e7s2.log
