# Exact frequencies in the completed primary bootstrap, using existing rank contrasts.
source("01_code/10_network_helpers.R")
primary <- "03_results/bootstrap_primary_v1"
ggm <- "03_results/bootstrap_ggm_v1"
files <- sprintf("paired_%05d.rds", seq_len(1000L))
stopifnot(all(file.exists(file.path(primary, files))),
          all(file.exists(file.path(ggm, files))))
compare <- function(a, b, domain) {
  ia <- match(b$node, a$node)
  stopifnot(!anyNA(ia), !anyDuplicated(ia), nrow(a) == nrow(b))
  agreement <- rank_overlap(setNames(a$rank[ia], b$node), setNames(b$rank, b$node))
  data.frame(domain, spearman = agreement[["spearman"]],
             jaccard = agreement[[if (domain == "all") "jaccard5" else "jaccard3"]])
}
top_five_membership <- function(priority) {
  first <- rank(-priority, ties.method = "min")
  last <- rank(-priority, ties.method = "max")
  pmax(0, pmin(1, (6 - first) / (last - first + 1)))
}
robustness <- function(ising, gaussian_models) {
  configs <- c("ggm_occurrence", "ggm_frequency", "ggm_severity", "ggm_distress")
  tables <- c(list(ising$joint), lapply(gaussian_models[configs], "[[", "joint"))
  if (length(tables) != 5L || any(vapply(tables, is.null, TRUE))) return(NULL)
  nodes <- ising$joint$node
  stopifnot(all(vapply(tables, function(tab) setequal(tab$node, nodes), TRUE)))
  top <- vapply(tables, function(tab) {
    top_five_membership(tab$native_priority[match(nodes, tab$node)])
  }, numeric(length(nodes)))
  # Probability of membership in at least two of the three ordinal GGM top sets,
  # conditional on draw ranks and independent tie ordering across pipelines.
  ordinal <- top[, 3L] * top[, 4L] * (1 - top[, 5L]) +
    top[, 3L] * (1 - top[, 4L]) * top[, 5L] + top[, 4L] * top[, 5L]
  setNames(top[, 1L] * top[, 2L] * ordinal, nodes)
}
paired <- lapply(files, function(file) {
  a <- readRDS(file.path(primary, file))
  b <- readRDS(file.path(ggm, file))
  stopifnot(identical(a$index, b$index), identical(a$rows, b$rows))
  ising <- a$models$ising_occurrence
  gaussian <- b$models$ggm_occurrence
  if (is.null(ising$joint) || is.null(gaussian$joint)) return(NULL)
  agreement <- rbind(compare(ising$joint, gaussian$joint, "all"),
        compare(subset(ising$bridge, source_domain == "physical"),
                subset(gaussian$bridge, source_domain == "physical"), "physical"),
        compare(subset(ising$bridge, source_domain == "psychological"),
                subset(gaussian$bridge, source_domain == "psychological"), "psychological"))
  list(agreement = agreement, robustness = robustness(ising, b$models))
})
rows <- do.call(rbind, lapply(paired, "[[", "agreement"))
mc_interval <- function(events, trials) {
  if (trials == 0L) return(c(NA_real_, NA_real_))
  binom.test(events, trials)$conf.int
}
report <- do.call(rbind, lapply(split(rows, rows$domain), function(x) {
  rho <- x$spearman[is.finite(x$spearman)]
  overlap <- x$jaccard[is.finite(x$jaccard)]
  negative_count <- sum(rho < 0)
  zero_count <- sum(overlap == 0)
  negative_mc <- mc_interval(negative_count, length(rho))
  # With five psychological sources, two Top-3 sets cannot be disjoint.
  zero_mc <- if (x$domain[1] == "psychological") c(NA_real_, NA_real_) else
    mc_interval(zero_count, length(overlap))
  data.frame(domain = x$domain[1], rank_pairs = length(rho),
             negative_spearman = negative_count, overlap_pairs = length(overlap),
             top_k = if (x$domain[1] == "all") 5L else 3L, zero_jaccard = zero_count,
             negative_spearman_mc_lower = negative_mc[1],
             negative_spearman_mc_upper = negative_mc[2],
             zero_jaccard_mc_lower = zero_mc[1], zero_jaccard_mc_upper = zero_mc[2])
}))
write.csv(report, "06_supplement/primary_rank_agreement_frequencies.csv", row.names = FALSE)

joint <- Filter(Negate(is.null), lapply(paired, "[[", "robustness"))
stopifnot(length(joint) > 0L)
joint <- do.call(rbind, joint)
expected <- rowSums(joint)
nodes <- data.frame(node = colnames(joint), usable_draws = nrow(joint),
                    eligible_draws = colSums(joint > 0),
                    joint_selection_probability = colMeans(joint))
summary <- data.frame(usable_draws = nrow(joint),
                      draws_with_any_eligible_node = sum(expected > 0),
                      mean_expected_candidates = mean(expected))
write.csv(nodes, "06_supplement/primary_joint_candidate_selection.csv", row.names = FALSE)
write.csv(summary, "06_supplement/primary_joint_candidate_selection_summary.csv", row.names = FALSE)
