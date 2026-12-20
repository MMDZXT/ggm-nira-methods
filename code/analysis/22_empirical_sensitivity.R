# Compare ranks under prespecified perturbation, association and coding choices.
source("01_code/10_network_helpers.R")
data <- readRDS("02_data/representations.rds")
dir.create("03_results/sensitivity", showWarnings = FALSE)
out <- list()
selected <- commandArgs(TRUE)
if (length(selected)) stopifnot(length(selected) == 1L, selected %in% c("ising", "ggm"))
for (file in list.files("03_results/study1", "[.]rds$", full.names = TRUE)) {
  id <- tools::file_path_sans_ext(basename(file))
  base <- readRDS(file)
  method <- base$method
  if (length(selected) && method != selected) next
  rep <- sub("^[^_]+_", "", id)
  x <- data[[rep]]
  scenarios <- list(gamma0 = list(gamma = 0), gamma025 = list(gamma = .25),
                    dose05 = list(dose = .5), dose2 = list(dose = 2))
  if (method == "ising") {
    scenarios$monte_carlo_10k <- list(repetitions = 2L)
    scenarios <- scenarios[c("monte_carlo_10k", setdiff(names(scenarios), "monte_carlo_10k"))]
  } else {
    scenarios$spearman <- list(estimator = "spearman")
    collapsed <- as.data.frame(lapply(x, function(z) ifelse(z >= 4, 4, z)))
    scenarios$pooled_upper_categories <- list(data = collapsed)
    x_occ <- data$occurrence
    ambiguous <- rowSums(x == 0 & x_occ == 1) > 0
    scenarios$exclude_ambiguous <- list(data = x[!ambiguous, ])
  }
  leader <- with(priority_table(base), node[which.min(rank)])
  scenarios$omit_top_node <- list(data = x[setdiff(names(x), leader)])
  for (s in names(scenarios)) {
    idx <- match(s, names(scenarios))
    args <- list(data = x, method = method, repetitions = 1L)
    args[names(scenarios[[s]])] <- scenarios[[s]]
    path <- file.path("03_results/sensitivity", paste(id, s, "rds", sep = "."))
    if (file.exists(path)) {
      model <- readRDS(path)
    } else {
      set.seed(22261000L + 100L * match(rep, names(data)) + idx)
      message(id, " / ", s)
      model <- do.call(fit_configuration, args)
      atomic_rds(model, path)
    }
    for (endpoint in c("joint", "bridge")) {
      tables <- if (endpoint == "joint") {
        list(a = priority_table(base), b = priority_table(model))
      } else list(a = bridge_table(base), b = bridge_table(model))
      domains <- if (endpoint == "joint") "all" else c("physical", "psychological")
      for (domain in domains) {
        nodes <- colnames(model$graph)
        if (domain != "all") nodes <- nodes[domain_for(nodes) == domain]
        ranks <- lapply(tables, function(t) {
          o <- t[match(nodes, t$node), ]
          setNames(rank(-o$native_priority), nodes)
        })
        out[[length(out) + 1L]] <- data.frame(configuration = id, sensitivity = s,
          endpoint, domain, n = model$n,
          baseline_top = paste(names(ranks$a)[ranks$a == min(ranks$a)], collapse = "|"),
          sensitivity_top = paste(names(ranks$b)[ranks$b == min(ranks$b)], collapse = "|"),
          as.list(rank_overlap(ranks$a, ranks$b)))
      }
    }
  }
}
suffix <- if (length(selected)) paste0("_", selected) else ""
write.csv(do.call(rbind, out), paste0("06_supplement/empirical_sensitivity_rank_agreement", suffix, ".csv"),
          row.names = FALSE)
