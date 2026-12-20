#!/usr/bin/env bash
# Continue interrupted checkpoints independently of the interactive Codex session.
set -euo pipefail
cd "$(dirname "$0")/.."
export TZ=Asia/Shanghai
exec 9>08_logs/checkpoint_continuation.lock
flock -n 9 || exit 0

live() {
  ps -C R -o args= | awk -v script="$1" -v grid="$2" '
    index($0, "--file=01_code/" script ".R ") && (grid == "" || $NF == grid) { found = 1 }
    END { exit !found }'
}
continue_grid() {
  local script=$1 directory=$2 pattern=$3 target=$4 workers=$5 grid=${6:-}
  local saved
  local args=("$target" "$workers")
  if [[ -n "$grid" ]]; then args+=("$grid"); fi
  while live "$script" "$grid"; do sleep 20; done
  saved=$(find "$directory" -maxdepth 1 -type f -name "$pattern" | wc -l)
  if (( saved < target )); then
    printf '%s %s: continuing from %d of %d saved\n' "$(date -Is)" "$directory" "$saved" "$target"
    bash 01_code/resume.sh "$script" "${args[@]}"
  fi
}
continue_grid 12_paired_bootstrap 03_results/bootstrap_primary_v1 'paired_*.rds' 200 5 primary &
primary=$!
continue_grid 12_paired_bootstrap 03_results/bootstrap_decomposition_v1 'paired_*.rds' 8 2 decomposition &
decomposition=$!
continue_grid 16_ising_tilt_bootstrap_sensitivity 03_results/bootstrap_tilt_sensitivity_v1 'paired_*.rds' 200 2 &
moment=$!
(
  exec 8>08_logs/study4_screening_extension.lock
  flock 8
  continue_grid 41_study4_simulation 03_results/simulation_v1 'run_*.rds' 50 2
) &
screening=$!
for pid in "$primary" "$decomposition" "$moment" "$screening"; do
  if ! wait "$pid"; then
    printf '%s Checkpoint worker %s exited with an error\n' "$(date -Is)" "$pid"
  fi
done
bash 01_code/92_refresh_deliverables.sh
bash 01_code/resume.sh 97_verify_checkpoint
