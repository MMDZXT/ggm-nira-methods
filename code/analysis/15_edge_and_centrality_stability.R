# Reuse paired bootstrap fits to estimate edge uncertainty and rank repeatability.
source("01_code/10_network_helpers.R")
args <- commandArgs(TRUE)
grid <- if (length(args)) args[1] else "ggm"
files <- list.files(file.path("03_results", paste0("bootstrap_", grid, "_v1")),
                    "^paired_[0-9]+[.]rds$", full.names = TRUE)
stopifnot(length(files) > 0)
draws <- lapply(files, readRDS)
edges <- rankings <- list()
model_ids <- names(draws[[1]]$models)
for (id in model_ids) {
  fits <- lapply(draws, function(x) x$models[[id]])
  fits <- Filter(function(x) is.null(x$error), fits)
  if (!length(fits)) next
  path <- file.path("03_results/study1", paste0(id, ".rds"))
  if (!file.exists(path)) path <- file.path("03_results/study2", paste0(id, ".rds"))
  if (!file.exists(path)) next
  point <- readRDS(path)
  full <- priority_table(point)
  positions <- which(upper.tri(point$graph), arr.ind = TRUE)
  weights <- vapply(fits, function(x) x$edge[positions], numeric(nrow(positions)))
  bounds <- t(apply(weights, 1, quantile, probs = c(.025, .975), names = FALSE))
  nodes <- colnames(point$graph)
  edges[[id]] <- data.frame(configuration = id, node1 = nodes[positions[,1]],
    node2 = nodes[positions[,2]], point = point$graph[positions], n_success = length(fits),
    lower = bounds[,1], upper = bounds[,2], percent_nonzero = rowMeans(weights != 0),
    percent_positive = rowMeans(weights > 0))
  metrics <- c("strength", "expected_influence", "bridge_strength", "bridge_ei", "native_priority")
  rankings[[id]] <- do.call(rbind, lapply(metrics, function(metric) {
    correlation <- suppressWarnings(vapply(fits, function(x) {
      cor(full[[metric]], x$joint[[metric]][match(full$node, x$joint$node)], method = "spearman")
    }, 0))
    q <- quantile(correlation, c(.025, .5, .975), na.rm = TRUE, names = FALSE)
    data.frame(configuration = id, metric, lower = q[1], median = q[2], upper = q[3],
      point_association_with_priority = suppressWarnings(cor(full[[metric]], full$native_priority,
                                                              method = "spearman")),
      n_success = sum(is.finite(correlation)))
  }))
}
write.csv(do.call(rbind, edges), file.path("06_supplement", paste0("edge_stability_", grid, ".csv")),
          row.names = FALSE)
write.csv(do.call(rbind, rankings),
          file.path("06_supplement", paste0("rank_repeatability_", grid, ".csv")),
          row.names = FALSE)
