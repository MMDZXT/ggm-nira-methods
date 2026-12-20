# Condense leading native effects and their model-specific bootstrap uncertainty.
point <- read.csv("05_tables/tab02_study1_point_ranks.csv")
bridge <- read.csv("05_tables/tab05_study3_bridge_priorities.csv")
ggm <- read.csv("05_tables/bootstrap_ggm_summaries.csv")
ising <- read.csv("05_tables/bootstrap_primary_summaries.csv")
uncertainty <- rbind(ggm, subset(ising, configuration == "ising_occurrence"))
make_table <- function(point, endpoint) {
  domain <- if (endpoint == "joint") rep("all", nrow(point)) else point$source_domain
  point$key <- paste(point$configuration, domain, point$node)
  summary <- uncertainty[uncertainty$endpoint == endpoint, ]
  summary$key <- with(summary, paste(configuration, domain, node))
  extract <- function(metric, col) {
    t <- summary[summary$metric == metric, ]
    t[[col]][match(point$key, t$key)]
  }
  method <- ifelse(startsWith(point$configuration, "ising"), "Ising", "GGM")
  output <- data.frame(configuration = point$configuration, source_domain = domain,
    node = point$node, point_rank = point$rank,
    priority_unit = if (endpoint == "joint") {
      ifelse(method == "Ising", "Expected active count reduction", "Joint KL")
    } else ifelse(method == "Ising", "Mean target activation probability reduction",
                  "Target-domain marginal KL"),
    native_priority = point$native_priority, priority_lower = extract("native_priority", "lower"),
    priority_upper = extract("native_priority", "upper"),
    source_marginal_change = point$source_marginal_change,
    source_change_lower = extract("source_marginal_change", "lower"),
    source_change_upper = extract("source_marginal_change", "upper"),
    source_or_target_unit = ifelse(method == "Ising", "Activation probability", "Latent mean"),
    selection_probability_top1 = extract("top1", "estimate"),
    selection_probability_top3 = extract("top3", "estimate"),
    selection_probability_top5 = extract("top5", "estimate"),
    bootstrap_draws = extract("native_priority", "n_success"))
  if (endpoint == "bridge") {
    output$target_mean_change <- point$target_mean_change
    output$target_change_lower <- extract("target_mean_change", "lower")
    output$target_change_upper <- extract("target_mean_change", "upper")
  }
  output[order(output$configuration, output$source_domain, output$point_rank), ]
}
write.csv(make_table(subset(point, rank <= 5), "joint"),
          "05_tables/tab08_joint_priority_effects.csv", row.names = FALSE, na = "")
write.csv(make_table(subset(bridge, rank <= 3), "bridge"),
          "05_tables/tab09_bridge_priority_effects.csv", row.names = FALSE, na = "")
