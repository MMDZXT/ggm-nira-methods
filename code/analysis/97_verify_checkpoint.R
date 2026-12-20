# Verify artifact structure and source integrity without rerunning any model.
paths <- c("11_study1_point", "12_paired_bootstrap", "13_bootstrap_summary",
           "21_study2_decomposition", "31_study3_bidirectional_bridge",
           "41_study4_simulation", "42_study4_projection_inference", "90_figures", "91_tables",
           "95_manuscript_results", "17_ising_response_agreement", "18_primary_rank_frequency_audit", "27_projection_identity_audit", "28_paired_cutpoint_agreement")
for (p in file.path("01_code", paste0(paths, ".R"))) invisible(parse(p))
sources <- read.csv("03_results/source_manifest.csv")
stopifnot(identical(unname(tools::md5sum(sources$source_file)), sources$md5))
reps <- readRDS("02_data/representations.rds")
dictionary <- read.csv("02_data/data_dictionary.csv")
stopifnot(length(reps) == 10L, identical(names(reps)[1:4],
  c("occurrence", "frequency", "severity", "distress")))
stopifnot(identical(unique(dictionary$node[dictionary$domain == "psychological"]),
                    c("Wor", "Ten", "Irr", "Sad", "Anx")))
for (rep in names(reps)) {
  x <- read.csv(file.path("02_data", paste0(rep, ".csv")))
  stopifnot(identical(x$row_id, 1:1866), ncol(x) == 31L,
            isTRUE(all.equal(x[-1], reps[[rep]], check.attributes = FALSE)))
}
single <- read.csv("05_tables/tab02_study1_point_ranks.csv")
decomposed <- read.csv("05_tables/tab03_study2_point_ranks.csv")
bridge <- read.csv("05_tables/tab05_study3_bridge_priorities.csv")
simulation <- read.csv("05_tables/tab06_study4_simulation.csv")
stopifnot(nrow(single) == 120L, nrow(decomposed) == 510L, nrow(bridge) == 150L,
          all(table(bridge$source_domain, bridge$configuration) ==
                c(25L, 5L)), all(simulation$planned >= 20L))
calibration <- read.csv("06_supplement/simulation_interval_calibration_summary.csv")
replicates <- read.csv("06_supplement/simulation_interval_calibration_replicates.csv")
stopifnot(nrow(calibration) == 4L, all(calibration$inner_B == 60L),
          all(table(replicates$scenario) == unique(calibration$outer_B)),
          all(calibration$usable <= calibration$outer_B))
audit <- read.csv("06_supplement/native_priority_identity_audit.csv")
stopifnot(nrow(audit) == nrow(decomposed), max(abs(audit$identity_residual)) < 1e-6)
candidate_path <- "06_supplement/primary_joint_candidate_selection.csv"
if (file.exists(candidate_path)) {
  candidates <- read.csv(candidate_path)
  candidate_summary <- read.csv("06_supplement/primary_joint_candidate_selection_summary.csv")
  overlap <- subset(read.csv("06_supplement/primary_rank_agreement_frequencies.csv"), domain == "all")
  stopifnot(setequal(candidates$node, single$node), !anyDuplicated(candidates$node),
            nrow(candidate_summary) == 1L, all(candidates$usable_draws == candidate_summary$usable_draws),
            all(candidates$joint_selection_probability >= 0),
            all(candidates$joint_selection_probability <= candidates$eligible_draws / candidates$usable_draws),
            isTRUE(all.equal(sum(candidates$joint_selection_probability),
                             candidate_summary$mean_expected_candidates)),
            candidate_summary$draws_with_any_eligible_node <= overlap$overlap_pairs - overlap$zero_jaccard)
}
threshold_path <- "06_supplement/threshold_point_probability_calibration_summary.csv"
if (file.exists(threshold_path)) {
  threshold <- read.csv(threshold_path)
  node_calibration <- read.csv("06_supplement/threshold_point_probability_calibration_nodes.csv")
  stopifnot(!anyDuplicated(threshold$representation),
            setequal(threshold$representation, grep("_ge[23]$", names(reps), value = TRUE)),
            setequal(node_calibration$representation, threshold$representation))
  for (i in seq_len(nrow(threshold))) {
    row <- threshold[i, ]
    nodes <- subset(node_calibration, representation == row$representation)
    usable <- subset(nodes, feasible)
    stopifnot(setequal(nodes$node, single$node), !anyDuplicated(nodes$node),
              nrow(nodes) == row$n_nodes, nrow(usable) == row$feasible,
              isTRUE(all.equal(cor(usable$ising_off_source_rank, usable$ggm_off_source_rank,
                                   method = "spearman"), row$calibrated_spearman)))
  }
}
# Verify the analysis snapshot against the saved draws, even during an active grid.
decomposition_diagnostics <- read.csv("06_supplement/bootstrap_decomposition_diagnostics.csv")
draw_ids <- sort(unique(decomposition_diagnostics$draw))
configurations <- sort(unique(decomposed$configuration))
stopifnot(length(draw_ids) > 0L,
          setequal(decomposition_diagnostics$configuration, configurations),
          all(table(decomposition_diagnostics$draw, decomposition_diagnostics$configuration) == 1L))
for (i in draw_ids) {
  file <- sprintf("paired_%05d.rds", i)
  draw <- readRDS(file.path("03_results/bootstrap_decomposition_v1", file))
  ggm <- readRDS(file.path("03_results/bootstrap_ggm_v1", file))
  primary <- readRDS(file.path("03_results/bootstrap_primary_v1", file))
  set.seed(12000000L + i)
  expected_rows <- sample.int(nrow(reps$occurrence), replace = TRUE)
  stopifnot(draw$index == i, primary$index == i, ggm$index == i,
            identical(draw$rows, expected_rows),
            identical(draw$rows, primary$rows), identical(draw$rows, ggm$rows),
            identical(sort(names(draw$models)), configurations))
  diagnostics <- subset(decomposition_diagnostics, draw == i)
  for (configuration in configurations) {
    model <- draw$models[[configuration]]
    recorded <- diagnostics[diagnostics$configuration == configuration, ]
    stopifnot(recorded$success == is.null(model$error),
              recorded$near_pd == isTRUE(model$near_pd))
    if (!recorded$success) next
    groups <- c(list(model$joint), split(model$bridge, model$bridge$source_domain))
    for (ranks in groups) {
      stopifnot(nrow(ranks) > 0L, !anyDuplicated(ranks$node),
                all(is.finite(ranks$native_priority)),
                identical(as.numeric(ranks$rank), as.numeric(rank(-ranks$native_priority))))
    }
  }
}
cutpoint_file <- "06_supplement/paired_cutpoint_agreement_by_draw.csv"
if (file.exists(cutpoint_file)) {
  cutpoint <- read.csv(cutpoint_file)
  stopifnot(identical(sort(unique(cutpoint$draw)), draw_ids),
            setequal(cutpoint$attribute, c("frequency", "severity", "distress")),
            setequal(cutpoint$metric, c("spearman", "jaccard5")),
            all(table(cutpoint$draw, cutpoint$attribute, cutpoint$metric) == 1L),
            isTRUE(all.equal(cutpoint$difference, cutpoint$ge3 - cutpoint$ge2)))
}
message("Verified seeds, matching participant indices, diagnostic flags, and saved ranks for ", length(draw_ids),
        " summarized decomposition draws.")
panel_counts <- c(2L, 4L, 6L, 2L, 2L, 8L, 4L, 2L)
for (i in seq_along(panel_counts)) {
  panels <- list.files("04_figures/panels", sprintf("^fig%02d_.+_[a-h][.]pdf$", i))
  stopifnot(length(panels) == panel_counts[i])
}
for (ext in c("pdf", "svg", "png")) {
  plots <- list.files("04_figures", paste0("^fig0[1-8]_.+[.]", ext, "$"), full.names = TRUE)
  stopifnot(length(plots) == 8L, all(file.info(plots)$size > 1000))
  supplement <- file.path("06_supplement", paste0("figs01_bridge_selection_stability.", ext))
  stopifnot(file.exists(supplement), file.info(supplement)$size > 1000)
  if (file.exists("06_supplement/paired_cutpoint_agreement_summary.csv")) {
    cutpoint_figure <- file.path("06_supplement", paste0("figs03_paired_cutpoint_agreement.", ext))
    stopifnot(file.exists(cutpoint_figure), file.info(cutpoint_figure)$size > 1000)
  }
}
stopifnot(file.exists("05_tables/study_tables.html"),
          all(file.exists(file.path("07_manuscript", c("METHODS.md", "RESULTS.md", "SUMMARY_ZH.md")))))
message("Source integrity, data mapping, all four point or screening outputs and eight figure bundles verified.")
