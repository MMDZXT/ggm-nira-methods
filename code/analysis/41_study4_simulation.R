# Screening design with segregated projection and dynamic truth.
# Usage: bash 01_code/resume.sh 41_study4_simulation 20 4
source("01_code/10_network_helpers.R")
args <- commandArgs(TRUE)
summary_only <- length(args) && args[1] == "summary"
B <- if (length(args) && !summary_only) as.integer(args[1]) else 20L
workers <- if (length(args) > 1L) as.integer(args[2]) else 4L
stopifnot(B > 0, workers > 0)
directory <- "03_results/simulation_v1"
dir.create(directory, showWarnings = FALSE)
nodes <- c("Con", "Nau", "Fat", "Cou", "Dry", "Wor", "Ten", "Anx")
p <- length(nodes)
make_square <- function(value) matrix(value, p, p, dimnames = list(nodes, nodes))
graph <- make_square(0)
edges <- rbind(c(1, 2), c(2, 3), c(2, 4), c(2, 7), c(3, 5), c(4, 6),
               c(5, 8), c(6, 7), c(7, 8))
graph[edges] <- c(.45, .65, .44, .72, .35, .25, .55, .55, .32)
graph <- graph + t(graph)
h <- setNames(c(-1.9, -1.1, -1.4, -1.8, -1.2, -1.5, -.4, -2.1), nodes)
theta <- -0.4 * graph
diag(theta) <- 1 + rowSums(abs(theta)) * .3
stopifnot(min(eigenvalues(theta)) > 0)
sigma <- solve(theta)
A <- make_square(0)
A[edges] <- c(.38, .4, .45, .29, .3, .28, .22, .25, .5)
diag(A) <- .25
stopifnot(max(Mod(eigen(A, only.values = TRUE)$values)) < 1)
dynamic_cov <- matrix(solve(diag(p^2) - kronecker(A, A), c(diag(p))), p, p,
                      dimnames = list(nodes, nodes))
dynamic_shift <- solve(diag(p) - A)
# Exclude the source from the directional dynamic truth.
dynamic_truth <- setNames(colSums(dynamic_shift) - diag(dynamic_shift), nodes)
ordinalize <- function(x, thresholds) {
  as.data.frame(setNames(lapply(seq_len(ncol(x)), function(j) {
    findInterval(x[, j], thresholds)
  }), nodes))
}
latent_sample <- function(n, covariance) {
  matrix(rnorm(n * p), n, p, dimnames = list(NULL, nodes)) %*% chol(covariance)
}
latent_cuts <- c(-.35, .35, .9, 1.4, 1.9)
simulate_data <- function(dgp, n, severity) {
  if (dgp == "ising") {
    sample <- IsingSampler::IsingSampler(n, graph, h, method = "direct")
    return(as.data.frame(setNames(as.data.frame(sample), nodes)))
  }
  cov <- if (dgp == "dynamic") dynamic_cov else sigma
  latent <- latent_sample(n, cov)
  x <- ordinalize(latent, latent_cuts)
  if (dgp == "hurdle") {
    zero_prob <- if (severity == "high") .65 else .30
    gate <- matrix(runif(n * p) > zero_prob, n, p)
    x <- as.data.frame(as.matrix(x) * gate)
  }
  x
}
# Screening scenarios isolate smaller n and extra zero inflation without a full factorial.
scenario <- rbind(
  expand.grid(dgp = c("ising", "latent", "hurdle", "dynamic"), n = c(400L, 1200L),
              severity = "moderate", stringsAsFactors = FALSE),
  data.frame(dgp = "hurdle", n = 1200L, severity = "high"))
scenario$id <- with(scenario, paste(dgp, n, severity, sep = "_"))
set.seed(41261000L)
expected_count <- function(thresholds) {
  states <- IsingSampler::IsingLikelihood(graph, thresholds, beta = 1)
  sum(states$Probability * rowSums(states[-1]))
}
original <- expected_count(h)
ising_truth <- setNames(vapply(seq_along(h), function(i) {
  shifted <- h
  shifted[i] <- h[i] - sd(h)
  original - expected_count(shifted)
}, 0), nodes)
ggm_truth <- ggm_response(list(theta = cov2cor(sigma) |> solve()), 1)$priority
# A hurdle observation model has no single correctly specified Ising/GGM truth.
# For screening, use the latent continuous projection as an explicitly external benchmark.
truth <- list(ising = ising_truth, latent = ggm_truth, hurdle = ggm_truth, dynamic = dynamic_truth)
atomic_rds(list(truth = truth, graph = graph, thresholds = h, theta = theta,
                transition = A, stationary_covariance = dynamic_cov, scenario = scenario),
           file.path(directory, "truth.rds"))
evaluate <- function(estimated, benchmark, native_comparable) {
  estimated <- estimated[names(benchmark)]
  a <- rank(-estimated)
  b <- rank(-benchmark)
  membership <- function(x, k) {
    vapply(x, function(r) {
      below <- sum(x < r)
      tied <- sum(x == r)
      max(0, min(1, (k - below) / tied))
    }, 0)
  }
  overlap <- vapply(c(1L, 3L, 5L), function(k) sum(membership(a, k) * membership(b, k)) / k, 0)
  c(top1 = overlap[1], precision3 = overlap[2], precision5 = overlap[3],
    recall3 = overlap[2], recall5 = overlap[3],
    spearman = suppressWarnings(cor(a, b, method = "spearman")),
    rank_rmse = sqrt(mean((a - b)^2)),
    bias = if (native_comparable) mean(estimated - benchmark) else NA_real_,
    rmse = if (native_comparable) sqrt(mean((estimated - benchmark)^2)) else NA_real_)
}
run <- function(b) {
  path <- file.path(directory, sprintf("run_%05d.rds", b))
  if (file.exists(path)) return(TRUE)
  output <- lapply(seq_len(nrow(scenario)), function(i) {
    s <- scenario[i, ]
    set.seed(41300000L + 100L * b + i)
    x <- simulate_data(s$dgp, s$n, s$severity)
    binary <- as.data.frame(lapply(x, function(z) as.integer(z > 0)))
    lapply(c("ising", "ggm"), function(method) {
      input <- if (method == "ising") binary else x
      model <- tryCatch(fit_configuration(input, method), error = identity)
      result <- data.frame(replicate = b, scenario = s$id, dgp = s$dgp, sample_size = s$n,
         severity = s$severity, method = method, success = !inherits(model, "error"))
      error <- if (result$success) "" else conditionMessage(model)
      comparable <- (s$dgp == "ising" && method == "ising") || (s$dgp == "latent" && method == "ggm")
      # Dynamic ground truth is the off-source steady-state response to a persistent input.
      score <- if (!result$success) setNames(rep(NA_real_, p), nodes) else if (s$dgp == "dynamic") {
        -colSums(model$response$change) + diag(model$response$change)
      } else model$response$priority
      metrics <- if (result$success) evaluate(score, truth[[s$dgp]], comparable) else
        setNames(rep(NA_real_, 9L), c("top1", "precision3", "precision5", "recall3", "recall5",
                                     "spearman", "rank_rmse", "bias", "rmse"))
      data.frame(result, as.list(metrics), error)
    })
  })
  atomic_rds(do.call(rbind, unlist(output, recursive = FALSE)), path)
  message("Simulation replicate ", b, " saved")
  TRUE
}
remaining <- which(!file.exists(file.path(directory, sprintf("run_%05d.rds", seq_len(B)))))
if (!summary_only && length(remaining)) {
  result <- parallel::mclapply(remaining, run, mc.cores = workers, mc.preschedule = FALSE, mc.set.seed = FALSE)
  stopifnot(all(vapply(result, identical, TRUE, TRUE)))
}
files <- if (summary_only) list.files(directory, "^run_[0-9]+[.]rds$", full.names = TRUE) else
  file.path(directory, sprintf("run_%05d.rds", seq_len(B)))
stopifnot(length(files) > 0L)
out <- do.call(rbind, lapply(files, readRDS))
write.csv(out, "06_supplement/simulation_replicates.csv", row.names = FALSE)
by_scenario <- split(out, list(out$scenario, out$method), drop = TRUE)
summaries <- lapply(by_scenario, function(x) {
  metrics <- c("top1", "precision3", "precision5", "recall3", "recall5",
               "spearman", "rank_rmse", "bias", "rmse")
  do.call(rbind, lapply(metrics, function(metric) {
    value <- x[[metric]][is.finite(x[[metric]])]
    data.frame(scenario = x$scenario[1], method = x$method[1], metric,
       planned = nrow(x), successful = sum(x$success), n_metric = length(value),
       mean = if (length(value)) mean(value) else NA_real_,
       monte_carlo_se = if (length(value) > 1L) sd(value) / sqrt(length(value)) else NA_real_)
  }))
})
write.csv(do.call(rbind, summaries), "05_tables/tab06_study4_simulation.csv", row.names = FALSE)
