# Course project helper scripts (Cutlery Arrangement)

Scripts used for the course-project report, run on the GPU instance from the repository root.
`train.sh` and `rollout.sh` expect two small wrappers in the home folder that set up the environments:
`~/cp-gen.sh` (activates the general environment, `cd` into the repository) and `~/cp-sim.sh` (`source scripts/sim_env.sh`).

| Script | Purpose |
|---|---|
| `train.sh <dataset> <job> <steps> [flags]` | ACT training with the hyperparameters of the report (batch 8, chunk 100, seed 1000) |
| `rollout.sh <job> <name> [episodes] [envs] [snapshot_dir]` | evaluation on `eval/cutlery_arrangement_eval.py`, seed 42 (`ROLL_EXTRA`, `CKPT` optional) |
| `diag.sh`, `diag2.sh` | scripted-policy diagnostics without recording (`--attempt_log`, pick order, `--sm_set`) |
| `pipeline3.sh`, `pipeline4.sh`, `pipeline5.sh` | iterations 3–5: merge, verify, train (and evaluate) |
| `q1.sh`, `q2.sh` | job queues of the two GPU instances in iteration 5 (resume training, collection, evaluations) |
| `relay_ckpts.sh` | copy new checkpoints from one instance to the other and queue their evaluation |
| `variants.sh`, `band.py` | iteration 6: scripted-policy variants on identical starts, success by knife row |
| `pipeline6.sh`, `t7s2.sh`, `relay7.sh`, `wait_remote.sh` | iteration 6: collection with the improved expert on both instances, merge, two training seeds |
| `prune.sh <job>` | delete intermediate checkpoints during a long run (keeps every 50k and the newest) |
| `merge_ds.py` | merge local LeRobot datasets |
| `push_ds.py`, `push_model.py` | upload a dataset / checkpoint to the Hugging Face Hub |
| `fig_coverage.py`, `fig_attempts.py`, `fig_rollout.py`, `fig_loss.py`, `cell_table.py`, `montage.py` | report figures and tables |
