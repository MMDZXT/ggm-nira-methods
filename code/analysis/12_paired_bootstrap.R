# Increase B in the same checkpoint directory to extend rather than rerun.
# Arguments: number of paired draws, worker count, grid (primary or decomposition).
source("01_code/10_network_helpers.R")
args <- commandArgs(TRUE)
B <- if (length(args)) as.integer(args[1]) else 250L
workers <- if (length(args) >= 2L) as.integer(args[2]) else 4L
grid <- if (length(args) >= 3L) args[3] else "primary"
stopifnot(B > 0, workers > 0, grid %in% c("primary", "decomposition", "ggm"))
data <- readRDS("02_data/representations.rds")
cfg <- study2_configurations()
stream_ids <- cfg$id
if (grid == "ggm") cfg <- subset(cfg, id %in%
   c("ggm_occurrence", "ggm_frequency", "ggm_severity", "ggm_distress"))
if (grid == "primary") cfg <- subset(cfg, id %in%
   c("ising_occurrence", "ggm_frequency", "ggm_severity", "ggm_distress"))
directory <- file.path("03_results", paste0("bootstrap_", grid, "_v1"))
dir.create(directory, showWarnings = FALSE)
partials <- file.path(directory, "partial_models")
dir.create(partials, showWarnings = FALSE)
path_for <- function(i) file.path(directory, sprintf("paired_%05d.rds", i))
run <- function(i) {
  path <- path_for(i)
  if (file.exists(path)) return(TRUE)
  set.seed(12000000L + i)
  ix <- sample.int(nrow(data$occurrence), replace = TRUE)
  companion_grids <- setdiff(c("ggm", "primary"), grid)
  saved <- list()
  for (name in companion_grids) {
    previous <- file.path("03_results", paste0("bootstrap_", name, "_v1"), basename(path))
    if (!file.exists(previous)) next
    paired <- readRDS(previous)
    stopifnot(identical(ix, paired$rows))
    saved[names(paired$models)] <- paired$models
  }
  models <- setNames(lapply(seq_len(nrow(cfg)), function(j) {
    cached <- saved[[cfg$id[j]]]
    if (!is.null(cached) && is.null(cached$error)) return(cached)
    model_path <- file.path(partials, sprintf("fit_%05d_%s.rds", i, cfg$id[j]))
    if (file.exists(model_path)) return(readRDS(model_path))
    # Stable configuration-specific stream across primary and decomposition runs.
    set.seed(13000000L + 100L * i + match(cfg$id[j], stream_ids))
    warnings <- character()
    result <- tryCatch(withCallingHandlers({
      model <- fit_configuration(data[[cfg$representation[j]]][ix, ], cfg$method[j])
      list(joint = priority_table(model), bridge = bridge_table(model),
           edge = model$graph, near_pd = model$fit$near_pd, warnings = warnings)
    }, warning = function(w) {
      warnings <<- c(warnings, conditionMessage(w))
      invokeRestart("muffleWarning")
    }), error = function(e) list(error = conditionMessage(e), warnings = warnings))
    atomic_rds(result, model_path)
    result
  }), cfg$id)
  atomic_rds(list(index = i, rows = ix, models = models), path)
  # The paired object now contains each per-model checkpoint for this draw.
  unlink(file.path(partials, sprintf("fit_%05d_%s.rds", i, cfg$id)))
  fail <- sum(vapply(models, function(m) !is.null(m$error), TRUE))
  message("Paired draw ", i, " saved; failed configurations: ", fail)
  TRUE
}
remaining <- which(!file.exists(vapply(seq_len(B), path_for, "")))
if (length(remaining)) {
  result <- parallel::mclapply(remaining, run, mc.cores = workers,
                               mc.preschedule = FALSE, mc.set.seed = FALSE)
  stopifnot(all(vapply(result, identical, TRUE, TRUE)))
}
