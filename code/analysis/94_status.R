# Report completed on-disk work even while independent calculations are running.
count <- function(directory, pattern) length(list.files(directory, pattern))
n_ggm <- count("03_results/bootstrap_ggm_v1", "^paired_")
n_tilt_boot <- count("03_results/bootstrap_tilt_sensitivity_v1", "^paired_")
n_primary <- count("03_results/bootstrap_primary_v1", "^paired_")
decomposition_dir <- "03_results/bootstrap_decomposition_v1"
partial <- list.files(file.path(decomposition_dir, "partial_models"), "^fit_[0-9]+_.+[.]rds$",
                      full.names = TRUE)
complete <- list.files(decomposition_dir, "^paired_[0-9]+[.]rds$", full.names = TRUE)
n_decomp <- length(complete)
completed_ids <- sub("[.]rds$", "", sub("^paired_", "", basename(complete)))
partial_ids <- sub("_.+$", "", sub("^fit_", "", basename(partial)))
keep <- !partial_ids %in% completed_ids & file.exists(partial)
partial <- partial[keep]
partial_ids <- partial_ids[keep]
latest_checkpoint <- function(files) {
  times <- file.info(files)$mtime
  times <- times[!is.na(times)]
  if (length(times)) format(max(times), "%Y-%m-%d %H:%M:%S %Z") else "none saved"
}
n_mc <- count("03_results/simulation_v1", "^run_")
n_tilt <- count("03_results/ising_tilt_diagnostic_v1", "^moments_")
n_nested <- count("03_results/simulation_inference_b60_v1", "^rep_")
nested_summary <- "06_supplement/simulation_interval_calibration_summary.csv"
nested_reported <- if (file.exists(nested_summary)) max(read.csv(nested_summary)$outer_B) else 0L
screen_summary <- "05_tables/tab06_study4_simulation.csv"
screen_reported <- if (file.exists(screen_summary)) max(read.csv(screen_summary)$planned) else 0L
reported_n <- function(grid) {
  file <- file.path("06_supplement", paste0("bootstrap_", grid, "_diagnostics.csv"))
  if (!file.exists(file)) return(0L)
  length(unique(read.csv(file)$draw))
}
n_cut <- count("03_results/study2", "^ising_")
ggm_sensitivity <- file.exists("06_supplement/empirical_sensitivity_rank_agreement_ggm.csv")
ising_sensitivity <- file.exists("06_supplement/empirical_sensitivity_rank_agreement_ising.csv")
running <- system("ps -eo args", intern = TRUE)
running <- grep("^/usr/lib/R/bin/exec/R .*--file=01_code/", running, value = TRUE)
running <- unique(sub(".*--file=01_code/", "", running))
running <- running[!grepl("^94_status[.]R", running)]
active <- if (length(running)) paste(running, collapse = " | ") else "none detected"
formal_grids_summarized <- reported_n("primary") >= 1000L &&
  reported_n("decomposition") >= 250L
status <- c("# Project status", "", "Complete: no",
  sprintf("Primary and decomposition summaries complete: %s",
          if (formal_grids_summarized) "yes" else "no"),
  "",
  sprintf("Checkpoint measured %s.", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
  "",
  "- Setup, immutable source audit and recoding complete. Occurrence, three distinct ratings, six binary variants, a dictionary and audit data are on disk.",
  "- R 4.5.0, GGMNIRA 0.1.0, nodeIdentifyR 1.0.0, IsingFit 0.4, qgraph 1.10.1, bootnet 1.9.1, archived official IsingSampler 0.2.4. GitHub packages use pinned local Git sources after GitHub API installation failed. Manifests are in `03_results/`.",
  "- Study 1 full-sample point models and diagnostics complete. Study 3 bidirectional point outputs and construct-joint Gaussian projections complete.",
  sprintf("- Study 2 GGM fits complete and %d of six thresholded Ising models saved. Whole-network reference comparison, same-binary probability calibration and separate GGM-only comparisons available.", n_cut),
  sprintf("- Paired draws saved: %d for GGM-only grid, %d for primary Ising/GGM grid, %d for full decomposition. GGM pilot target 250, extension target 1,000. Primary Ising/GGM pilot target 200, formal target 1,000. Counts are attempted draws, with convergence checks in supplements.", n_ggm, n_primary, n_decomp),
  sprintf("- Summaries on disk use %d GGM-only draws and %d primary draws. Supplemental Ising moment bootstrap has %d saved and %d summarized. Decomposition has %d summarized out of the formal target of 250, including the initial eight pilot draws.", reported_n("ggm"), reported_n("primary"), n_tilt_boot, reported_n("tilt_sensitivity"), reported_n("decomposition")),
  sprintf("- Study 4 screening saved %d of 50 requested outer replications per scenario (%d in published summaries). The targeted interval calibration saved %d of 100 outer replications per condition with 60 inner resamples (%d in published summaries).", n_mc, screen_reported, n_nested, nested_reported),
  sprintf("- Point sensitivities: ordinal GGM %s; occurrence Ising %s.", if (ggm_sensitivity) "complete" else "pending", if (ising_sensitivity) "complete" else "pending"),
  sprintf("- Supplemental conditioning check completed for the point samples and 50 paired draws. Ising fixed-fit Monte Carlo diagnostic has %d of 20 baseline batches.", n_tilt),
  "- Seeds: Study 1 11261001; Study 2 21261000 + grid index; bootstrap draw 12000000 + replicate ID and stream 13000000 + 100 × replicate ID + configuration index; sensitivity 22261000 + 100 × representation index + sensitivity index; simulation 41300000 + 100 × replicate ID + scenario index; nested simulation 42200000 + 100 × replicate ID + scenario index; fixed-fit Ising moment check 25261000 + batch index; paired moment check 16261000 + draw ID.",
  sprintf("- Active R commands: %s.", active),
  sprintf("- Latest completed decomposition draw saved %s.", latest_checkpoint(complete)),
  sprintf("- Decomposition has %d saved per-configuration checkpoints across %d unfinished draws. Latest partial checkpoint: %s. Partial files do not count as completed paired draws.",
          length(partial), length(unique(partial_ids)), latest_checkpoint(partial)),
  "- The original post-GGM shell matched itself. Screening resumed from the first 20 checkpoints. Run 01 subsequently exited, and the primary, decomposition and moment grids were continued from their saved draws after confirming their original R processes had exited.",
  "- The earlier pilot continuation is logged in `08_logs/checkpoint_continuation.log`. The formal primary run is logged in `08_logs/primary_formal_1000_wrapper.log`. Marked Results paragraphs are regenerated from the summary tables.",
  if (file.exists("08_logs/decomposition_formal_250_wrapper.log"))
    "- The formal decomposition job and its post-run refresh are logged in `08_logs/decomposition_formal_250_wrapper.log`.",
  if (file.exists("06_supplement/threshold_point_conditioning_sensitivity.csv"))
    "- The full-sample conditioning sensitivity covers all six thresholded GGMs. It uses the existing Gaussian estimator and a separate checkpoint directory.",
  if (file.exists("06_supplement/threshold_point_probability_calibration_summary.csv"))
    "- The exploratory same-input probability calibration covers the six thresholded point representations and reuses saved fits.",
  "- The direct-versus-moment Ising diagnostic reads saved paired draws, verifies the fitted edges and perturbation doses, and summarizes rank agreement without new refits or sampling.",
  "- The revised manuscript, Chinese summary, point projection identity audit, figure legends and formatted tables are available at the current evidence checkpoint. Recruitment, ethics and questionnaire-adaptation information await investigator verification.",
  "- Recruitment, ethics and questionnaire-adaptation verification remain open. Resampling estimates have finite Monte Carlo precision. The supplied file has no centre identifiers.",
  "",
  "## Resume commands",
  "",
  "The commands skip completed checkpoints. Check running R processes before continuing any grid. The formal primary and decomposition grids use the exact commands below.",
  "",
  "The legacy continuation script targets only 200 primary and eight decomposition draws. Use the formal commands below for interrupted formal grids.",
  "",
  "```bash",
  "bash 01_code/resume.sh 21_study2_decomposition",
  "bash 01_code/resume.sh 22_empirical_sensitivity ising",
  "bash 01_code/resume.sh 12_paired_bootstrap 1000 2 ggm",
  "bash 01_code/resume.sh 12_paired_bootstrap 1000 5 primary",
  "bash 01_code/resume.sh 12_paired_bootstrap 250 6 decomposition",
  "bash 01_code/resume.sh 25_ising_tilt_precision_check 20 1",
  "bash 01_code/resume.sh 41_study4_simulation 50 2",
  "bash 01_code/resume.sh 42_study4_projection_inference 100 60 2",
  "bash 01_code/resume.sh 16_ising_tilt_bootstrap_sensitivity 200 2",
  "bash 01_code/92_refresh_deliverables.sh",
  "```",
  "",
  "To publish a new interim decomposition snapshot from fully saved draws, use `bash 01_code/92_refresh_deliverables.sh decomposition`. It uses the refresh lock and does not rerun completed model grids or primary summaries.",
  "",
  "Resume primary only when fewer than 1,000 primary draws are saved and no copy is running. Run formal decomposition only after the primary grid is complete and has exited. Refresh and verify deliverables after completion.")
staging <- tempfile(pattern = ".status_checkpoint-", tmpdir = "08_logs")
writeLines(status, staging)
stopifnot(file.rename(staging, "STATUS.md"))
