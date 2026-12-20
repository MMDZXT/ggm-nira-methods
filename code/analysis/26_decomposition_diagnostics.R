# Audit every Study 2 full-sample pipeline from saved model objects.
source("01_code/10_network_helpers.R")
data <- readRDS("02_data/representations.rds")
grid <- study2_configurations()
out <- lapply(seq_len(nrow(grid)), function(i) {
  row <- grid[i, ]
  candidate <- file.path(c("03_results/study1", "03_results/study2"), paste0(row$id, ".rds"))
  file <- candidate[file.exists(candidate)][1L]
  if (is.na(file)) return(NULL)
  model <- readRDS(file)
  raw <- data[[row$representation]]
  binary <- all(as.matrix(raw) %in% 0:1)
  ising <- row$method == "ising"
  proportions <- if (binary) colMeans(raw) else colMeans(raw > 0)
  data.frame(configuration = row$id, representation = row$representation,
                   model = row$method, binary, n = nrow(raw),
                   min_nonzero = min(proportions), max_nonzero = max(proportions),
                   nodes_under_5_percent = sum(proportions < .05),
                   proportion_edges = mean(model$graph[upper.tri(model$graph)] != 0),
                   minimum_association_eigenvalue = if (!ising) model$fit$association_min_eigen else NA,
                   positive_definite_repair = if (!ising) model$fit$near_pd else NA,
                   maximum_association_repair = if (!ising) model$fit$projection_max_change else NA,
                   precision_condition_number = if (!ising) model$fit$precision_condition else NA,
                   conditional_coefficient_spectral_radius = if (!ising) model$response$result$rho_B else NA,
                   max_baseline_prevalence_error = if (ising) {
                     max(abs(colMeans(raw) - model$response$baseline))
                   } else NA)
})
write.csv(do.call(rbind, out), "06_supplement/decomposition_model_diagnostics.csv", row.names = FALSE)
