# Execution order, random seeds, and dependencies

This note summarizes the recorded execution order and random-number seeds of the GGM-NIRA / Ising-NIRA methodological validation. It is compiled from `code/analysis/` and from `computation_status_and_seeds.md`. No analysis was rerun to prepare this archive.

## Participant-level data (not included)

The empirical analyses read the source file `00_source/dsi_hemodialysis_symptoms.sav` (1,866 records, 207 variables; MD5 `ccceec4564bae815b6898f1bf98a0c31`; see `software/source_manifest.csv`). The source file and all derived record-level files (the occurrence, frequency, severity, and distress matrices and their thresholded variants in `02_data/`, and the record-level audit files) are **not** included in this archive. The original survey data are available from the author on request, because they contain participant demographic information that could permit re-identification.

## Execution order

Scripts are numbered in execution order. Run all scripts from the project root of the original analysis project.

| Step | Script(s) | Purpose |
| --- | --- | --- |
| 1 | `00_setup_and_versions.R`, `03_package_manifest.R`, `install_workspace_prerequisites.sh` | Environment setup; package and version manifests |
| 2 | `01_data_audit_and_recoding.R` | Source audit, coding checks, construction of the measurement representations and threshold variants |
| 3 | `10_network_helpers.R` | Shared fitting, perturbation, and response functions (sourced by later scripts) |
| 4 | `11_study1_point.R` | Study 1 full-sample point models |
| 5 | `14_network_diagnostics.R`, `15_edge_and_centrality_stability.R` | Network diagnostics and edge/centrality stability |
| 6 | `21_study2_decomposition.R` | Study 2 point decomposition (same data, different model; same model, different representation; cutpoints) |
| 7 | `31_study3_bidirectional_bridge.R` | Study 3 bidirectional bridge point outputs |
| 8 | `12_paired_bootstrap.R` | Paired participant bootstrap: GGM-only grid (1,000 draws), primary Ising/GGM grid (1,000 draws), full decomposition grid (250 draws); interrupted runs can be continued with `resume.sh` or `98_continue_interrupted_checkpoints.sh` |
| 9 | `13_bootstrap_summary.R`, `18_primary_rank_frequency_audit.R` | Resampling summaries |
| 10 | `16_ising_tilt_bootstrap_sensitivity.R`, `17_ising_response_agreement.R`, `25_ising_tilt_precision_check.R` | Ising moment (tilt) sensitivity and Monte Carlo precision diagnostics |
| 11 | `22_empirical_sensitivity.R`, `23_same_binary_calibration.R`, `24_latent_conditioning_sensitivity.R`, `26_decomposition_diagnostics.R`, `27_projection_identity_audit.R`, `28_paired_cutpoint_agreement.R` | Sensitivity analyses and audits |
| 12 | `41_study4_simulation.R`, `42_study4_projection_inference.R` | Study 4 screening simulation and nested Gaussian interval calibration |
| 13 | `80_candidate_synthesis.R`, `81_main_estimates_tables.R` | Candidate classification and main estimate tables |
| 14 | `90_figures.R`, `91_tables.R`, `92_refresh_deliverables.sh` | Original analysis figures, tables, and deliverable refresh |
| 15 | `93_resampling_report.R`, `94_status.R`, `95_manuscript_results.R`, `96_monitor_checkpoints.sh`, `97_verify_checkpoint.R` | Resampling report, status, manuscript result passages, checkpoint verification |
| 16 | `code/figures/*.R`, `code/figures/supplement/*.R` | Publication figures (Figures 1–5 and Supplemental Figures S1–S3) |

Formal resampling commands recorded in the status file (these skip completed checkpoints):

```bash
bash 01_code/resume.sh 12_paired_bootstrap 1000 2 ggm
bash 01_code/resume.sh 12_paired_bootstrap 1000 5 primary
bash 01_code/resume.sh 12_paired_bootstrap 250 6 decomposition
```

## Random seeds (as recorded)

| Component | Seed rule |
| --- | --- |
| Study 1 | 11261001 |
| Study 2 | 21261000 + grid index |
| Bootstrap draw | 12000000 + replicate ID; stream 13000000 + 100 × replicate ID + configuration index |
| Sensitivity | 22261000 + 100 × representation index + sensitivity index |
| Simulation | 41300000 + 100 × replicate ID + scenario index |
| Nested simulation | 42200000 + 100 × replicate ID + scenario index |
| Fixed-fit Ising moment check | 25261000 + batch index |
| Paired moment check | 16261000 + draw ID |

## Dependencies

- R 4.5.0.
- GGMNIRA 0.1.0, nodeIdentifyR 1.0.0, IsingFit 0.4, qgraph 1.10.1, bootnet 1.9.1, and the archived official IsingSampler 0.2.4 (pinned). GitHub-hosted packages were installed from pinned local Git sources. Source commits are listed in `software/github_commits.csv`.
- Full package list with versions: `software/package_versions.csv`. Session information: `software/*_session_info.txt`.

## Path note

The scripts and method documents retain the absolute paths of the original computing environment (for example, `/workspace/codex-nira-methodology-20261201/...`). These paths must be adjusted to the local project location before the scripts are rerun. The publication figure scripts read aggregate tables from the original analysis project and write to their original figure folders.
