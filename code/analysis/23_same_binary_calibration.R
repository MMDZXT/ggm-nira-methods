# Exploratory calibration in the same observed binary representation.
source("01_code/10_network_helpers.R")
calibrate_binary <- function(ising, ggm, observed, ising_change = ising$response$change) {
  frequency <- colMeans(observed)
  nodes <- names(frequency)
  z0 <- qnorm(frequency)
  ising_change <- ising_change[nodes, nodes]
  # Calibrate target event probabilities at observed baseline occurrence margins.
  z_delta <- sweep(ggm$response$change[nodes, nodes], 1L, ggm$response$marginal_sd[nodes], "/")
  desired <- frequency + diag(ising_change)
  feasible <- desired > 0 & desired < 1 & diag(z_delta) != 0
  calibration <- rep(NA_real_, length(nodes))
  calibration[feasible] <- (qnorm(desired[feasible]) - z0[feasible]) / diag(z_delta)[feasible]
  calibrated <- sweep(pnorm(sweep(sweep(z_delta, 2L, calibration, "*"), 1L, z0, "+")),
                      1L, frequency, "-")
  stopifnot(isTRUE(all.equal(diag(calibrated)[feasible], diag(ising_change)[feasible],
                             check.attributes = FALSE)))
  spill <- function(x) -(colSums(x) - diag(x))
  out <- data.frame(node = nodes, observed_prevalence = frequency, feasible,
    matched_source_probability_change = diag(ising_change),
    calibrated_ggm_intercept_shift = -calibration * ggm$dose,
    ising_off_source_expected_count_reduction = spill(ising_change),
    ggm_off_source_expected_count_reduction = spill(calibrated))
  list(out = out, calibrated = calibrated, ising_change = ising_change)
}

args <- commandArgs(TRUE)
mode <- if (length(args)) args[1] else "occurrence"
stopifnot(mode %in% c("occurrence", "tilt", "threshold_point"))
data <- readRDS("02_data/representations.rds")
if (mode == "threshold_point") {
  representations <- grep("_ge[23]$", names(data), value = TRUE)
  stopifnot(length(representations) == 6L)
  fits <- lapply(representations, function(rep) {
    ising <- readRDS(file.path("03_results/study2", paste0("ising_", rep, ".rds")))
    ggm <- readRDS(file.path("03_results/study2", paste0("ggm_", rep, ".rds")))
    calibrated <- calibrate_binary(ising, ggm, data[[rep]])$out
    calibrated$representation <- rep
    nodes <- calibrated$node[calibrated$feasible]
    compare <- function(a, b) {
      rank_overlap(setNames(rank(-a), nodes), setNames(rank(-b), nodes))[c("spearman", "jaccard5")]
    }
    stopifnot(length(nodes) >= 5L)
    native <- compare(ising$response$priority[nodes], ggm$response$priority[nodes])
    # Preserve the actual ranks before CSV formatting can collapse near-ties.
    calibrated$ising_off_source_rank <- NA_real_
    calibrated$ggm_off_source_rank <- NA_real_
    calibrated$ising_off_source_rank[calibrated$feasible] <-
      rank(-calibrated$ising_off_source_expected_count_reduction[calibrated$feasible])
    calibrated$ggm_off_source_rank[calibrated$feasible] <-
      rank(-calibrated$ggm_off_source_expected_count_reduction[calibrated$feasible])
    matched <- rank_overlap(
      setNames(calibrated$ising_off_source_rank[calibrated$feasible], nodes),
      setNames(calibrated$ggm_off_source_rank[calibrated$feasible], nodes))
    list(nodes = calibrated,
         summary = data.frame(representation = rep, n_nodes = nrow(calibrated),
                              feasible = length(nodes), native_spearman = native[["spearman"]],
                              native_jaccard5 = native[["jaccard5"]],
                              calibrated_spearman = matched[["spearman"]],
                              calibrated_jaccard5 = matched[["jaccard5"]]))
  })
  nodes <- do.call(rbind, lapply(fits, "[[", "nodes"))
  summary <- do.call(rbind, lapply(fits, "[[", "summary"))
  write.csv(nodes, "06_supplement/threshold_point_probability_calibration_nodes.csv", row.names = FALSE)
  write.csv(summary, "06_supplement/threshold_point_probability_calibration_summary.csv", row.names = FALSE)
} else {
  ising <- readRDS("03_results/study1/ising_occurrence.rds")
  ggm <- readRDS("03_results/study2/ggm_occurrence.rds")
  suffix <- if (mode == "tilt") "_tilt" else ""
  ising_change <- if (mode == "tilt") {
    as.matrix(read.csv("06_supplement/ising_tilt_response_matrix.csv", row.names = 1, check.names = FALSE))
  } else ising$response$change
  result <- calibrate_binary(ising, ggm, data$occurrence, ising_change)
  write.csv(result$out, paste0("06_supplement/same_binary_source_calibration", suffix, ".csv"),
            row.names = FALSE)
  for (method in c("ising", "ggm")) {
    mat <- if (method == "ising") result$ising_change else result$calibrated
    write.csv(mat, file.path("06_supplement", paste0("calibrated_probability_", method, suffix, ".csv")))
  }
}
