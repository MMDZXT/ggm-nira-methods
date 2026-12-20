# Update only the marked Results passages from published summary tables.
path <- "07_manuscript/RESULTS.md"
lines <- readLines(path)
replace_section <- function(id, paragraphs) {
  start <- match(paste0("<!-- ", id, ":start -->"), lines)
  end <- match(paste0("<!-- ", id, ":end -->"), lines)
  stopifnot(!is.na(start), !is.na(end), start < end)
  lines <<- c(lines[seq_len(start)], "", paragraphs, "", lines[end:length(lines)])
}
read_table <- function(name) read.csv(file.path("05_tables", paste0(name, ".csv")))
format_pairs <- function(x, digits = 2L) {
  paste(sprintf("%.*f [%.*f, %.*f]", digits, x$median, digits, x$lower, digits, x$upper),
        collapse = ", ")
}
series <- function(values) {
  if (length(values) <= 2L) return(paste(values, collapse = " and "))
  paste(paste(head(values, -1), collapse = ", "), tail(values, 1), sep = ", and ")
}
probabilities <- function(x) series(sprintf("%.1f%%", 100 * x))
draw_counts <- function(x, unit) {
  if (length(unique(x)) == 1L) return(sprintf("%d usable %s", x[1], unit))
  sprintf("%s usable %s, respectively", series(as.character(x)), unit)
}
ordinal <- paste0("ggm_", c("frequency", "severity", "distress"))
ordered_rows <- function(x, key, values) {
  stopifnot(!anyDuplicated(x[[key]]), all(values %in% x[[key]]))
  x[match(values, x[[key]]), , drop = FALSE]
}
one <- function(x) {
  stopifnot(length(unique(x)) == 1L)
  x[1]
}
ggm <- read_table("bootstrap_ggm_summaries")
ten <- subset(ggm, endpoint == "joint" & node == "Ten")
take <- function(x, key) ordered_rows(subset(x, metric == key), "configuration", ordinal)
kl <- take(ten, "native_priority")
t1 <- take(ten, "top1")
t5 <- take(ten, "top5")
replace_section("study1-resampling", sprintf(
  paste("Across the ordinal GGMs, tension's Top-1 selection frequencies were %s and its Top-5 frequencies were %s (frequency, severity, and distress, respectively; %s).",
        "Median and empirical 95%% percentile ranges for its native joint KL were %s, in the same order.",
        "All three bootstrap medians exceeded the corresponding full-sample point estimate. Magnitude estimates were less stable than top-five membership."),
  probabilities(t1$estimate), probabilities(t5$estimate), draw_counts(kl$n_success, "draws per model"), format_pairs(kl)))

ggm_agreement <- read_table("bootstrap_ggm_agreement")
within <- ordered_rows(subset(ggm_agreement, endpoint == "joint" & a == "ggm_occurrence" &
                              metric == "spearman" & b %in% ordinal), "b", ordinal)
primary <- read_table("bootstrap_primary_agreement")
same <- subset(primary, endpoint == "joint" & a == "ising_occurrence" &
                 b == "ggm_occurrence" & metric == "spearman")
overlap <- subset(primary, endpoint == "joint" & a == "ising_occurrence" &
                    b == "ggm_occurrence" & metric == "jaccard5")
frequency_path <- "06_supplement/primary_rank_agreement_frequencies.csv"
frequencies <- if (file.exists(frequency_path)) read.csv(frequency_path)
whole_frequency <- frequencies[frequencies$domain == "all", , drop = FALSE]
moment <- read_table("bootstrap_tilt_sensitivity_agreement")
moment <- subset(moment, a == "ggm_occurrence" & b == "ising_tilt_occurrence")
moment_joint <- subset(moment, endpoint == "joint" & metric == "spearman")
moment_top <- subset(moment, endpoint == "joint" & metric == "jaccard5")
moment_bridge <- ordered_rows(subset(moment, endpoint == "bridge" & metric == "spearman"),
                              "domain", c("physical", "psychological"))
response_path <- "06_supplement/ising_response_agreement_summary.csv"
response <- if (file.exists(response_path)) read.csv(response_path)
decomposition_path <- "06_supplement/bootstrap_decomposition_diagnostics.csv"
decomposition <- if (file.exists(decomposition_path)) read.csv(decomposition_path)
decomposition_draws <- length(unique(decomposition$draw))
thresholded_ggm <- if (decomposition_draws > 0L) {
  subset(decomposition, grepl("^ggm_.*_ge[23]$", configuration) & success)
}
decomposition_key_results <- function() {
  agreement <- read_table("bootstrap_decomposition_agreement")
  joint <- subset(agreement, endpoint == "joint" & n_success > 0L)
  a <- sub("^[^_]+_", "", joint$a)
  b <- sub("^[^_]+_", "", joint$b)
  same_binary <- joint[a == b & grepl("_ge[23]$", a), ]
  rho <- subset(same_binary, metric == "spearman")
  top <- subset(same_binary, metric == "jaccard5")
  cutpoints <- subset(joint, metric == "jaccard5" & grepl("_ge[23]$", a) &
                       grepl("_ge[23]$", b) & sub("_ge[23]$", "", a) == sub("_ge[23]$", "", b))
  describe <- function(x, metric, comparison) {
    n <- nrow(x)
    if (n == 0L) return(NULL)
    if (n == 1L) return(sprintf("Median %s was %.2f for the one usable %s.",
                                metric, x$median, comparison))
    sprintf("Median %s ranged from %.2f to %.2f across %d %s.",
            metric, min(x$median), max(x$median), n,
            sub("comparison", "comparisons", comparison, fixed = TRUE))
  }
  paste(c(describe(rho, "Spearman correlation", "same-input cross-model comparison"),
          describe(top, "Top-5 Jaccard", "same-input cross-model comparison"),
          describe(cutpoints, "Top-5 Jaccard", "within-family comparison of the two cutpoints"),
          "The resampling table gives the paired percentile ranges and usable denominators for each contrast."),
        collapse = " ")
}
primary_diagnostics <- read.csv("06_supplement/bootstrap_primary_diagnostics.csv")
primary_draws <- length(unique(primary_diagnostics$draw))
primary_stage <- if (primary_draws >= 1000L) {
  "The formal 1,000-draw primary grid is complete."
} else if (primary_draws >= 200L) {
  "The 200-draw computational pilot is complete."
} else {
  sprintf("This interim snapshot includes %d of the 200 planned pilot draws.", primary_draws)
}
replace_section("study2-resampling", c(sprintf(
  paste("In the GGM-only grid, the median Spearman correlations and empirical 95%% ranges for occurrence versus frequency, severity, and distress were %s, respectively (%s)."),
  format_pairs(within, 3L), draw_counts(within$n_success, "pairs per contrast")),
  if (nrow(same) == 1L && nrow(overlap) == 1L) sprintf(
    paste("For the same-occurrence comparison, the paired Ising/GGM summary used %d draws with finite rank correlations.",
          "Median Spearman agreement was %s and median Top-5 Jaccard was %s, with empirical 95%% percentile ranges in brackets.",
          "The paired Ising/GGM analysis includes uncertainty from refitting participants and from simulating the Ising responses. %s"),
    same$n_success, format_pairs(same, 3L), format_pairs(overlap, 3L), primary_stage),
  if (!is.null(whole_frequency) && nrow(whole_frequency) == 1L && whole_frequency$rank_pairs == same$n_success &&
      whole_frequency$overlap_pairs == overlap$n_success) sprintf(
    paste("Counting the draws directly, %d of %d rank correlations were negative,",
          "and %d of %d draws had zero tie-aware Top-5 overlap."),
    whole_frequency$negative_spearman, whole_frequency$rank_pairs,
    whole_frequency$zero_jaccard, whole_frequency$overlap_pairs),
  if (!is.null(whole_frequency) && nrow(whole_frequency) == 1L &&
      whole_frequency$overlap_pairs == overlap$n_success &&
      all(c("zero_jaccard_mc_lower", "zero_jaccard_mc_upper") %in% names(whole_frequency))) {
    sprintf(paste("The zero-overlap frequency was %.1f%% (95%% binomial Monte Carlo interval %.1f%% to %.1f%%)",
                  "conditional on the empirical data and analysis pipeline."),
            100 * whole_frequency$zero_jaccard / whole_frequency$overlap_pairs,
            100 * whole_frequency$zero_jaccard_mc_lower, 100 * whole_frequency$zero_jaccard_mc_upper)
  },
  "",
  sprintf(paste("With the moment-based Ising calculation, the same-occurrence whole-network comparison used %d paired draws",
                "and gave a median Spearman correlation of %s and Top-5 Jaccard of %s.",
                "Thus the negative ordering agreement persisted under the alternative Ising response calculation."),
          moment_joint$n_success, format_pairs(moment_joint, 3L), format_pairs(moment_top, 3L)),
  "",
  if (decomposition_draws > 0L) sprintf(
    paste("The decomposition summary includes %d paired draws. The first eight were used to check workflow execution.",
          "%d of %d pipeline-by-draw evaluations returned results. Among the thresholded GGM evaluations that returned results, %d of %d required positive-definite repair of the latent association input.",
          "%s"),
    decomposition_draws, sum(decomposition$success), nrow(decomposition),
    sum(thresholded_ggm$near_pd), nrow(thresholded_ggm),
    if (decomposition_draws >= 250L) "The 250-draw decomposition grid is complete. Its percentile ranges characterize the fitted pipeline, including the association repair step." else "The formal target is 250 paired draws. Treat these thresholded contrasts as preliminary until that grid is complete."),
  "",
  if (decomposition_draws >= 250L) decomposition_key_results(),
  "",
  "The [resampling checkpoint](RESAMPLING_CHECKPOINT.md) gives usable counts and ranges by contrast."))

bridge <- take(subset(ggm, endpoint == "bridge" & domain == "psychological" & node == "Ten"), "top1")
physical <- take(subset(ggm, endpoint == "bridge" & domain == "physical" & node == "Che"), "top1")
same_bridge <- subset(primary, endpoint == "bridge" & a == "ising_occurrence" &
                        b == "ggm_occurrence" & metric == "spearman")
if (nrow(same_bridge)) {
  same_bridge <- ordered_rows(same_bridge, "domain", c("physical", "psychological"))
}
replace_section("study3-resampling", c(sprintf(
  paste("Tension ranked first as a psychological source in %s of the usable frequency, severity, and distress GGM draws, respectively (%s).",
        "For physical sources, difficulty concentrating led the frequency and severity point rankings, while chest pain ranked first in %s of draws for these two models, respectively.",
        "Figure S1 shows the selection frequencies by pipeline and source domain."),
  probabilities(bridge$estimate), draw_counts(bridge$n_success, "draws per model"), probabilities(physical$estimate[1:2])),
  if (nrow(same_bridge)) sprintf(
    paste("In the paired occurrence-only contrast, the Ising/GGM bridge agreement had median Spearman",
          "correlations and empirical 95%% ranges of %s for physical and psychological sources, respectively",
          "(%s usable pairs)."),
    format_pairs(same_bridge, 3L), paste(same_bridge$n_success, collapse = " and ")),
  "", sprintf(paste("Using the moment-based Ising calculation and %d usable pairs per direction, median Spearman",
                    "agreement with the occurrence GGM was %s for physical and psychological sources, respectively."),
              one(moment_bridge$n_success), format_pairs(moment_bridge, 3L)),
  if (!is.null(response)) {
    matched <- ordered_rows(subset(response, metric == "spearman"), "domain",
                            c("all", "physical", "psychological"))
    sprintf(paste("Across %d shared draws with the same fitted Ising networks and perturbation doses,",
                  "median Spearman agreement between the direct and moment calculations was %.3f for whole-network ranks,",
                  "%.3f for physical bridge sources, and %.3f for psychological bridge sources.",
                  "Bridge priorities were especially sensitive to the response calculation in these fits."),
            one(matched$n_success), matched$median[1], matched$median[2], matched$median[3])
  }))

sim <- read_table("tab06_study4_simulation")
sim_row <- function(s, m, metric_name) {
  row <- subset(sim, scenario == s & method == m & metric == metric_name)
  stopifnot(nrow(row) == 1L)
  row
}
native_i <- sim_row("ising_1200_moderate", "ising", "top1")
native_g <- sim_row("latent_1200_moderate", "ggm", "top1")
small_i <- sim_row("ising_400_moderate", "ising", "top1")
small_g <- sim_row("latent_400_moderate", "ggm", "top1")
mis_i <- sim_row("ising_1200_moderate", "ggm", "top1")
mis_g <- sim_row("latent_1200_moderate", "ising", "top1")
moderate <- sim_row("hurdle_1200_moderate", "ggm", "top1")
high <- sim_row("hurdle_1200_high", "ggm", "top1")
moderate_rank <- sim_row(moderate$scenario, "ggm", "spearman")
high_rank <- sim_row(high$scenario, "ggm", "spearman")
dynamic_i <- sim_row("dynamic_1200_moderate", "ising", "spearman")
dynamic_g <- sim_row("dynamic_1200_moderate", "ggm", "spearman")
nested <- read.csv("06_supplement/simulation_interval_calibration_summary.csv")
type1 <- subset(nested, metric == "type_I_error")
power <- subset(nested, metric == "power")
coverage <- ordered_rows(subset(nested, metric == "coverage"), "scenario",
                         c("equal_joint_kl", "different_joint_kl"))
mc_rate <- function(x) sprintf("%.1f%% [%.1f%%, %.1f%%]", 100 * x$estimate,
                               100 * x$mc_lower, 100 * x$mc_upper)
replace_section("study4-results", c(sprintf(
  paste("Figure 7 and Table 6 summarize %d screening replications per scenario. At N = 1,200, Top-1 recovery was %.2f (MCSE %.2f) for the matched Ising pipeline and %.2f (MCSE %.2f) for the matched latent Gaussian pipeline.",
        "At N = 400 the corresponding recovery estimates were %.2f (MCSE %.2f) and %.2f (MCSE %.2f).",
        "In the N = 1,200 Ising generator, the tetrachoric GGM yielded mean Top-1 recovery of %.2f and mean Spearman correlation of %.2f.",
        "Ising fitted to dichotomized latent Gaussian observations yielded a mean Top-1 recovery of %.2f and mean Spearman correlation of %.2f.",
        "Top-1 recovery credits ties fractionally. The two summaries address first-target recovery and broader rank recovery."),
  one(sim$planned), native_i$mean, native_i$monte_carlo_se, native_g$mean, native_g$monte_carlo_se,
  small_i$mean, small_i$monte_carlo_se, small_g$mean, small_g$monte_carlo_se,
  mis_i$mean, sim_row(mis_i$scenario, "ggm", "spearman")$mean,
  mis_g$mean, sim_row(mis_g$scenario, "ising", "spearman")$mean),
  "", sprintf(
    paste("At N = 1,200, GGM Top-1 recovery of the latent benchmark was %.2f with an independent zero hurdle of .30 and %.2f with a hurdle of .65.",
          "Mean rank correlations in the hurdle conditions used %d and %d defined GGM rankings, respectively. Constant priorities leave the correlation undefined.",
          "In the dynamic condition at N = 1,200, mean correlations with the known off-source intervention ordering were %.2f for Ising and %.2f for the GGM (%d and %d defined ranks).",
          "These results concern the selected generators and sample sizes."),
    moderate$mean, high$mean, moderate_rank$n_metric, high_rank$n_metric,
    dynamic_i$mean, dynamic_g$mean, dynamic_i$n_metric, dynamic_g$n_metric),
  "", sprintf(
    paste("The nested Gaussian study attempted %d outer replications per condition with %d inner resamples each.",
          "Coverage of the known null and nonzero joint-KL contrasts was %s and %s, respectively (%d and %d usable intervals).",
          "Estimated Type I error was %s and power was %s for a true difference of %.3f. Brackets give exact 95%% binomial Monte Carlo intervals.",
          "The coverage point estimates fell below 95%%, although both Monte Carlo intervals included nominal coverage. These operating characteristics apply to the specified contrast, generators, and inner resample count."),
    one(nested$outer_B), one(nested$inner_B), mc_rate(coverage)[1], mc_rate(coverage)[2],
    coverage$usable[1], coverage$usable[2], mc_rate(type1), mc_rate(power), power$true_difference)))

staging <- tempfile(tmpdir = dirname(path))
writeLines(lines, staging)
stopifnot(file.rename(staging, path))

path <- "07_manuscript/SUMMARY_ZH.md"
lines <- readLines(path)
replace_section("completed-evidence", c(sprintf(
  paste0("高斯模型内部的配对重抽样已完成 %d 次。出现指标相同的比较中，补充的 Ising 矩估计敏感性分析使用 %d 次配对重抽样，",
         "全网排序的 Spearman 相关中位数为 %.3f（经验 95%% 百分位范围 %.3f 至 %.3f）。采用直接模拟的主分析汇总了 %d 次可用配对重抽样（正式分析目标为 1,000 次）。"),
  one(within$n_success), moment_joint$n_success, moment_joint$median, moment_joint$lower, moment_joint$upper, same$n_success),
  if (decomposition_draws > 0L) sprintf(
    "阈值分解已汇总 %d 次重抽样，%d 次模型评估中有 %d 次返回结果。二分阈值表征的 GGM 分析中，%d 次返回结果的拟合有 %d 次需要对潜在相关矩阵进行正定修正。前 8 次用于检查流程，正式分析目标为 250 次。",
    decomposition_draws, nrow(decomposition), sum(decomposition$success), nrow(thresholded_ggm),
    sum(thresholded_ggm$near_pd)),
  "", sprintf(paste0("筛查模拟每个情境完成 %d 次重复。在样本量为 1,200 且模型与生成机制匹配时，Ising 模型和潜在高斯模型的首位恢复率分别为 %.2f 和 %.2f。",
                    "在所检验的动态情境中，两种方法对方向性干预排序的恢复均有限。独立的高斯区间校准研究每个条件完成 %d 次外层重复。"),
              one(sim$planned), native_i$mean, native_g$mean, one(nested$outer_B))))
staging <- tempfile(tmpdir = dirname(path))
writeLines(lines, staging)
stopifnot(file.rename(staging, path))
