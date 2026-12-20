# Supplemental Ising precision diagnostic. Primary priorities are still nodeIdentifyR outputs.
# Draw stationary samples using the same official sampler as nodeIdentifyR.
source("01_code/10_network_helpers.R")
args <- commandArgs(TRUE)
B <- if (length(args)) as.integer(args[1]) else 20L
workers <- if (length(args) > 1L) as.integer(args[2]) else 1L
stopifnot(B > 1L, workers > 0)
model <- readRDS("03_results/study1/ising_occurrence.rds")
nodes <- colnames(model$graph)
directory <- "03_results/ising_tilt_diagnostic_v1"
dir.create(directory, showWarnings = FALSE)
path <- function(b) file.path(directory, sprintf("moments_%04d.rds", b))
one <- function(b) {
  if (!file.exists(path(b))) {
    set.seed(25261000L + b)
    x <- IsingSampler::IsingSampler(5000L, model$fit$weiadj, model$fit$thresholds)
    atomic_rds(list(n = nrow(x), totals = colSums(x), cross = crossprod(x)), path(b))
  }
  TRUE
}
todo <- which(!file.exists(vapply(seq_len(B), path, "")))
if (length(todo)) {
  completed <- parallel::mclapply(todo, one, mc.cores = workers, mc.preschedule = FALSE)
  stopifnot(all(vapply(completed, identical, TRUE, TRUE)))
}
draws <- lapply(vapply(seq_len(B), path, ""), readRDS)
response <- function(draws) ising_moment_response(draws, model$response$parameter, nodes)
full <- response(draws)
compare <- model
compare$response[names(full)] <- full
point <- transform(priority_table(compare), draws = 5000L * B)
bridge <- transform(bridge_table(compare), draws = 5000L * B)
blocks <- lapply(draws, function(d) {
  fit <- compare
  fit$response <- response(list(d))
  list(joint = priority_table(fit)$native_priority, bridge = bridge_table(fit)$native_priority)
})
joint_blocks <- do.call(cbind, lapply(blocks, "[[", "joint"))
bridge_blocks <- do.call(cbind, lapply(blocks, "[[", "bridge"))
point$mc_se <- apply(joint_blocks, 1, sd) / sqrt(B)
bridge$mc_se <- apply(bridge_blocks, 1, sd) / sqrt(B)
comparisons <- lapply(c("physical", "psychological"), function(domain) {
  ix <- which(bridge$source_domain == domain)
  top <- ix[order(bridge$rank[ix])][1:2]
  gap <- diff(rev(bridge$native_priority[top]))
  se <- sd(bridge_blocks[top[1], ] - bridge_blocks[top[2], ]) / sqrt(B)
  data.frame(source_domain = domain, leader = bridge$node[top[1]],
             runner_up = bridge$node[top[2]], gap, mc_se = se)
})
write.csv(do.call(rbind, comparisons), "06_supplement/ising_tilt_bridge_leader_mc_error.csv",
          row.names = FALSE)
write.csv(point, "06_supplement/ising_tilt_joint_diagnostic.csv", row.names = FALSE)
write.csv(bridge, "06_supplement/ising_tilt_bridge_diagnostic.csv", row.names = FALSE)
write.csv(full$change, "06_supplement/ising_tilt_response_matrix.csv")
subsets <- sort(unique(pmin(B, c(2L, 4L, 10L, 20L, B))))
summaries <- lapply(subsets, function(i) {
  prefix <- compare
  update <- response(draws[seq_len(i)])
  prefix$response[names(update)] <- update
  extract <- function(m, endpoint) {
    t <- if (endpoint == "joint") priority_table(m) else bridge_table(m)
    if (endpoint != "joint") t <- subset(t, source_domain == endpoint)
    setNames(t$rank, t$node)
  }
  do.call(rbind, lapply(c("joint", "physical", "psychological"), function(endpoint) {
    a <- extract(prefix, endpoint)
    b <- extract(compare, endpoint)
    baseline <- extract(model, endpoint)
    data.frame(endpoint, n_draws = 5000 * i,
      top = paste(names(a)[a == min(a)], collapse = "|"),
      spearman_against_pooled = rank_overlap(a, b)[["spearman"]],
      spearman_against_native = rank_overlap(a, baseline)[["spearman"]])
  }))
})
write.csv(do.call(rbind, summaries), "06_supplement/ising_tilt_convergence.csv", row.names = FALSE)
