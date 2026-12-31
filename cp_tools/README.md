# Course project helper scripts (Cutlery Arrangement)

Scripts used for the course-project report, run on the GPU instance from the repository root.
`train.sh` and `rollout.sh` expect two small wrappers in the home folder that set up the environments:
`~/cp-gen.sh` (activates the general environment, `cd` into the repository) and `~/cp-sim.sh` (`source scripts/sim_env.sh`).

| Script | Purpose |
|---|---|
| `train.sh <dataset> <job> <steps>` | ACT training with the hyperparameters of the report (batch 8, chunk 100, seed 1000) |
| `rollout.sh <job> <name> [episodes] [envs] [snapshot_dir]` | evaluation on `eval/cutlery_arrangement_eval.py`, seed 42 |
| `diag.sh`, `diag2.sh` | scripted-policy diagnostics without recording (`--attempt_log`, pick order, `--sm_set`) |
| `pipeline3.sh` | iteration 3: merge, verify, train, evaluate |
| `merge_ds.py` | merge local LeRobot datasets |
| `push_ds.py`, `push_model.py` | upload a dataset / checkpoint to the Hugging Face Hub |
| `fig_coverage.py`, `fig_attempts.py`, `fig_rollout.py`, `fig_loss.py`, `cell_table.py`, `montage.py` | report figures and tables |
