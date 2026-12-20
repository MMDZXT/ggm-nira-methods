# Official network estimators and intervention engines. Helpers only summarize outputs.
psychological_nodes <- c("Wor", "Ten", "Irr", "Sad", "Anx")
domain_for <- function(nodes) ifelse(nodes %in% psychological_nodes, "psychological", "physical")
eigenvalues <- function(x) eigen(x, symmetric = TRUE, only.values = TRUE)$values

estimate_ising <- function(data, gamma) {
  stopifnot(all(as.matrix(data) %in% 0:1), all(vapply(data, sd, 0) > 0))
  fit <- IsingFit::IsingFit(data, gamma = gamma, AND = TRUE, plot = FALSE, progressbar = FALSE)
  dimnames(fit$weiadj) <- list(names(data), names(data))
  fit
}

estimate_ggm <- function(data, gamma, estimator = "latent") {
  stopifnot(!anyNA(data), all(vapply(data, sd, 0) > 0))
  if (estimator %in% c("latent", "latent_ridge")) {
    # Explicit ordered columns ensure tetrachoric special case for 0/1 fields.
    association <- qgraph::cor_auto(as.data.frame(lapply(data, ordered)),
                                    detectOrdinal = FALSE, forcePD = FALSE, verbose = FALSE)
  } else if (estimator == "spearman") {
    association <- cor(data, method = "spearman")
  } else stop("Unknown association estimator")
  dimnames(association) <- list(names(data), names(data))
  raw_eigen <- eigenvalues(association)
  projected <- min(raw_eigen) <= 1e-6
  if (estimator == "latent_ridge") {
    # Target minimum association eigenvalue of 0.05 along a convex path to I.
    smallest <- min(raw_eigen)
    shrink <- if (smallest < .05) (.05 - smallest) / (1 - smallest) else 0
    input <- (1 - shrink) * association + shrink * diag(ncol(association))
    dimnames(input) <- dimnames(association)
  } else {
    input <- if (projected) {
      as.matrix(Matrix::nearPD(association, corr = TRUE, posd.tol = 1e-6)$mat)
    } else association
  }
  model <- qgraph::EBICglasso(input, nrow(data), gamma = gamma, returnAllResults = TRUE)
  graph <- model$optnet
  theta <- model$optwi
  dimnames(theta) <- dimnames(graph) <- dimnames(association)
  stopifnot(min(eigenvalues(theta)) > 0)
  list(graph = graph, theta = theta, association = association,
       association_min_eigen = min(raw_eigen), near_pd = projected,
       projection_max_change = max(abs(input - association)),
       precision_condition = kappa(theta, exact = TRUE), model = model)
}

ising_response <- function(fit, dose, repetitions = 1L) {
  nodes <- colnames(fit$weiadj)
  acc <- matrix(0, length(nodes), length(nodes) + 1L,
                dimnames = list(nodes, c("original", nodes)))
  for (i in seq_len(repetitions)) {
    draws <- nodeIdentifyR::simulateResponses(fit$weiadj, fit$thresholds, "alleviating", dose)
    marginal <- vapply(draws, colMeans, numeric(length(nodes)))
    package_total <- vapply(nodeIdentifyR::calculateSumScores(draws), mean, 0)
    stopifnot(isTRUE(all.equal(package_total, colSums(marginal))))
    acc <- acc + marginal
  }
  means <- acc / repetitions
  change <- sweep(means[, nodes, drop = FALSE], 1L, means[, "original"], "-")
  list(priority = setNames(-colSums(change), nodes), change = change,
       baseline = means[, "original"], parameter = -dose * sd(fit$thresholds),
       n_draws_per_condition = 5000L * repetitions)
}

ggm_response <- function(fit, dose) {
  nodes <- colnames(fit$theta)
  domain <- domain_for(nodes)
  with_domains <- length(unique(domain)) > 1L
  result_type <- if (with_domains) "cross_marginal" else "node_joint"
  result <- GGMNIRA::GGM_NIRA(theta = fit$theta, manipulation_I = dose,
     type = if (with_domains) domain else NULL, result_type = result_type, verbose = FALSE)
  joint <- GGMNIRA::GGMNIRA_result(result, result_type = "node_joint")
  # Package KL is sign invariant. A negative intercept shift gives signed means.
  covariance <- solve(fit$theta)
  mean_change <- -dose * sweep(covariance, 2L, diag(fit$theta), "*")
  list(priority = setNames(joint$KL, joint$manipulated_node), change = mean_change,
       marginal_sd = sqrt(diag(covariance)), parameter = -dose, result = result)
}

centrality_reference <- function(graph) {
  nodes <- colnames(graph)
  bridge <- graph * outer(domain_for(nodes), domain_for(nodes), "!=")
  data.frame(node = nodes, strength = rowSums(abs(graph)), expected_influence = rowSums(graph),
             bridge_strength = rowSums(abs(bridge)), bridge_ei = rowSums(bridge))
}

atomic_rds <- function(value, path) {
  staging <- tempfile(pattern = ".checkpoint-", tmpdir = dirname(path))
  saveRDS(value, staging)
  stopifnot(file.rename(staging, path))
}

fit_configuration <- function(data, method, gamma = 0.5, dose = 1,
                              estimator = "latent", repetitions = 1L) {
  if (method == "ising") {
    fit <- estimate_ising(data, gamma)
    response <- ising_response(fit, dose, repetitions)
    graph <- fit$weiadj
  } else {
    fit <- estimate_ggm(data, gamma, estimator)
    response <- ggm_response(fit, dose)
    graph <- fit$graph
  }
  list(fit = fit, response = response, graph = graph, method = method,
       gamma = gamma, dose = dose, n = nrow(data))
}

priority_table <- function(model) {
  r <- model$response
  data.frame(centrality_reference(model$graph),
    native_priority = unname(r$priority[colnames(model$graph)]),
    rank = unname(rank(-r$priority[colnames(model$graph)], ties.method = "average")),
    native_parameter = r$parameter, source_marginal_change = diag(r$change),
    source_baseline = if (model$method == "ising") r$baseline else 0,
    source_model_sd = if (model$method == "ggm") r$marginal_sd else
      sqrt(r$baseline * (1 - r$baseline)),
    mean_other_node_change = (colSums(r$change) - diag(r$change)) / (nrow(r$change) - 1L),
    row.names = NULL)
}

bridge_table <- function(model) {
  nodes <- colnames(model$graph)
  domains <- domain_for(nodes)
  change <- model$response$change
  target <- vapply(seq_along(nodes), function(j) {
    mean(change[domains != domains[j], j])
  }, 0)
  if (model$method == "ggm") {
    cross <- GGMNIRA::GGMNIRA_result(model$response$result, result_type = "cross_marginal")
    native <- cross$KL[match(nodes, cross$manipulated_node)]
  } else {
    native <- -target
  }
  data.frame(node = nodes, source_domain = domains, target_domain = rev(unique(domains))[match(domains, unique(domains))],
             native_priority = native, target_mean_change = target,
             source_marginal_change = diag(change),
             rank = ave(native, domains, FUN = function(x) rank(-x)), row.names = NULL)
}

study2_configurations <- function() {
  representations <- names(readRDS("02_data/representations.rds"))
  grid <- expand.grid(method = c("ising", "ggm"), representation = representations,
                      stringsAsFactors = FALSE)
  grid <- subset(grid, method == "ggm" | !representation %in% c("frequency", "severity", "distress"))
  transform(grid, id = paste(method, representation, sep = "_"))
}

rank_overlap <- function(a, b, p = 0.9) {
  stopifnot(length(a) == length(b), identical(names(a), names(b)))
  # Fractional membership integrates over random ordering within each tie block.
  n <- length(a)
  membership <- function(x) {
    first <- rank(x, ties.method = "min")
    last <- rank(x, ties.method = "max")
    eligible <- outer(seq_len(n), first, "-") + 1
    fraction <- sweep(eligible, 2L, last - first + 1, "/")
    pmin(pmax(fraction, 0), 1)
  }
  agreement <- rowSums(membership(a) * membership(b)) / seq_len(n)
  # Jaccard of expected intersection and expected union under independent tie ordering.
  top_k <- pmin(c(1L, 3L, 5L), n)
  c(spearman = suppressWarnings(cor(a, b, method = "spearman")),
    kendall = suppressWarnings(cor(a, b, method = "kendall")),
    setNames(agreement[top_k] / (2 - agreement[top_k]), paste0("jaccard", c(1, 3, 5))),
    rbo = sum((1 - p) * agreement * p^(seq_len(n) - 1)) + p^n)
}

# Exact expectation identity for a one-source exponential tilt of the fitted Ising law.
# Inputs are estimated baseline activation moments, not intervention draws.
ising_moment_response <- function(draws, parameter, nodes) {
  n <- sum(vapply(draws, "[[", 0L, "n"))
  q <- Reduce("+", lapply(draws, "[[", "totals")) / n
  joint <- Reduce("+", lapply(draws, "[[", "cross")) / n
  w <- exp(parameter)
  post <- sweep(matrix(q, length(q), length(q)) + (w - 1) * joint,
                2L, 1 + (w - 1) * q, "/")
  change <- sweep(post, 1L, q, "-")
  dimnames(change) <- list(nodes, nodes)
  list(change = change, priority = setNames(-colSums(change), nodes),
       baseline = setNames(q, nodes), parameter = parameter,
       n_draws_per_condition = n)
}
