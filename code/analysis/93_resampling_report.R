# Report the exact draws used in the formatted summaries, independently of live jobs.
file <- "05_tables/bootstrap_primary_agreement.csv"
ggm_file <- "05_tables/bootstrap_ggm_agreement.csv"
if (!file.exists(file) || !file.exists(ggm_file)) quit(save = "no")
primary <- read.csv(file)
ggm <- read.csv(ggm_file)
optional_agreement <- function(grid) {
  path <- file.path("05_tables", paste0("bootstrap_", grid, "_agreement.csv"))
  if (!file.exists(path)) return(NULL)
  x <- read.csv(path)
  if (grid == "tilt_sensitivity") {
    x <- x[x$metric == "spearman" | (x$endpoint == "joint" & x$metric == "jaccard5") |
           (x$endpoint == "bridge" & x$metric == "jaccard3"), ]
    x <- x[x$a == "ising_tilt_occurrence" | x$b == "ising_tilt_occurrence", ]
  } else {
    x <- x[x$metric == "spearman" | (x$endpoint == "joint" & x$metric == "jaccard5") |
           (x$endpoint == "bridge" & x$metric == "jaccard3"), ]
    family_a <- sub("_.*$", "", x$a)
    family_b <- sub("_.*$", "", x$b)
    a <- sub("^[^_]+_", "", x$a)
    b <- sub("^[^_]+_", "", x$b)
    attribute_a <- sub("_ge[23]$", "", a)
    attribute_b <- sub("_ge[23]$", "", b)
    cut_a <- a != attribute_a
    cut_b <- b != attribute_b
    same_binary <- family_a != family_b & a == b & cut_a
    within_attribute <- family_a == family_b & attribute_a == attribute_b & (cut_a | cut_b)
    occurrence_anchor <- family_a == "ising" & family_b == "ising" &
      ((a == "occurrence" & cut_b) | (b == "occurrence" & cut_a))
    x <- x[same_binary | within_attribute | occurrence_anchor, ]
  }
  x
}
rows <- rbind(
  primary[primary$a == "ising_occurrence" & primary$metric %in%
    c("spearman", "kendall", "jaccard1", "jaccard3", "jaccard5", "rbo"), ],
  ggm[ggm$endpoint == "joint" & ggm$a == "ggm_occurrence" & ggm$metric %in%
        c("spearman", "kendall", "jaccard1", "jaccard3", "jaccard5", "rbo"), ],
  optional_agreement("decomposition"), optional_agreement("tilt_sensitivity"))
table <- apply(rows, 1, function(r) {
  sprintf("| %s | %s | %s | %s | %s | %d | %.3f | [%.3f, %.3f] |",
          r[1], r[2], r[3], r[4], r[5], as.integer(r[6]), as.numeric(r[8]),
          as.numeric(r[7]), as.numeric(r[9]))
})
diagnostic <- read.csv("06_supplement/bootstrap_ggm_diagnostics.csv")
d <- aggregate(cbind(near_pd, success) ~ configuration, diagnostic, mean)
detail <- apply(d, 1L, function(r) sprintf("- %s, %.1f%% successful fits and %.1f%% requiring a PD projection.",
    r[1], 100 * as.numeric(r[3]), 100 * as.numeric(r[2])))
pilot_file <- "06_supplement/bootstrap_decomposition_diagnostics.csv"
pilot <- if (file.exists(pilot_file)) read.csv(pilot_file)
pilot_detail <- if (!is.null(pilot)) {
  by_pipeline <- split(pilot, pilot$configuration)
  c("## Decomposition fitting diagnostics", "",
    "Counts describe execution on the saved decomposition draws. Repair counts refer to the latent association input. Warnings can accompany returned results.", "",
    "| Pipeline | Attempted | Returned | Warning recorded | Positive-definite repair |",
    "| --- | ---: | ---: | ---: | ---: |",
    vapply(by_pipeline, function(x) {
      sprintf("| %s | %d | %d | %d | %s |", x$configuration[1], nrow(x),
              sum(x$success), sum(nzchar(x$warnings)),
              if (startsWith(x$configuration[1], "ggm_")) as.character(sum(x$near_pd)) else "—")
    }, ""), "")
}
cutpoint_file <- "06_supplement/paired_cutpoint_agreement_summary.csv"
cutpoint_detail <- if (file.exists(cutpoint_file)) {
  x <- read.csv(cutpoint_file)
  c("## Within-draw change in cross-model agreement", "",
    "Differences are the higher cutpoint minus the lower cutpoint. Rows use draws with finite agreement at both thresholds.",
    if (all(x$attempted >= 250)) "All contrasts reached the 250-draw target." else
      "Ranges are preliminary while any contrast has fewer than 250 attempted draws.", "",
    "| Attribute | Metric | Usable / attempted | Median change | 95% percentile range |",
    "| --- | --- | ---: | ---: | ---: |",
    with(x, sprintf("| %s | %s | %d / %d | %.3f | [%.3f, %.3f] |",
                    attribute, metric, usable, attempted, median, lower, upper)), "")
}
writeLines(c("# Resampling checkpoint", "",
  "Rows give the number of usable paired draws and empirical 95% percentile ranges. The first eight decomposition draws checked execution. Counts in the table identify how many usable pairs contribute to each contrast. The fixed five-node psychological source domain makes Top-5 Jaccard uninformative. Thresholded rows compare Ising and GGM on the same binary values, compare cutpoints within each model and attribute, compare each ordinal GGM with its cutpoint variants, or compare each thresholded Ising fit with the occurrence Ising fit. Bridge rows use Top-3 overlap. Full grids, node-level rank differences, and selection frequencies are in the CSV tables.",
  "",
  "| Endpoint | Source domain | Pipeline A | Pipeline B | Metric | Pairs | Median | 95% range |",
  "| --- | --- | --- | --- | --- | ---: | ---: | ---: |", table, "",
  cutpoint_detail, pilot_detail, "## GGM fitting diagnostics", "", detail), "07_manuscript/RESAMPLING_CHECKPOINT.md")
