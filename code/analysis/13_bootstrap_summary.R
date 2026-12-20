# Percentile intervals and tie-aware Top-k selection, conditional on successful fits.
source("01_code/10_network_helpers.R")
args <- commandArgs(TRUE)
grid <- if (length(args)) args[1] else "primary"
files <- list.files(file.path("03_results", paste0("bootstrap_", grid, "_v1")),
                    pattern = "^paired_[0-9]+[.]rds$", full.names = TRUE)
stopifnot(length(files) > 0L)
draws <- lapply(files, readRDS)
if (grid == "primary") {
  companion <- "03_results/bootstrap_ggm_v1"
  candidate <- lapply(draws, function(d) {
    path <- file.path(companion, sprintf("paired_%05d.rds", d$index))
    if (!file.exists(path)) return(NULL)
    g <- readRDS(path)
    stopifnot(identical(d$rows, g$rows))
    g$models[["ggm_occurrence"]]
  })
  if (all(!vapply(candidate, is.null, TRUE))) {
    for (i in seq_along(draws)) draws[[i]]$models$ggm_occurrence <- candidate[[i]]
  }
}
configurations <- names(draws[[1]]$models)
interval <- function(x) {
  x <- x[is.finite(x)]
  q <- if (length(x)) quantile(x, c(.025, .5, .975), names = FALSE) else rep(NA_real_, 3)
  c(n_success = length(x), lower = q[1], median = q[2], upper = q[3])
}
diagnostics <- do.call(rbind, lapply(draws, function(d) do.call(rbind,
  lapply(configurations, function(id) {
    model <- d$models[[id]]
    data.frame(draw = d$index, configuration = id, success = is.null(model$error),
      error = if (is.null(model$error)) "" else model$error,
      warnings = paste(unique(model$warnings), collapse = " | "),
      near_pd = isTRUE(model$near_pd))
  }))))
write.csv(diagnostics, file.path("06_supplement", paste0("bootstrap_", grid, "_diagnostics.csv")),
          row.names = FALSE)
tab_for <- function(draw, config, endpoint, domain) {
  tab <- draw$models[[config]][[endpoint]]
  if (!is.null(tab) && endpoint == "bridge") tab <- tab[tab$source_domain == domain, ]
  tab
}
summaries <- list()
agreement <- list()
differences <- list()
for (endpoint in c("joint", "bridge")) {
  domains <- if (endpoint == "joint") "all" else c("physical", "psychological")
  for (domain in domains) {
    for (config in configurations) {
      tables <- Filter(Negate(is.null), lapply(draws, tab_for, config, endpoint, domain))
      if (!length(tables)) next
      all <- do.call(rbind, lapply(tables, function(t) {
        low <- rank(-t$native_priority, ties.method = "min")
        high <- rank(-t$native_priority, ties.method = "max")
        for (k in c(1L, 3L, 5L)) t[[paste0("top", k)]] <- pmax(0, pmin(1, (k - low + 1) / (high - low + 1)))
        t
      }))
      for (name in intersect(names(all), c("native_priority", "source_marginal_change",
         "mean_other_node_change", "target_mean_change", "rank", "top1", "top3", "top5"))) {
        by_node <- split(all[[name]], all$node)
        summaries[[length(summaries) + 1L]] <- do.call(rbind, lapply(names(by_node), function(node) {
          value <- by_node[[node]]
          data.frame(endpoint, domain, configuration = config, node, metric = name,
                     estimate = mean(value), as.list(interval(value)))
        }))
      }
    }
    for (pair in combn(configurations, 2, simplify = FALSE)) {
      records <- lapply(draws, function(d) {
        a <- tab_for(d, pair[1], endpoint, domain)
        b <- tab_for(d, pair[2], endpoint, domain)
        if (is.null(a) || is.null(b)) return(NULL)
        r1 <- setNames(a$rank, a$node)
        r2 <- setNames(b$rank, b$node)
        list(agreement = rank_overlap(r1, r2), difference = r1 - r2)
      })
      records <- Filter(Negate(is.null), records)
      if (!length(records)) next
      for (metric in c("agreement", "difference")) {
        values <- do.call(rbind, lapply(records, "[[", metric))
        reports <- do.call(rbind, lapply(seq_len(ncol(values)), function(i) {
          data.frame(endpoint, domain, a = pair[1], b = pair[2],
                     metric = colnames(values)[i], as.list(interval(values[, i])))
        }))
        if (metric == "agreement") agreement[[length(agreement) + 1L]] <- reports
        else differences[[length(differences) + 1L]] <- reports
      }
    }
  }
}
for (metric in c("summaries", "agreement", "differences")) {
  write.csv(do.call(rbind, get(metric)),
            file.path("05_tables", paste0("bootstrap_", grid, "_", metric, ".csv")),
            row.names = FALSE)
}
