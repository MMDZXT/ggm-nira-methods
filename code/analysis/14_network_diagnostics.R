# Diagnostic checks for the latent Gaussian threshold representation.
source("01_code/10_network_helpers.R")
data <- readRDS("02_data/representations.rds")
normal_joint <- function(x, y, rho) {
  if (x == -Inf || y == -Inf) return(0)
  if (x == Inf) return(pnorm(y))
  if (y == Inf) return(pnorm(x))
  pbivnorm::pbivnorm(x, y, rho)
}
model_files <- list.files("03_results/study1", "[.]rds$", full.names = TRUE)
stopifnot(length(model_files) == 4L)
diagnostics <- list()
threshold_fit <- list()
for (path in model_files) {
  id <- tools::file_path_sans_ext(basename(path))
  rep <- sub("^[^_]+_", "", id)
  model <- readRDS(path)
  tab <- priority_table(model)
  nus <- ncol(model$graph)
  diagnostics[[id]] <- data.frame(configuration = id, sample_size = model$n,
    edges = sum(model$graph[upper.tri(model$graph)] != 0),
    density = mean(model$graph[upper.tri(model$graph)] != 0),
    association_min_eigen = if (model$method == "ggm") model$fit$association_min_eigen else NA,
    near_pd = if (model$method == "ggm") model$fit$near_pd else NA,
    projection_max_change = if (model$method == "ggm") model$fit$projection_max_change else NA,
    precision_condition = if (model$method == "ggm") model$fit$precision_condition else NA,
    rho_B = if (model$method == "ggm") model$response$result$rho_B else NA,
    draws_per_condition = if (model$method == "ising") model$response$n_draws_per_condition else NA,
    max_prevalence_error = if (model$method == "ising") {
      max(abs(colMeans(data[[rep]]) - model$response$baseline))
    } else NA)
  if (model$method != "ggm") next
  x <- data[[rep]]
  threshold_fit[[id]] <- do.call(rbind, combn(nus, 2L, simplify = FALSE, FUN = function(j) {
    observed <- table(x[[j[1]]], x[[j[2]]])
    n <- sum(observed)
    a <- c(-Inf, qnorm(cumsum(rowSums(observed))[-nrow(observed)] / n), Inf)
    b <- c(-Inf, qnorm(cumsum(colSums(observed))[-ncol(observed)] / n), Inf)
    prob <- outer(a, b, FUN = Vectorize(function(u, v) {
      normal_joint(u, v, model$fit$association[j[1], j[2]])
    }))
    expected <- pmax(t(diff(t(diff(prob)))), 0) * n
    data.frame(configuration = id, node1 = names(x)[j[1]], node2 = names(x)[j[2]],
       total_variation = sum(abs(observed - expected)) / (2 * n),
       observed_joint_zero = observed[1, 1] / n,
       predicted_joint_zero = expected[1, 1] / n,
       n_expected_below_5 = sum(expected < 5))
  }))
}
write.csv(do.call(rbind, diagnostics), "06_supplement/primary_network_diagnostics.csv",
          row.names = FALSE)
write.csv(do.call(rbind, threshold_fit), "06_supplement/latent_threshold_cell_fit.csv",
          row.names = FALSE)
