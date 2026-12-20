#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
exec 9>08_logs/refresh_deliverables.lock
flock 9
run() { bash 01_code/resume.sh "$@"; }
refresh_decomposition() {
  if compgen -G '03_results/bootstrap_decomposition_v1/paired_*.rds' >/dev/null; then
    run 13_bootstrap_summary decomposition
    run 28_paired_cutpoint_agreement
  fi
}
if [[ ${1:-} == decomposition ]]; then
  refresh_decomposition
  run 90_figures decomposition
  run 93_resampling_report
  run 91_tables
  run 95_manuscript_results
  run 94_status
  run 97_verify_checkpoint
  exit
fi
if compgen -G '03_results/bootstrap_ggm_v1/paired_*.rds' >/dev/null; then
  run 13_bootstrap_summary ggm
  run 15_edge_and_centrality_stability ggm
fi
if compgen -G '03_results/bootstrap_primary_v1/paired_*.rds' >/dev/null; then
  run 13_bootstrap_summary primary
  run 15_edge_and_centrality_stability primary
fi
if compgen -G '03_results/bootstrap_tilt_sensitivity_v1/paired_*.rds' >/dev/null; then
  run 13_bootstrap_summary tilt_sensitivity
fi
refresh_decomposition
if [[ -f 03_results/bootstrap_primary_v1/paired_00001.rds && -f 03_results/bootstrap_tilt_sensitivity_v1/paired_00001.rds ]]; then
  run 17_ising_response_agreement
fi
run 93_resampling_report
run 80_candidate_synthesis
run 81_main_estimates_tables
run 90_figures
run 91_tables
run 95_manuscript_results
run 94_status
