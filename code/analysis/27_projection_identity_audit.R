# Audit the interpretation of official native priorities on saved point fits.
# This reads fitted objects, without fitting a model or drawing simulated data.
source("01_code/10_network_helpers.R")
files <- c(list.files("03_results/study1", "[.]rds$", full.names = TRUE),
           list.files("03_results/study2", "[.]rds$", full.names = TRUE))
audit <- lapply(files, function(path) {
  model <- readRDS(path)
  tab <- priority_table(model)
  gaussian <- model$method == "ggm"
  source_component <- if (gaussian) {
    .5 * (tab$source_marginal_change / tab$source_model_sd)^2
  } else {
    -tab$source_marginal_change
  }
  off_source <- if (gaussian) rep(0, nrow(tab)) else {
    -(nrow(tab) - 1) * tab$mean_other_node_change
  }
  residual <- tab$native_priority - source_component - off_source
  stopifnot(all(is.finite(residual)), max(abs(residual)) < 1e-6)
  data.frame(
    configuration = tools::file_path_sans_ext(basename(path)),
    node = tab$node,
    rank = tab$rank,
    priority_unit = if (gaussian) "KL (natural logarithm)" else "expected active node count",
    native_priority = tab$native_priority,
    source_component,
    conditional_off_source_component = off_source,
    signed_mean_off_source_change = tab$mean_other_node_change,
    identity_residual = residual)
})
write.csv(do.call(rbind, audit), "06_supplement/native_priority_identity_audit.csv",
          row.names = FALSE)
