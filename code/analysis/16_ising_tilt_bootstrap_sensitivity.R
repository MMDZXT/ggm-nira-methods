# Sensitivity only. The primary paired analysis uses official nodeIdentifyR intervention draws.
# Refits IsingFit and reuses the same patient samples as the completed GGM grid.
source("01_code/10_network_helpers.R")
args <- commandArgs(TRUE)
B <- if (length(args)) as.integer(args[1]) else 200L
workers <- if (length(args) > 1L) as.integer(args[2]) else 2L
stopifnot(B > 0L, workers > 0L)
data <- readRDS("02_data/representations.rds")$occurrence
directory <- "03_results/bootstrap_tilt_sensitivity_v1"
dir.create(directory, showWarnings = FALSE)
path <- function(i) file.path(directory, sprintf("paired_%05d.rds", i))
ggm_path <- function(i) file.path("03_results/bootstrap_ggm_v1", basename(path(i)))
stopifnot(all(file.exists(vapply(seq_len(B), ggm_path, ""))))
one <- function(i) {
  if (file.exists(path(i))) return(TRUE)
  paired <- readRDS(ggm_path(i))
  set.seed(16261000L + i)
  warnings <- character()
  result <- tryCatch(withCallingHandlers({
    fit <- estimate_ising(data[paired$rows, ], .5)
    dose <- -sd(fit$thresholds)
    blocks <- lapply(seq_len(2L), function(j) {
      d <- IsingSampler::IsingSampler(5000L, fit$weiadj, fit$thresholds)
      list(n = nrow(d), totals = colSums(d), cross = crossprod(d))
    })
    response <- ising_moment_response(blocks, dose, names(data))
    model <- list(fit = fit, response = response, graph = fit$weiadj, method = "ising")
    list(joint = priority_table(model), bridge = bridge_table(model),
         edge = model$graph, warnings = warnings)
  }, warning = function(w) {
    warnings <<- c(warnings, conditionMessage(w))
    invokeRestart("muffleWarning")
  }), error = function(e) list(error = conditionMessage(e), warnings = warnings))
  paired$models$ising_tilt_occurrence <- result
  atomic_rds(paired, path(i))
  message("Ising tilt sensitivity draw ", i, " saved")
  TRUE
}
todo <- which(!file.exists(vapply(seq_len(B), path, "")))
if (length(todo)) {
  result <- parallel::mclapply(todo, one, mc.cores = workers, mc.preschedule = FALSE)
  stopifnot(all(vapply(result, identical, TRUE, TRUE)))
}
