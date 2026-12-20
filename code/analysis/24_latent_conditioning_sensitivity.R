# Exploratory response to frequent non-PD associations in resampled latent GGMs.
source("01_code/10_network_helpers.R")
args <- commandArgs(TRUE)
B <- if (length(args)) as.integer(args[1]) else 50L
workers <- if (length(args) > 1L) as.integer(args[2]) else 2L
mode <- if (length(args) > 2L) args[3] else "original"
stopifnot(mode %in% c("original", "threshold_point"), B >= 0L, workers > 0L,
          mode != "threshold_point" || B == 0L)
data <- readRDS("02_data/representations.rds")
reps <- c("occurrence", "frequency", "severity", "distress")
directory <- "03_results/latent_conditioning_v1"
output <- "06_supplement/latent_conditioning_sensitivity.csv"
if (mode == "threshold_point") {
  reps <- grep("_ge[23]$", names(data), value = TRUE)
  stopifnot(length(reps) == 6L)
  directory <- "03_results/threshold_point_conditioning_v1"
  output <- "06_supplement/threshold_point_conditioning_sensitivity.csv"
}
dir.create(directory, showWarnings = FALSE)
path <- function(i) file.path(directory, sprintf("draw_%05d.rds", i))
one <- function(i) {
  if (file.exists(path(i))) return(TRUE)
  index <- seq_len(nrow(data$occurrence))
  saved <- if (i == 0) NULL else readRDS(file.path("03_results/bootstrap_ggm_v1",
                                                 sprintf("paired_%05d.rds", i)))
  if (!is.null(saved)) index <- saved$rows
  tab <- lapply(reps, function(rep) {
    id <- paste0("ggm_", rep)
    baseline <- if (is.null(saved)) {
      folder <- if (rep == "occurrence" || mode == "threshold_point") "study2" else "study1"
      model <- readRDS(file.path("03_results", folder, paste0(id, ".rds")))
      priority_table(model)
    } else saved$models[[id]]$joint
    fit <- tryCatch(fit_configuration(data[[rep]][index, ], "ggm", estimator = "latent_ridge"),
                    error = identity)
    if (is.null(baseline) || inherits(fit, "error")) {
      return(data.frame(draw = i, configuration = id, success = FALSE))
    }
    alt <- priority_table(fit)
    ranks <- lapply(list(baseline, alt), function(t) setNames(t$rank, t$node))
    row <- data.frame(draw = i, configuration = id, success = TRUE,
      baseline_top = paste(baseline$node[baseline$rank == min(baseline$rank)], collapse = "|"),
      ridge_top = paste(alt$node[alt$rank == min(alt$rank)], collapse = "|"),
      largest_input_change = fit$fit$projection_max_change,
      condition = fit$fit$precision_condition,
      as.list(rank_overlap(ranks[[1]], ranks[[2]])))
    if (mode == "threshold_point") {
      ising_path <- file.path("03_results/study2", paste0("ising_", rep, ".rds"))
      ising <- priority_table(readRDS(ising_path))
      stopifnot(identical(ising$node, baseline$node), identical(ising$node, alt$node))
      ising_rank <- setNames(ising$rank, ising$node)
      row$ising_ggm_primary_jaccard5 <- rank_overlap(ising_rank, ranks[[1]])[["jaccard5"]]
      row$ising_ggm_ridge_jaccard5 <- rank_overlap(ising_rank, ranks[[2]])[["jaccard5"]]
      row$ising_ggm_primary_spearman <- rank_overlap(ising_rank, ranks[[1]])[["spearman"]]
      row$ising_ggm_ridge_spearman <- rank_overlap(ising_rank, ranks[[2]])[["spearman"]]
    }
    row
  })
  schema <- names(tab[[which.max(lengths(tab))]])
  tab <- lapply(tab, function(x) {
    for (field in setdiff(schema, names(x))) x[[field]] <- NA
    x[schema]
  })
  atomic_rds(do.call(rbind, tab), path(i))
  TRUE
}
needed <- 0:B
done <- parallel::mclapply(needed, one, mc.cores = workers, mc.preschedule = FALSE)
stopifnot(all(vapply(done, identical, TRUE, TRUE)))
out <- do.call(rbind, lapply(vapply(needed, path, ""), readRDS))
write.csv(out, output, row.names = FALSE)
