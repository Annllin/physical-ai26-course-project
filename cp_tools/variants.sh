#!/usr/bin/env bash
# Scripted-policy variants for the far-knife drop, all on the same 80 start states (seed 12012, fork first).
cd ~/cp
while ! grep -q EXIT= ~/diag_base12.log 2>/dev/null; do sleep 20; done
run() { name=$1; shift; bash cp_tools/diag2.sh "$name" 80 12012 "$@" > ~/diag_$name.log 2>&1; python3 band.py ~/diag_$name.jsonl >> ~/variants.log; }
run ret0   --sm_set '_GRASP_RETREAT_PER_OBJECT={"fork": 0.025, "knife": 0.0}'
run z07    --sm_set '_GRASP_Z_OFFSET=0.07'
run z09    --sm_set '_GRASP_Z_OFFSET=0.09'
run yaw0   --sm_set '_GRIPPER_DOWN_YAW_OFFSET_RANGE=(0.0, 0.0)'
run slow   --sm_set '_MAX_CARTESIAN_DELTA=0.010'
run lift12 --sm_set '_LIFT_Z_OFFSET=0.12'
echo DONE >> ~/variants.log
