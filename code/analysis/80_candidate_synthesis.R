# Exploratory classification uses point rankings and reports independent stability evidence.
source("01_code/10_network_helpers.R")
point <- read.csv("05_tables/tab02_study1_point_ranks.csv")
ggm <- read.csv("05_tables/tab03_study2_point_ranks_ggm.csv")
path <- "05_tables/tab03_study2_point_ranks.csv"
grid <- if (file.exists(path)) read.csv(path) else
  rbind(subset(point, configuration == "ising_occurrence"), ggm)
nodes <- unique(grid$node)
ranks <- sapply(split(grid, grid$configuration), function(x) x$rank[match(nodes, x$node)])
a <- ranks[, "ising_occurrence"]
b <- ranks[, "ggm_occurrence"]
observed <- ranks[, c("ggm_frequency", "ggm_severity", "ggm_distress"), drop = FALSE]
switch_rep <- function(method) {
  values <- ranks[, startsWith(colnames(ranks), paste0(method, "_")), drop = FALSE]
  rowSums(values <= 5) > 0 & rowSums(values > 5) > 0 & apply(values, 1, function(z) diff(range(z))) >= 5
}
get_prob <- function(path, configuration, endpoint = "joint", domain = "all", metric = "top5") {
  if (!file.exists(path)) return(rep(NA_real_, length(nodes)))
  x <- read.csv(path)
  x <- x[x$configuration == configuration & x$endpoint == endpoint &
           x$domain == domain & x$metric == metric, ]
  x$estimate[match(nodes, x$node)]
}
ggm_probability <- get_prob("05_tables/bootstrap_ggm_summaries.csv", "ggm_occurrence")
ising_probability <- get_prob("05_tables/bootstrap_primary_summaries.csv", "ising_occurrence")
out <- data.frame(node = nodes, domain = domain_for(nodes), occurrence_ising_rank = a,
  occurrence_ggm_rank = b, ggm_frequency_rank = observed[,1], ggm_severity_rank = observed[,2],
  ggm_distress_rank = observed[,3], ising_occurrence_top5_probability = ising_probability,
  ggm_occurrence_top5_probability = ggm_probability,
  point_model_robust = a <= 5 & b <= 5 & rowSums(observed <= 5) >= 2,
  point_model_sensitive = xor(a <= 5, b <= 5) & abs(a - b) >= 5,
  point_measurement_sensitive_ggm = switch_rep("ggm"),
  point_measurement_sensitive_ising = if (all(paste0("ising_", names(readRDS("02_data/representations.rds"))[5:10]) %in%
       colnames(ranks))) switch_rep("ising") else NA,
  check.names = FALSE)
out$stable_same_binary_top5 <- with(out, point_model_robust &
   ising_occurrence_top5_probability >= .8 & ggm_occurrence_top5_probability >= .8)
tilt_file <- "06_supplement/ising_tilt_joint_diagnostic.csv"
if (file.exists(tilt_file)) {
  diagnostic <- read.csv(tilt_file)
  out$ising_moment_diagnostic_rank <- diagnostic$rank[match(nodes, diagnostic$node)]
  out$point_model_sensitive_with_moment_diagnostic <- with(out,
    point_model_sensitive &
    xor(ising_moment_diagnostic_rank <= 5, occurrence_ggm_rank <= 5) &
    abs(ising_moment_diagnostic_rank - occurrence_ggm_rank) >= 5)
}
out$ising_moment_top5_bootstrap_probability <- get_prob(
  "05_tables/bootstrap_tilt_sensitivity_summaries.csv", "ising_tilt_occurrence")
write.csv(out, "05_tables/tab07_candidate_classification.csv", row.names = FALSE, na = "")
