#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export TZ=Asia/Shanghai
previous=""
while true; do
  state="$(find 03_results -type f \( -name 'paired_*.rds' -o -name 'moments_*.rds' -o -name 'run_*.rds' -o -name 'rep_*.rds' \) | wc -l)"
  if [[ "$state" != "$previous" ]]; then
    bash 01_code/resume.sh 94_status
    previous="$state"
  fi
  if ! pgrep -f '/bin/exec/R .*--file=01_code/(12_paired_bootstrap|16_ising_tilt_bootstrap_sensitivity|25_ising_tilt_precision_check|41_study4_simulation|42_study4_projection_inference)\.R' >/dev/null; then
    if [[ ${1:-} != status-only ]]; then bash 01_code/92_refresh_deliverables.sh; fi
    exit
  fi
  sleep 45
done
