# Change in same-input Ising/GGM rank agreement across two cutpoints.
# Use exactly the draw IDs summarized in the current decomposition report.
source("01_code/10_network_helpers.R")
diagnostics <- read.csv("06_supplement/bootstrap_decomposition_diagnostics.csv")
ids <- sort(unique(diagnostics$draw))
stopifnot(length(ids) > 0L)
attributes <- c("frequency", "severity", "distress")
metrics <- c("spearman", "jaccard5")
agreement_at <- function(models, representation) {
  ising <- models[[paste0("ising_", representation)]]$joint
  gaussian <- models[[paste0("ggm_", representation)]]$joint
  if (is.null(ising) || is.null(gaussian)) return(setNames(rep(NA_real_, length(metrics)), metrics))
  stopifnot(identical(ising$node, gaussian$node))
  rank_overlap(setNames(ising$rank, ising$node),
               setNames(gaussian$rank, gaussian$node))[metrics]
}
rows <- do.call(rbind, lapply(ids, function(id) {
  paired <- readRDS(file.path("03_results/bootstrap_decomposition_v1",
                              sprintf("paired_%05d.rds", id)))
  stopifnot(paired$index == id)
  do.call(rbind, lapply(attributes, function(attribute) {
    lower <- agreement_at(paired$models, paste0(attribute, "_ge2"))
    upper <- agreement_at(paired$models, paste0(attribute, "_ge3"))
    data.frame(draw = id, attribute, metric = metrics, ge2 = unname(lower),
               ge3 = unname(upper), difference = unname(upper - lower))
  }))
}))
report <- do.call(rbind, lapply(split(rows, list(rows$attribute, rows$metric)), function(x) {
  usable <- x$difference[is.finite(x$difference)]
  interval <- if (length(usable)) quantile(usable, c(.025, .5, .975), names = FALSE) else rep(NA_real_, 3L)
  data.frame(attribute = x$attribute[1], metric = x$metric[1], attempted = nrow(x),
             usable = length(usable), lower = interval[1], median = interval[2], upper = interval[3])
}))
write.csv(rows, "06_supplement/paired_cutpoint_agreement_by_draw.csv", row.names = FALSE)
write.csv(report, "06_supplement/paired_cutpoint_agreement_summary.csv", row.names = FALSE)
