#!/bin/bash
# Iteration 6 relays (run on the Mac): round 7 instance 2 -> 1; merged set instance 1 -> 2, then the second-seed run on instance 2.
W="$(dirname "$0")/wait_remote.sh"
$W glows-cp2 '~/r7.log' 'EXIT=' 400 > /dev/null || { echo "r7 not finished"; exit 1; }
echo "$(date +%T) r7 done: $(ssh glows-cp2 'tail -1 ~/r7.log')"
ssh glows-cp2 'tar -C ~/cp/datasets/ann1208 -cf - cutlery-r7-ret0' | ssh glows-cp 'tar -C ~/cp/datasets/ann1208 -xf -'
a=$(ssh glows-cp2 'cd ~/cp/datasets/ann1208/cutlery-r7-ret0 && find . -type f | sort | xargs md5sum | md5sum')
b=$(ssh glows-cp 'cd ~/cp/datasets/ann1208/cutlery-r7-ret0 && find . -type f | sort | xargs md5sum | md5sum')
[ "$a" = "$b" ] || { echo "r7 copy mismatch"; exit 1; }
ssh glows-cp 'touch ~/r7_ready'; echo "$(date +%T) r7 copied to instance 1"
$W glows-cp '~/p6.log' '== train' 600 > /dev/null || { echo "merge not finished"; exit 1; }
ssh glows-cp 'tar -C ~/cp/datasets/ann1208 -cf - cutlery-r7-merged' | ssh glows-cp2 'tar -C ~/cp/datasets/ann1208 -xf -'
a=$(ssh glows-cp 'cd ~/cp/datasets/ann1208/cutlery-r7-merged && find . -type f | sort | xargs md5sum | md5sum')
b=$(ssh glows-cp2 'cd ~/cp/datasets/ann1208/cutlery-r7-merged && find . -type f | sort | xargs md5sum | md5sum')
[ "$a" = "$b" ] || { echo "merged copy mismatch"; exit 1; }
steps=$(ssh glows-cp "grep '== train' ~/p6.log | grep -o '[0-9]* steps' | grep -o '[0-9]*'")
ssh glows-cp2 "tmux new-session -d -s t7s2 'bash ~/t7s2.sh $steps'"
echo "$(date +%T) second-seed training started on instance 2 ($steps steps)"
