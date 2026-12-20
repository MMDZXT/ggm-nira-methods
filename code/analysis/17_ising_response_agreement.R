# Compare the two Ising response calculations on shared, saved participant draws.
source("01_code/10_network_helpers.R")
primary <- "03_results/bootstrap_primary_v1"
moment <- "03_results/bootstrap_tilt_sensitivity_v1"
files <- intersect(list.files(primary, "^paired_[0-9]+[.]rds$"),
                   list.files(moment, "^paired_[0-9]+[.]rds$"))
stopifnot(length(files) > 0L)
by_draw <- lapply(files, function(file) {
  direct <- readRDS(file.path(primary, file))
  tilt <- readRDS(file.path(moment, file))
  stopifnot(identical(direct$index, tilt$index), identical(direct$rows, tilt$rows))
  a <- direct$models$ising_occurrence
  b <- tilt$models$ising_tilt_occurrence
  if (is.null(a$joint) || is.null(b$joint)) return(NULL)
  stopifnot(isTRUE(all.equal(a$edge, b$edge, tolerance = 1e-10)),
            isTRUE(all.equal(a$joint$native_parameter, b$joint$native_parameter,
                             tolerance = 1e-10)))
  compare <- function(domain, x, y) {
    stopifnot(identical(x$node, y$node))
    data.frame(draw = direct$index, domain,
               as.list(rank_overlap(setNames(x$rank, x$node), setNames(y$rank, y$node))))
  }
  rbind(compare("all", a$joint, b$joint),
        compare("physical", subset(a$bridge, source_domain == "physical"),
                subset(b$bridge, source_domain == "physical")),
        compare("psychological", subset(a$bridge, source_domain == "psychological"),
                subset(b$bridge, source_domain == "psychological")))
})
out <- do.call(rbind, by_draw)
stopifnot(nrow(out) > 0L)
write.csv(out, "06_supplement/ising_response_agreement_by_draw.csv", row.names = FALSE)
metrics <- c("spearman", "jaccard1", "jaccard3", "jaccard5")
summary <- do.call(rbind, lapply(split(out, out$domain), function(x) {
  do.call(rbind, lapply(metrics, function(metric) {
    values <- x[[metric]][is.finite(x[[metric]])]
    q <- quantile(values, c(.025, .5, .975), names = FALSE)
    data.frame(domain = x$domain[1], metric, n_success = length(values),
               lower = q[1], median = q[2], upper = q[3])
  }))
}))
write.csv(summary, "06_supplement/ising_response_agreement_summary.csv", row.names = FALSE)
