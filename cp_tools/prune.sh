#!/usr/bin/env bash
# Keep disk free during a long run: delete checkpoints of <job> that are not a multiple of 50k, except the newest one.
# usage: prune.sh <job>   (runs until killed)
job=$1; d=~/cp/outputs/train/$job/checkpoints
while :; do
  newest=$(ls "$d" | grep -E '^[0-9]{6}$' | sort | tail -1)
  for c in $(ls "$d" | grep -E '^[0-9]{6}$'); do
    [ "$c" = "$newest" ] && continue
    [ $((10#$c % 50000)) -eq 0 ] && continue
    rm -r -- "${d:?}/${c:?}" && echo "$(date +%T) removed $c"
  done
  sleep 600
done
