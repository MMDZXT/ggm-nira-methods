# Build vector PDF/SVG and a 450-dpi PNG. Every panel also has a standalone PDF.
source("01_code/10_network_helpers.R")
palette <- c(physical = "#126B77", psychological = "#A64E22", ising = "#52448D",
             ggm = "#225E84", neutral = "#515867")
ink <- "#212631"
soft <- "#E4E8ED"
pipeline_labels <- c(ising_occurrence = "Occ. Ising", ggm_occurrence = "Occ. GGM",
                     ggm_frequency = "Freq. GGM", ggm_severity = "Sev. GGM",
                     ggm_distress = "Dist. GGM")
domain_symbol <- function(nodes) ifelse(domain_for(nodes) == "psychological", 24, 21)
setup <- function() par(family = "sans", mar = c(4.2, 4.1, 2.5, 1), las = 1,
                       mgp = c(2.35, .65, 0), tcl = -.25, fg = ink, col.axis = ink)
draw_figure <- function(slug, panels, columns = 2L, width = 7.1, single_height = 3.05,
                        directory = "04_figures") {
  rows <- ceiling(length(panels) / columns)
  height <- rows * single_height
  stem <- tempfile(pattern = paste0(".", slug, "-"), tmpdir = directory)
  on.exit(unlink(paste0(stem, c(".pdf", ".svg", ".png"))))
  devices <- list(
    pdf = function() cairo_pdf(paste0(stem, ".pdf"), width, height),
    svg = function() svg(paste0(stem, ".svg"), width, height),
    png = function() png(paste0(stem, ".png"), width, height, units = "in", res = 450, type = "cairo"))
  plot_panel <- function(i) {
    setup()
    panels[[i]]()
    title(main = paste(LETTERS[i], names(panels)[i], sep = "   "), adj = 0, cex.main = .91)
  }
  for (ext in names(devices)) {
    devices[[ext]]()
    par(mfrow = c(rows, columns))
    for (i in seq_along(panels)) plot_panel(i)
    dev.off()
    stopifnot(file.rename(paste0(stem, ".", ext),
                          file.path(directory, paste0(slug, ".", ext))))
  }
  dir.create(file.path(directory, "panels"), showWarnings = FALSE)
  for (i in seq_along(panels)) {
    panel <- tempfile(pattern = ".panel-", tmpdir = file.path(directory, "panels"), fileext = ".pdf")
    cairo_pdf(panel, width / columns, single_height)
    plot_panel(i)
    dev.off()
    stopifnot(file.rename(panel, file.path(directory, "panels",
                                         paste0(slug, "_", tolower(LETTERS[i]), ".pdf"))))
  }
}
draw_cutpoint_agreement <- function() {
  path <- "06_supplement/paired_cutpoint_agreement_summary.csv"
  if (!file.exists(path)) return(invisible(NULL))
  data <- read.csv(path)
  attributes <- c("frequency", "severity", "distress")
  panel <- function(metric, label) {
    rows <- data[data$metric == metric, ]
    stopifnot(setequal(rows$attribute, attributes), !anyDuplicated(rows$attribute))
    rows <- rows[match(attributes, rows$attribute), ]
    y <- 3:1
    limit <- max(.1, abs(c(rows$lower, rows$upper)), na.rm = TRUE)
    par(mar = c(4.2, 6.1, 3.2, 1))
    plot(c(-limit, limit), c(.6, 3.4), type = "n", yaxt = "n",
         xlab = label, ylab = "")
    axis(2, at = y, labels = sprintf("%s (%d/%d)", tools::toTitleCase(rows$attribute),
                                   rows$usable, rows$attempted), cex.axis = .74)
    abline(v = 0, lty = 3, col = palette["neutral"])
    segments(rows$lower, y, rows$upper, y, lwd = 1.6, col = palette["ggm"])
    points(rows$median, y, pch = 16, col = palette["ggm"])
    status <- if (max(rows$attempted) < 250L) "Interim decomposition" else "Formal decomposition"
    mtext(status, side = 3, adj = 0, line = .28, cex = .63)
  }
  draw_figure("figs03_paired_cutpoint_agreement", list(
    "Rank correlation" = function() panel("spearman", "Change in Spearman correlation"),
    "Top-five overlap" = function() panel("jaccard5", "Change in Top-5 Jaccard")),
    directory = "06_supplement")
}
if (identical(commandArgs(TRUE), "decomposition")) {
  draw_cutpoint_agreement()
  quit(save = "no")
}
concept_panel <- function(labels, notes, colors) {
  plot.new()
  plot.window(c(0, 1), c(0, 1))
  y <- seq(.82, .17, length.out = length(labels))
  for (i in seq_along(y)) {
    points(.055, y[i], pch = 15, col = colors[i], cex = .75)
    text(.1, y[i], labels[i], adj = 0, font = 2, cex = .86)
    note_size <- min(.72, .88 / strwidth(notes[i], cex = 1))
    text(.1, y[i] - .105, notes[i], adj = 0, cex = note_size, col = palette["neutral"])
  }
}
draw_figure("fig01_methodological_framework", list(
  "Empirical contrasts" = function() concept_panel(
    c("Whole-network priorities", "Model and representation", "Bidirectional bridges"),
    c("Occurrence Ising and ordinal latent GGMs", "Hold observed data or model family fixed", "Rank sources in each direction"),
    palette[c("ising", "ggm", "physical")]),
  "Simulation and synthesis" = function() concept_panel(
    c("Projection recovery", "Dynamic intervention recovery", "Candidate classification"),
    c("Known binary and latent Gaussian generators", "Known directional transition structure", "Paired rank uncertainty and sensitivity"),
    palette[c("ising", "ggm", "psychological")])))
point_path <- "05_tables/tab02_study1_point_ranks.csv"
if (file.exists(point_path)) {
  point <- read.csv(point_path)
  ids <- unique(point$configuration)
  labels <- c("Occurrence Ising", "Frequency GGM", "Severity GGM", "Distress GGM")
  models <- lapply(ids, function(id) readRDS(file.path("03_results/study1", paste0(id, ".rds"))))
  network_panel <- function(model) {
    graph <- model$graph
    nodes <- colnames(graph)
    angle <- seq(pi / 2, pi / 2 - 2 * pi, length.out = ncol(graph) + 1L)[- (ncol(graph) + 1L)]
    xy <- cbind(cos(angle), sin(angle))
    plot.new()
    plot.window(c(-1.37, 1.37), c(-1.31, 1.31), asp = 1)
    e <- which(upper.tri(graph) & graph != 0, arr.ind = TRUE)
    w <- graph[e]
    if (length(w)) {
      segments(xy[e[,1],1], xy[e[,1],2], xy[e[,2],1], xy[e[,2],2],
               col = ifelse(w > 0, "#536C8588", "#AC4F3188"), lwd = .4 + 2.2 * abs(w) / max(abs(w)))
    }
    points(xy, pch = domain_symbol(nodes), cex = .85, bg = palette[domain_for(nodes)], col = "white")
    text(1.17 * xy, labels = nodes, cex = .59, col = palette[domain_for(nodes)])
  }
  draw_figure("fig02_network_comparison", setNames(lapply(models, function(m) {
    force(m)
    function() network_panel(m)
  }), labels))
  rank_panel <- function(x, y, xlab, ylab) {
    plot(x$rank, y$rank[match(x$node, y$node)], xlab = xlab, ylab = ylab,
         xlim = c(1, nrow(x)), ylim = c(nrow(x), 1), pch = domain_symbol(x$node),
         col = "white", cex = 1.05, bg = palette[domain_for(x$node)], axes = FALSE)
    ticks <- c(1, seq(5, nrow(x), by = 5))
    axis(1, ticks)
    axis(2, ticks)
    box()
    abline(a = 0, b = 1, lty = 3, col = "#596273")
    ix <- which(x$rank <= 3 | y$rank[match(x$node, y$node)] <= 3)
    text(x$rank[ix], y$rank[match(x$node[ix], y$node)], x$node[ix], pos = 4, cex = .58, xpd = TRUE)
  }
  tabs <- split(point, factor(point$configuration, levels = ids))
  panels <- setNames(lapply(2:4, function(i) {
    force(i)
    function() rank_panel(tabs[[1]], tabs[[i]], "Occurrence Ising rank", paste(labels[i], "rank"))
  }), paste(labels[2:4], "comparison"))
  panels[["Ising baseline calibration"]] <- function() {
    model <- models[[1]]
    prevalence <- colMeans(readRDS("02_data/representations.rds")$occurrence)
    modelled <- model$response$baseline
    plot(prevalence, modelled, xlab = "Observed occurrence prevalence",
         ylab = "Simulated baseline prevalence", pch = domain_symbol(names(prevalence)), col = "white",
         bg = palette[domain_for(names(prevalence))], xlim = range(c(prevalence, modelled)),
         ylim = range(c(prevalence, modelled)), asp = 1)
    abline(0, 1, lty = 3, col = "#596273")
  }
  ggm_summary <- read.csv("05_tables/bootstrap_ggm_summaries.csv")
  leader <- subset(ggm_summary, endpoint == "joint" & node == "Ten" &
                     configuration %in% ids[-1])
  leader <- leader[order(match(leader$configuration, ids)), ]
  panels[["Tension selection in ordinal GGMs"]] <- function() {
    first <- subset(leader, metric == "top1")
    fifth <- subset(leader, metric == "top5")
    x <- seq_along(first$configuration)
    plot(x, first$estimate, xlim = c(.7, 3.3), ylim = c(0, 1.05), xaxt = "n",
         xlab = "Rating representation", ylab = "Selection frequency",
         pch = 16, col = palette["ggm"])
    axis(1, x, sub("ggm_", "", first$configuration), cex.axis = .75)
    points(x, fifth$estimate, pch = 17, col = palette["ggm"])
    legend("bottomleft", c("Top 1", "Top 5"), pch = c(16, 17),
           col = palette["ggm"], bty = "n", cex = .7)
  }
  panels[["Tension joint KL in ordinal GGMs"]] <- function() {
    kl <- subset(leader, metric == "native_priority")
    x <- seq_along(kl$configuration)
    fitted <- point$native_priority[match(paste(kl$configuration, "Ten"),
                                           paste(point$configuration, point$node))]
    plot(x, kl$median, xlim = c(.7, 3.3), ylim = range(0, kl$upper, fitted), xaxt = "n",
         xlab = "Rating representation", ylab = "Native joint KL", pch = 16,
         col = palette["ggm"])
    axis(1, x, sub("ggm_", "", kl$configuration), cex.axis = .75)
    segments(x, kl$lower, x, kl$upper, col = palette["ggm"])
    points(x + .09, fitted, pch = 1, col = palette["neutral"])
    legend("topleft", c("Bootstrap median", "Full-sample fit"), pch = c(16, 1),
           col = palette[c("ggm", "neutral")], bty = "n", cex = .65)
  }
  draw_figure("fig03_study1_ising_vs_ggmnira_targets", panels)
}
path <- "05_tables/tab04_study2_rank_agreement.csv"
if (!file.exists(path)) path <- "05_tables/tab04_study2_rank_agreement_ggm.csv"
if (file.exists(path)) {
  comp <- read.csv(path)
  for_metric <- function(metric) {
    groups <- c("model_pipeline", "representation", "combined")
    group_labels <- c("Same data", "Same model", "Both vary")
    if (length(unique(comp$contrast)) == 1L) {
      comp$contrast <- ifelse(grepl("_ge[23]$", comp$a) | grepl("_ge[23]$", comp$b),
                              "cutpoints", "raw")
      groups <- c("raw", "cutpoints")
      group_labels <- c("Recorded inputs", "Includes cutpoint")
    }
    boxplot(comp[[metric]] ~ factor(comp$contrast, levels = groups),
            names = group_labels, ylab = metric,
            col = "#E6ECF2", border = palette["neutral"], outline = FALSE)
    set.seed(90261001L)
    stripchart(comp[[metric]] ~ factor(comp$contrast, levels = groups), method = "jitter",
               jitter = .11, vertical = TRUE, pch = 21, col = "#FFFFFF70", bg = "#225E8490", add = TRUE)
  }
  draw_figure("fig04_measurement_model_decomposition", list(
    "Rank correlation" = function() for_metric("spearman"),
    "Top-five agreement" = function() for_metric("jaccard5")))
}
path <- "05_tables/tab05_study3_bridge_priorities.csv"
if (file.exists(path)) {
  bridge <- read.csv(path)
  bridge_panel <- function(source) {
    b <- subset(bridge, source_domain == source)
    codes <- intersect(names(pipeline_labels), unique(b$configuration))
    nodes <- b$node[b$configuration == codes[1]]
    plot(c(1, length(codes)), c(length(nodes), 1), ylim = c(length(nodes), 1),
         type = "n", xaxt = "n",
         xlab = "Analysis pipeline", ylab = "Within-direction rank")
    axis(1, seq_along(codes), pipeline_labels[codes], cex.axis = .63)
    for (node in nodes) {
      ranks <- b$rank[match(paste(codes, node), paste(b$configuration, b$node))]
      lines(seq_along(codes), ranks, col = if (min(ranks) <= 3) palette[source] else soft,
            type = "b", pch = if (min(ranks) <= 3) 19 else 1, cex = .55)
    }
    for (i in seq_along(codes)) {
      current <- b[b$configuration == codes[i], ]
      leaders <- current$node[current$rank == min(current$rank)]
      text(i, min(current$rank), paste(leaders, collapse = ", "), pos = 3, cex = .58, xpd = TRUE)
    }
  }
  draw_figure("fig05_bidirectional_bridge_targets", list(
    "Physical to psychological" = function() bridge_panel("physical"),
    "Psychological to physical" = function() bridge_panel("psychological")))
  heatmap_panel <- function(id, source) {
    response <- as.matrix(read.csv(file.path("06_supplement", paste0("bridge_response_", id, ".csv")),
                                   row.names = 1, check.names = FALSE))
    selected <- domain_for(colnames(response)) == source
    cross <- response[!selected, selected, drop = FALSE]
    par(mar = c(4.7, 4.1, 2.5, 1))
    lim <- max(abs(cross))
    if (lim == 0) lim <- 1
    image(seq_len(ncol(cross)), seq_len(nrow(cross)), t(cross),
          col = hcl.colors(31, "Blue-Red 3"), zlim = c(-lim, lim), axes = FALSE,
          xlab = paste(tools::toTitleCase(source), "source"), ylab = "Target node")
    axis(2, seq_len(nrow(cross)), rownames(cross),
         cex.axis = if (nrow(cross) > 5) .55 else .75, gap.axis = 0)
    axis(1, seq_len(ncol(cross)), colnames(cross), las = 2, cex.axis = .53)
    mtext(sprintf("Native range ±%.3f", lim), side = 3, line = .1, cex = .65)
  }
  draw_figure("fig06_cross_domain_responses", list(
    "Ising probabilities" = function() heatmap_panel("ising_occurrence", "physical"),
    "Ising probabilities" = function() heatmap_panel("ising_occurrence", "psychological"),
    "Frequency latent means" = function() heatmap_panel("ggm_frequency", "physical"),
    "Frequency latent means" = function() heatmap_panel("ggm_frequency", "psychological"),
    "Severity latent means" = function() heatmap_panel("ggm_severity", "physical"),
    "Severity latent means" = function() heatmap_panel("ggm_severity", "psychological"),
    "Distress latent means" = function() heatmap_panel("ggm_distress", "physical"),
    "Distress latent means" = function() heatmap_panel("ggm_distress", "psychological")))
  primary_boot <- "05_tables/bootstrap_primary_summaries.csv"
  ggm_boot <- "05_tables/bootstrap_ggm_summaries.csv"
  if (file.exists(ggm_boot)) {
    draws <- read.csv(ggm_boot)
    if (file.exists(primary_boot)) {
      ising <- read.csv(primary_boot)
      draws <- rbind(draws, ising[ising$configuration == "ising_occurrence", ])
    }
    moment_path <- "05_tables/bootstrap_tilt_sensitivity_summaries.csv"
    stability_labels <- c(ising_occurrence = "Ising\nDirect",
                          ising_tilt_occurrence = "Ising\nMoment",
                          ggm_occurrence = "GGM\nOcc.",
                          ggm_frequency = "GGM\nFreq.",
                          ggm_severity = "GGM\nSev.",
                          ggm_distress = "GGM\nDist.")
    if (file.exists(moment_path)) {
      moment <- read.csv(moment_path)
      draws <- rbind(draws, subset(moment, configuration == "ising_tilt_occurrence"))
    }
    stability_panel <- function(source) {
      sub <- draws[draws$endpoint == "bridge" & draws$domain == source &
                   draws$metric == "top3", ]
      top <- names(sort(tapply(sub$estimate, sub$node, max), decreasing = TRUE))
      top <- head(top, 8)
      configs <- intersect(names(stability_labels), unique(sub$configuration))
      values <- matrix(NA_real_, length(top), length(configs),
                       dimnames = list(top, configs))
      values[cbind(match(sub$node, top), match(sub$configuration, configs))[
        sub$node %in% top, , drop = FALSE]] <- sub$estimate[sub$node %in% top]
      plot(c(.7, length(configs) + .3), c(0, 1), type = "n", xaxt = "n",
           xlab = "Pipeline", ylab = "Top-three selection probability")
      axis(1, seq_along(configs), stability_labels[configs], cex.axis = .60)
      for (i in seq_len(nrow(values))) {
        lines(seq_along(configs), values[i, ], type = "b", pch = 19,
              col = adjustcolor(palette[source], alpha.f = if (i <= 3) .8 else .28),
              lwd = if (i <= 3) 1.4 else .65, cex = .58)
        if (i <= 3) {
          j <- which.max(values[i, ])
          text(j, values[i, j], rownames(values)[i],
               pos = if (values[i, j] > .92) 1 else 3, cex = .58)
        }
      }
      counts <- vapply(configs, function(id) min(sub$n_success[sub$configuration == id]), 0)
      mtext(paste("Usable draws", paste(counts, collapse = " / ")),
            line = .05, side = 3, cex = .58)
    }
    draw_figure("figs01_bridge_selection_stability", list(
      "Physical sources" = function() stability_panel("physical"),
      "Psychological sources" = function() stability_panel("psychological")),
      directory = "06_supplement")
  }

}
path <- "05_tables/tab06_study4_simulation.csv"
if (file.exists(path)) {
  sim <- read.csv(path)
  performance <- function(metric, label) {
    par(mar = c(5.8, 4.1, 2.5, 1), mgp = c(2.35, .65, 0))
    t <- sim[sim$metric == metric, , drop = FALSE]
    scenarios <- unique(t$scenario)
    position <- match(t$scenario, scenarios) + ifelse(t$method == "ggm", .13, -.13)
    plot(c(.5, length(scenarios) + .5), c(if (metric == "spearman") -1 else 0, 1),
         type = "n", xaxt = "n", xlab = "", ylab = label)
    labels <- sub("_moderate$", "", scenarios)
    labels <- gsub("_", " ", labels)
    axis(1, seq_along(scenarios), labels, las = 2, cex.axis = .57)
    abline(h = if (metric == "top1") 1 / 8 else 0, lty = 3, col = "#697182")
    segments(position, t$mean - 1.96 * t$monte_carlo_se,
             position, t$mean + 1.96 * t$monte_carlo_se, col = palette[t$method])
    points(position, t$mean, pch = ifelse(t$method == "ggm", 17, 19), col = palette[t$method])
    legend("topright", c("Ising", "GGM"), pch = c(19, 17),
           col = palette[c("ising", "ggm")], bty = "n", cex = .63)
    mtext(sprintf("%d attempted replications per scenario", max(t$planned)),
          side = 3, line = .1, cex = .58)
  }
  panels <- list(
    "Top-one recovery" = function() performance("top1", "Probability"),
    "Priority rank recovery" = function() performance("spearman", "Spearman correlation"))
  calibration <- read.csv("06_supplement/simulation_interval_calibration_summary.csv")
  interval_panel <- function(metrics, labels, reference, ylab) {
    tab <- calibration[calibration$metric %in% metrics, ]
    tab <- tab[order(match(tab$scenario, c("equal_joint_kl", "different_joint_kl"))), ]
    x <- seq_len(nrow(tab))
    plot(x, tab$estimate, xlim = c(.7, 2.3), ylim = c(0, 1), xaxt = "n",
         xlab = "", ylab = ylab, pch = 17, col = palette["ggm"])
    axis(1, x, labels, cex.axis = .73)
    if (length(reference)) abline(h = reference, lty = 3, col = palette["neutral"])
    segments(x, tab$mc_lower, x, tab$mc_upper, col = palette["ggm"])
    mtext(sprintf("%d outer × %d inner resamples", max(tab$outer_B), max(tab$inner_B)),
          side = 3, line = .1, cex = .58)
  }
  panels[["Interval coverage"]] <- function() {
    interval_panel("coverage", c("Null contrast", "Nonzero contrast"), .95, "Coverage")
  }
  panels[["Rejection of zero contrast"]] <- function() {
    interval_panel(c("type_I_error", "power"), c("Type I error", "Power"), NULL, "Rejection rate")
  }
  draw_figure("fig07_monte_carlo_recovery", panels)
}
draw_figure("fig08_model_selection_framework", list(
  "Representation and estimand" = function() concept_panel(
    c("Binary event response", "Ordinal latent response", "Directional intervention"),
    c("Check prevalence and Ising simulation fidelity", "Check sparsity and Gaussian threshold fit", "Use an identified directional study design"),
    palette[c("ising", "ggm", "psychological")]),
  "Robustness and reporting" = function() concept_panel(
    c("Fix the comparison", "Quantify priority uncertainty", "Calibrate interpretation"),
    c("Pair observations across pipelines", "Report rank intervals and selection frequencies", "Distinguish joint and target-domain responses"),
    palette[c("ising", "ggm", "psychological")])))

tilt_path <- "06_supplement/ising_tilt_convergence.csv"
gap_path <- "06_supplement/ising_tilt_bridge_leader_mc_error.csv"
if (file.exists(tilt_path) && file.exists(gap_path)) {
  convergence <- read.csv(tilt_path)
  gaps <- read.csv(gap_path)
  draw_figure("figs02_ising_monte_carlo_precision", list(
    "Ordering over baseline batches" = function() {
      groups <- c(joint = "ising", physical = "physical", psychological = "psychological")
      plot(range(convergence$n_draws), c(.6, 1), type = "n", log = "x", xaxt = "n",
           xlab = "Pooled baseline draws", ylab = "Spearman with full run")
      axis(1, sort(unique(convergence$n_draws)), format(sort(unique(convergence$n_draws)), big.mark = ","),
           cex.axis = .67)
      for (j in seq_along(groups)) {
        t <- convergence[convergence$endpoint == names(groups)[j], ]
        lines(t$n_draws, t$spearman_against_pooled, col = palette[groups[j]],
              type = "b", pch = c(16, 17, 15)[j], lwd = 1.25)
      }
      legend("bottomright", c("Whole network", "Physical sources", "Psychological sources"),
             col = palette[groups], pch = c(16, 17, 15), lty = 1, bty = "n", cex = .66)
    },
    "Monte Carlo precision of bridge leads" = function() {
      lower <- 100 * (gaps$gap - 1.96 * gaps$mc_se)
      upper <- 100 * (gaps$gap + 1.96 * gaps$mc_se)
      plot(range(c(lower, upper, 0)), c(.75, 2.3), type = "n", yaxt = "n",
           xlab = "Gap in target reduction (percentage points)", ylab = "")
      axis(2, 2:1, c("Physical", "Psychological"), cex.axis = .75)
      abline(v = 0, col = "#697182", lty = 3)
      segments(lower, 2:1, upper, 2:1, lwd = 1.6, col = palette[gaps$source_domain])
      points(100 * gaps$gap, 2:1, pch = c(16, 17), col = palette[gaps$source_domain])
      text(100 * gaps$gap, 2:1, paste(gaps$leader, "vs", gaps$runner_up), pos = 3, cex = .62)
    }), directory = "06_supplement")
}

# Use the same snapshot as the decomposition resampling report.
draw_cutpoint_agreement()
