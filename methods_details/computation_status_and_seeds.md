# Project status

Complete: no
Primary and decomposition summaries complete: yes

Checkpoint measured 2026-12-08 11:37:43 CST.

- Setup, immutable source audit and recoding complete. Occurrence, three distinct ratings, six binary variants, a dictionary and audit data are on disk.
- R 4.5.0, GGMNIRA 0.1.0, nodeIdentifyR 1.0.0, IsingFit 0.4, qgraph 1.10.1, bootnet 1.9.1, archived official IsingSampler 0.2.4. GitHub packages use pinned local Git sources after GitHub API installation failed. Manifests are in `03_results/`.
- Study 1 full-sample point models and diagnostics complete. Study 3 bidirectional point outputs and construct-joint Gaussian projections complete.
- Study 2 GGM fits complete and 6 of six thresholded Ising models saved. Whole-network reference comparison, same-binary probability calibration and separate GGM-only comparisons available.
- Paired draws saved: 1000 for GGM-only grid, 1000 for primary Ising/GGM grid, 250 for full decomposition. GGM pilot target 250, extension target 1,000. Primary Ising/GGM pilot target 200, formal target 1,000. Counts are attempted draws, with convergence checks in supplements.
- Summaries on disk use 1000 GGM-only draws and 1000 primary draws. Supplemental Ising moment bootstrap has 200 saved and 200 summarized. Decomposition has 250 summarized out of the formal target of 250, including the initial eight pilot draws.
- Study 4 screening saved 50 of 50 requested outer replications per scenario (50 in published summaries). The targeted interval calibration saved 100 of 100 outer replications per condition with 60 inner resamples (100 in published summaries).
- Point sensitivities: ordinal GGM complete; occurrence Ising complete.
- Supplemental conditioning check completed for the point samples and 50 paired draws. Ising fixed-fit Monte Carlo diagnostic has 20 of 20 baseline batches.
- Seeds: Study 1 11261001; Study 2 21261000 + grid index; bootstrap draw 12000000 + replicate ID and stream 13000000 + 100 × replicate ID + configuration index; sensitivity 22261000 + 100 × representation index + sensitivity index; simulation 41300000 + 100 × replicate ID + scenario index; nested simulation 42200000 + 100 × replicate ID + scenario index; fixed-fit Ising moment check 25261000 + batch index; paired moment check 16261000 + draw ID.
- Active R commands: none detected.
- Latest completed decomposition draw saved 2026-12-07 02:07:20 CST.
- Decomposition has 0 saved per-configuration checkpoints across 0 unfinished draws. Latest partial checkpoint: none saved. Partial files do not count as completed paired draws.
- The original post-GGM shell matched itself. Screening resumed from the first 20 checkpoints. Run 01 subsequently exited, and the primary, decomposition and moment grids were continued from their saved draws after confirming their original R processes had exited.
- The earlier pilot continuation is logged in `08_logs/checkpoint_continuation.log`. The formal primary run is logged in `08_logs/primary_formal_1000_wrapper.log`. Marked Results paragraphs are regenerated from the summary tables.
- The formal decomposition job and its post-run refresh are logged in `08_logs/decomposition_formal_250_wrapper.log`.
- The full-sample conditioning sensitivity covers all six thresholded GGMs. It uses the existing Gaussian estimator and a separate checkpoint directory.
- The exploratory same-input probability calibration covers the six thresholded point representations and reuses saved fits.
- The direct-versus-moment Ising diagnostic reads saved paired draws, verifies the fitted edges and perturbation doses, and summarizes rank agreement without new refits or sampling.
- The revised manuscript, Chinese summary, point projection identity audit, figure legends and formatted tables are available at the current evidence checkpoint. Recruitment, ethics and questionnaire-adaptation information await investigator verification.
- The [December 8 delivery archive](09_delivery/NIRA_methods_results_2026-12-08.zip) contains the refreshed Word exports, figures, tables, and supplements. See the [deliverable index](07_manuscript/DELIVERABLE_INDEX.md).
- Recruitment, ethics and questionnaire-adaptation verification remain open. Resampling estimates have finite Monte Carlo precision. The supplied file has no centre identifiers.

## Resume commands

The commands skip completed checkpoints. Check running R processes before continuing any grid. The formal primary and decomposition grids use the exact commands below.

The legacy continuation script targets only 200 primary and eight decomposition draws. Use the formal commands below for interrupted formal grids.

```bash
bash 01_code/resume.sh 21_study2_decomposition
bash 01_code/resume.sh 22_empirical_sensitivity ising
bash 01_code/resume.sh 12_paired_bootstrap 1000 2 ggm
bash 01_code/resume.sh 12_paired_bootstrap 1000 5 primary
bash 01_code/resume.sh 12_paired_bootstrap 250 6 decomposition
bash 01_code/resume.sh 25_ising_tilt_precision_check 20 1
bash 01_code/resume.sh 41_study4_simulation 50 2
bash 01_code/resume.sh 42_study4_projection_inference 100 60 2
bash 01_code/resume.sh 16_ising_tilt_bootstrap_sensitivity 200 2
bash 01_code/92_refresh_deliverables.sh
```

To publish a new interim decomposition snapshot from fully saved draws, use `bash 01_code/92_refresh_deliverables.sh decomposition`. It uses the refresh lock and does not rerun completed model grids or primary summaries.

Resume primary only when fewer than 1,000 primary draws are saved and no copy is running. Run formal decomposition only after the primary grid is complete and has exited. Refresh and verify deliverables after completion.
