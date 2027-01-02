#!/bin/bash
# wait until <file> on <host> contains <text>; give up after <max_min> minutes.  usage: wait_remote.sh <host> <file> <text> <max_min>
h=$1; f=$2; s=$3; max=${4:-240}; t0=$(date +%s)
while :; do
  ssh -o BatchMode=yes -o ConnectTimeout=40 "$h" "grep -q -- '$s' $f" 2>/dev/null && { ssh "$h" "cat $f"; exit 0; }
  [ $(( ($(date +%s) - t0) / 60 )) -ge "$max" ] && { echo "not yet after $max min"; exit 1; }
  sleep 90
done
