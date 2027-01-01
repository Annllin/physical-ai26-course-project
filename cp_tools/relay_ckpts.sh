#!/bin/bash
# Copy act_r5 checkpoints from instance 1 to instance 2 as they appear and queue their evaluation.
# usage: relay_ckpts.sh <step> [<step> ...]   (e.g. 100000 150000 210000)
for step in "$@"; do
  c=$(printf "%06d" "$step")
  while :; do
    ok=$(ssh -o BatchMode=yes -o ConnectTimeout=40 glows-cp "f=~/cp/outputs/train/act_r5/checkpoints/$c/training_state/training_step.json; [ -f \$f ] && [ \$(( \$(date +%s) - \$(stat -c %Y \$f) )) -gt 60 ] && echo yes" 2>/dev/null)
    [ "$ok" = yes ] && break
    sleep 120
  done
  ssh glows-cp "tar -C ~/cp/outputs/train -cf - act_r5/checkpoints/$c/pretrained_model" \
    | ssh glows-cp2 "tar -C ~/cp/outputs/train -xf - && mv ~/cp/outputs/train/act_r5/checkpoints/$c ~/cp/outputs/train/act_r5_$c && mkdir -p ~/cp/outputs/train/act_r5_$c/checkpoints && mv ~/cp/outputs/train/act_r5_$c/pretrained_model ~/cp/outputs/train/act_r5_$c/checkpoints/ && ln -sfn . ~/cp/outputs/train/act_r5_$c/checkpoints/last && echo 'act_r5_$c r5s$step 100' >> ~/evalq"
  echo "$(date +%T) step $step copied and queued"
done
echo "all done"
