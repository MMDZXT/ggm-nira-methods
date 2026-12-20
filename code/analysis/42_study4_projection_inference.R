# Targeted interval calibration under null and alternative latent Gaussian projections.
source("01_code/10_network_helpers.R")
args <- commandArgs(TRUE)
outer_B <- if (length(args)) as.integer(args[1]) else 20L
inner_B <- if (length(args) > 1L) as.integer(args[2]) else 60L
workers <- if (length(args) > 2L) as.integer(args[3]) else 2L
stopifnot(outer_B > 0, inner_B > 1, workers > 0)
directory <- file.path("03_results", paste0("simulation_inference_b", inner_B, "_v1"))
dir.create(directory, showWarnings = FALSE)
nodes <- c("Con", "Nau", "Dry", "Wor", "Ten", "Anx")
p <- length(nodes)
scenario <- c("equal_joint_kl", "different_joint_kl")
precision <- setNames(lapply(scenario, function(s) {
  theta <- diag(1, p)
  ij <- rbind(c(1, 3), c(2, 3), c(1, 4), c(2, 4), c(3, 5), c(4, 6), c(5, 6))
  theta[ij] <- theta[ij[,2:1]] <- c(-.34, -.34, -.17, -.17, -.24, -.21, -.29)
  if (s == "different_joint_kl") theta[1, 3] <- theta[3, 1] <- -.55
  cov <- cov2cor(solve(theta))
  dimnames(cov) <- list(nodes, nodes)
  solve(cov)
}), scenario)
contrast <- function(fit) unname(diff(fit$priority[c("Nau", "Con")]))
truth <- vapply(precision, function(theta) contrast(ggm_response(list(theta = theta), 1)), 0)
stopifnot(abs(truth[1]) < 1e-10, abs(truth[2]) > .01)
checkpoint <- function(i) file.path(directory, sprintf("rep_%05d.rds", i))
one <- function(i) {
  path <- checkpoint(i)
  if (file.exists(path)) return(TRUE)
  results <- lapply(seq_along(scenario), function(j) {
    set.seed(42200000L + 100L * i + j)
    n <- 600L
    z <- matrix(rnorm(n * p), n, p) %*% chol(solve(precision[[j]]))
    x <- as.data.frame(setNames(lapply(seq_len(p), function(k) {
      findInterval(z[, k], c(-.7, -.15, .45, 1.1))
    }), nodes))
    value <- function(x) tryCatch(suppressWarnings(contrast(
      ggm_response(estimate_ggm(x, .5), 1)
    )), error = function(e) NA_real_)
    estimate <- value(x)
    b <- replicate(inner_B, value(x[sample.int(n, replace = TRUE), ]))
    available <- sum(is.finite(b))
    interval <- if (available >= ceiling(.9 * inner_B)) {
      quantile(b, c(.025, .975), na.rm = TRUE, names = FALSE)
    } else c(NA_real_, NA_real_)
    covers <- interval[1] - 1e-10 <= truth[j] & truth[j] <= interval[2] + 1e-10
    rejects <- interval[1] > 1e-10 | interval[2] < -1e-10
    data.frame(replication = i, scenario = scenario[j], true_difference = truth[j],
      estimate, lower = interval[1], upper = interval[2], successful_inner = available,
      covers, rejects, row.names = NULL)
  })
  atomic_rds(do.call(rbind, results), path)
  message("Interval calibration replicate ", i, " saved")
  TRUE
}
todo <- which(!file.exists(vapply(seq_len(outer_B), checkpoint, "")))
if (length(todo)) {
  completed <- parallel::mclapply(todo, one, mc.cores = workers,
                                 mc.preschedule = FALSE, mc.set.seed = FALSE)
  stopifnot(all(vapply(completed, identical, TRUE, TRUE)))
}
runs <- do.call(rbind, lapply(vapply(seq_len(outer_B), checkpoint, ""), readRDS))
report <- do.call(rbind, lapply(split(runs, runs$scenario), function(x) {
  do.call(rbind, lapply(c("covers", "rejects"), function(metric) {
    value <- x[[metric]][!is.na(x[[metric]])]
    interval <- if (length(value)) binom.test(sum(value), length(value))$conf.int else c(NA, NA)
    data.frame(scenario = x$scenario[1], metric = if (metric == "covers") "coverage" else
      if (x$scenario[1] == "equal_joint_kl") "type_I_error" else "power",
      true_difference = x$true_difference[1], inner_B, outer_B,
      usable = length(value), estimate = mean(value),
      mc_lower = interval[1], mc_upper = interval[2])
  }))
}))
write.csv(runs, "06_supplement/simulation_interval_calibration_replicates.csv", row.names = FALSE)
write.csv(report, "06_supplement/simulation_interval_calibration_summary.csv", row.names = FALSE)
