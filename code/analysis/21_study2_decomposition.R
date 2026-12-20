# Match same data across models; match same model across representations.
source("01_code/10_network_helpers.R")
data <- readRDS("02_data/representations.rds")
cfg <- study2_configurations()
selected <- commandArgs(TRUE)
if (length(selected)) {
  stopifnot(all(selected %in% cfg$method))
  cfg <- cfg[cfg$method %in% selected, ]
}
dir.create("03_results/study2", showWarnings = FALSE)
t <- lapply(seq_len(nrow(cfg)), function(i) {
  id <- cfg$id[i]
  path <- file.path("03_results/study2", paste0(id, ".rds"))
  prior_path <- file.path("03_results/study1", paste0(id, ".rds"))
  if (file.exists(path)) {
    model <- readRDS(path)
  } else if (file.exists(prior_path)) {
    model <- readRDS(prior_path)
  } else {
    set.seed(21261000L + match(id, study2_configurations()$id))
    message("Fitting ", id)
    model <- fit_configuration(data[[cfg$representation[i]]], cfg$method[i],
                               repetitions = 1L)
    atomic_rds(model, path)
  }
  transform(priority_table(model), configuration = id)
})
suffix <- if (length(selected) == 1L) paste0("_", selected) else ""
write.csv(do.call(rbind, t), paste0("05_tables/tab03_study2_point_ranks", suffix, ".csv"), row.names = FALSE)
ranks <- setNames(lapply(t, function(x) setNames(x$rank, x$node)), cfg$id)
pairs <- combn(cfg$id, 2, simplify = FALSE)
out <- do.call(rbind, lapply(pairs, function(p) {
  row <- cfg[match(p, cfg$id), ]
  contrast <- if (length(unique(row$method)) == 1L) "representation" else
    if (length(unique(row$representation)) == 1L) "model_pipeline" else "combined"
  data.frame(a = p[1], b = p[2], contrast = contrast,
             as.list(rank_overlap(ranks[[p[1]]], ranks[[p[2]]])))
}))
write.csv(out, paste0("05_tables/tab04_study2_rank_agreement", suffix, ".csv"), row.names = FALSE)
