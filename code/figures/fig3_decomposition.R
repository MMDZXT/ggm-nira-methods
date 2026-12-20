#!/usr/bin/env Rscript
# ARABIC RELABEL sibling of figC_decomposition.R (2026-12-08): Figure C/C1–C3 → Figure 3/3A–3C; layout/data unchanged.
# Fig C — Measurement & model decomposition (Study 2)
# Locked tables only. No showtext. Projections ≠ causal / treatment effects.
# In-figure path/disclaimer footnotes omitted (see LEGEND.md).

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(readr)
  library(ggplot2)
  library(scales)
  library(patchwork)
  library(svglite)
})

out_dir <- "/workspace/nira-methods-paper-bot-20261208/work/figures/figC_decomposition"
tab_dir <- "/workspace/codex-nira-methodology-20261201/05_tables"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
stem <- "fig3_decomposition_arabic1to5"

serif <- "Times New Roman"
sans  <- "Liberation Sans"

col_main  <- "#0F4C5C"
col_ising <- "#2A6F7F"
col_ggm   <- "#8B5E4B"
col_bg    <- "#F7F5F2"
col_grid  <- "#E8E4DE"
col_text  <- "#2C2C2C"
col_muted <- "#5A5A5A"
col_accent <- "#C17B5C"
col_same_data  <- "#0F4C5C"
col_same_model <- "#2A6F7F"
col_both       <- "#8B5E4B"
col_cut        <- "#5B8A8A"

theme_fig <- function(base = 9) {
  theme_minimal(base_family = sans, base_size = base) %+replace%
    theme(
      plot.background = element_rect(fill = col_bg, color = NA),
      panel.background = element_rect(fill = "white", color = NA),
      panel.grid.major = element_line(color = col_grid, linewidth = 0.3),
      panel.grid.minor = element_blank(),
      plot.title = element_text(family = serif, face = "bold", size = base + 1.2,
                                color = col_main, hjust = 0, margin = margin(b = 3)),
      plot.subtitle = element_text(family = sans, size = base - 1.5, color = col_muted,
                                   hjust = 0, margin = margin(b = 5)),
      axis.title = element_text(family = sans, size = base - 1, color = col_text),
      axis.text = element_text(family = sans, size = base - 2, color = col_text),
      legend.title = element_text(family = sans, size = base - 2, face = "bold", color = col_text),
      legend.text = element_text(family = sans, size = base - 2, color = col_text),
      strip.text = element_text(family = sans, face = "bold", size = base - 1.5, color = col_main),
      strip.background = element_rect(fill = "#E8F0F2", color = NA),
      plot.margin = margin(5, 8, 4, 6)
    )
}

agree <- read_csv(file.path(tab_dir, "bootstrap_decomposition_agreement.csv"), show_col_types = FALSE)
pt    <- read_csv(file.path(tab_dir, "tab04_study2_rank_agreement.csv"), show_col_types = FALSE)

# ---- Helper: pull one contrast ----
pull_one <- function(a, b, metric) {
  row <- agree %>% filter(endpoint == "joint", domain == "all", a == !!a, b == !!b, metric == !!metric)
  if (nrow(row) == 0) {
    row <- agree %>% filter(endpoint == "joint", domain == "all", a == !!b, b == !!a, metric == !!metric)
  }
  prow <- pt %>% filter(a == !!a, b == !!b)
  if (nrow(prow) == 0) prow <- pt %>% filter(a == !!b, b == !!a)
  pt_val <- if (metric == "spearman") prow$spearman[1] else if (metric == "jaccard5") prow$jaccard5[1] else NA_real_
  tibble(
    a = a, b = b, metric = metric,
    median = row$median[1], lower = row$lower[1], upper = row$upper[1],
    n = row$n_success[1], point = pt_val
  )
}

# ===================== C1: contrast-type forest =====================
c1_defs <- tribble(
  ~a, ~b, ~contrast_type, ~label,
  # same-data (same representation, different model family)
  "ising_occurrence", "ggm_occurrence", "Same data\n(cross-model)", "Occ: Ising vs GGM",
  "ising_frequency_ge2", "ggm_frequency_ge2", "Same data\n(cross-model)", "Freq ≥2: Ising vs GGM",
  "ising_frequency_ge3", "ggm_frequency_ge3", "Same data\n(cross-model)", "Freq ≥3: Ising vs GGM",
  "ising_severity_ge2", "ggm_severity_ge2", "Same data\n(cross-model)", "Sev ≥2: Ising vs GGM",
  "ising_severity_ge3", "ggm_severity_ge3", "Same data\n(cross-model)", "Sev ≥3: Ising vs GGM",
  "ising_distress_ge2", "ggm_distress_ge2", "Same data\n(cross-model)", "Dist ≥2: Ising vs GGM",
  "ising_distress_ge3", "ggm_distress_ge3", "Same data\n(cross-model)", "Dist ≥3: Ising vs GGM",
  # same-model / representation (GGM family)
  "ggm_occurrence", "ggm_frequency", "Same model\n(representation)", "GGM: Occ vs Freq",
  "ggm_occurrence", "ggm_severity", "Same model\n(representation)", "GGM: Occ vs Sev",
  "ggm_occurrence", "ggm_distress", "Same model\n(representation)", "GGM: Occ vs Dist",
  "ggm_frequency", "ggm_severity", "Same model\n(representation)", "GGM: Freq vs Sev",
  "ggm_frequency", "ggm_distress", "Same model\n(representation)", "GGM: Freq vs Dist",
  "ggm_severity", "ggm_distress", "Same model\n(representation)", "GGM: Sev vs Dist",
  "ising_occurrence", "ising_frequency_ge2", "Same model\n(representation)", "Ising: Occ vs Freq≥2",
  "ising_occurrence", "ising_distress_ge2", "Same model\n(representation)", "Ising: Occ vs Dist≥2",
  # both vary (combined)
  "ising_occurrence", "ggm_frequency", "Both vary", "Occ Ising vs Freq GGM",
  "ising_occurrence", "ggm_severity", "Both vary", "Occ Ising vs Sev GGM",
  "ising_occurrence", "ggm_distress", "Both vary", "Occ Ising vs Dist GGM"
)

c1_rows <- bind_rows(lapply(seq_len(nrow(c1_defs)), function(i) {
  d <- c1_defs[i, ]
  bind_rows(
    pull_one(d$a, d$b, "spearman") %>% mutate(contrast_type = d$contrast_type, label = d$label),
    pull_one(d$a, d$b, "jaccard5") %>% mutate(contrast_type = d$contrast_type, label = d$label)
  )
})) %>%
  mutate(
    contrast_type = factor(contrast_type, levels = c(
      "Same data\n(cross-model)", "Same model\n(representation)", "Both vary"
    )),
    metric_lab = recode(metric, spearman = "Spearman ρ", jaccard5 = "Top-5 Jaccard"),
    metric_lab = factor(metric_lab, levels = c("Spearman ρ", "Top-5 Jaccard"))
  )

# order labels within each facet by median spearman of that contrast
ord <- c1_rows %>%
  filter(metric == "spearman") %>%
  arrange(contrast_type, median) %>%
  mutate(label = factor(label, levels = unique(label)))
c1_rows <- c1_rows %>%
  mutate(label = factor(label, levels = levels(ord$label)))

p_c1 <- ggplot(c1_rows, aes(x = median, y = label, color = contrast_type)) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "#A0A0A0", linewidth = 0.35) +
  geom_errorbar(aes(xmin = lower, xmax = upper), width = 0.22, linewidth = 0.55, orientation = "y") +
  geom_point(size = 2.2) +
  geom_point(aes(x = point), shape = 124, size = 3.2, color = col_accent, show.legend = FALSE) +
  facet_grid(contrast_type ~ metric_lab, scales = "free_y", space = "free_y") +
  scale_color_manual(
    values = c(
      "Same data\n(cross-model)" = col_same_data,
      "Same model\n(representation)" = col_same_model,
      "Both vary" = col_both
    ),
    guide = "none"
  ) +
  scale_x_continuous(breaks = pretty_breaks(5)) +
  labs(
    title = "3A  Rank agreement by contrast type",
    subtitle = "Dot = bootstrap median (N = 250); bar = empirical 95% percentile range; rust tick = point estimate",
    x = NULL, y = NULL
  ) +
  theme_fig(8.5) +
  theme(
    strip.text.y = element_text(angle = 0, hjust = 0, size = 7.5),
    axis.text.y = element_text(size = 7)
  )

# ===================== C2: cutpoint ≥2 vs ≥3 within-draw =====================
# Within-family cutpoint drift (ge2 vs ge3) + cross-model change from RESULTS
c2_within <- tribble(
  ~family, ~attribute, ~a, ~b
  , "GGM", "Frequency", "ggm_frequency_ge2", "ggm_frequency_ge3"
  , "GGM", "Severity",  "ggm_severity_ge2",  "ggm_severity_ge3"
  , "GGM", "Distress",  "ggm_distress_ge2",  "ggm_distress_ge3"
  , "Ising", "Frequency", "ising_frequency_ge2", "ising_frequency_ge3"
  , "Ising", "Severity",  "ising_severity_ge2",  "ising_severity_ge3"
  , "Ising", "Distress",  "ising_distress_ge2",  "ising_distress_ge3"
)

c2_agree <- bind_rows(lapply(seq_len(nrow(c2_within)), function(i) {
  d <- c2_within[i, ]
  bind_rows(
    pull_one(d$a, d$b, "spearman") %>% mutate(family = d$family, attribute = d$attribute),
    pull_one(d$a, d$b, "jaccard5") %>% mutate(family = d$family, attribute = d$attribute)
  )
})) %>%
  mutate(
    metric_lab = factor(recode(metric, spearman = "Spearman ρ (ge2 ↔ ge3)", jaccard5 = "Top-5 Jaccard (ge2 ↔ ge3)"),
                        levels = c("Spearman ρ (ge2 ↔ ge3)", "Top-5 Jaccard (ge2 ↔ ge3)")),
    attribute = factor(attribute, levels = c("Frequency", "Severity", "Distress")),
    family = factor(family, levels = c("GGM", "Ising"))
  )

# Cross-model Δ Spearman / Jaccard from ≥2 → ≥3 (RESULTS locked text)
c2_delta <- tribble(
  ~attribute, ~metric, ~median, ~lower, ~upper,
  "Frequency", "Δ Spearman (cross-model)", 0.089, -0.222, 0.412,
  "Severity",  "Δ Spearman (cross-model)", 0.057, -0.379, 0.425,
  "Distress",  "Δ Spearman (cross-model)", 0.077, -0.247, 0.377,
  "Frequency", "Δ Top-5 Jaccard (cross-model)", 0.000, -0.111, 0.111,
  "Severity",  "Δ Top-5 Jaccard (cross-model)", 0.000, -0.111, 0.111,
  "Distress",  "Δ Top-5 Jaccard (cross-model)", 0.000, -0.111, 0.111
) %>%
  mutate(
    attribute = factor(attribute, levels = c("Frequency", "Severity", "Distress")),
    metric = factor(metric, levels = c("Δ Spearman (cross-model)", "Δ Top-5 Jaccard (cross-model)"))
  )

p_c2a <- ggplot(c2_agree, aes(x = median, y = attribute, color = family)) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "#A0A0A0", linewidth = 0.35) +
  geom_errorbar(aes(xmin = lower, xmax = upper), width = 0.18, linewidth = 0.55,
                position = position_dodge(width = 0.45), orientation = "y") +
  geom_point(aes(x = point), shape = 124, size = 3.0, color = col_accent,
             position = position_dodge(width = 0.45), show.legend = FALSE) +
  geom_point(size = 2.3, position = position_dodge(width = 0.45)) +
  facet_wrap(~ metric_lab, nrow = 1, scales = "free_x") +
  scale_color_manual(values = c(GGM = col_ggm, Ising = col_ising), name = NULL) +
  labs(
    title = "3B  Cutpoint drift (≥2 vs ≥3)",
    subtitle = "Within-family agreement of the two cutpoints (250 paired draws)",
    x = NULL, y = NULL
  ) +
  theme_fig(8.5) +
  theme(legend.position = "top", legend.margin = margin(0, 0, -4, 0))

p_c2b <- ggplot(c2_delta, aes(x = median, y = attribute)) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "#A0A0A0", linewidth = 0.35) +
  geom_errorbar(aes(xmin = lower, xmax = upper), width = 0.18, linewidth = 0.55,
                color = col_cut, orientation = "y") +
  geom_point(size = 2.4, color = col_cut) +
  facet_wrap(~ metric, nrow = 1, scales = "free_x") +
  labs(
    title = NULL,
    subtitle = "Within-draw change in cross-model agreement from ≥2 → ≥3 (ranges span 0)",
    x = NULL, y = NULL
  ) +
  theme_fig(8.5)

p_c2 <- p_c2a / p_c2b + plot_layout(heights = c(1.15, 0.85))

# ===================== C3: PD repair sidebar =====================
pd <- tribble(
  ~pipeline, ~group, ~repair, ~attempted,
  "ggm_frequency", "Ordinal", 167, 250,
  "ggm_severity",  "Ordinal", 167, 250,
  "ggm_distress",  "Ordinal", 182, 250,
  "ggm_occurrence","Occurrence", 248, 250,
  "ggm_frequency_ge2", "Cutpoint ≥2", 250, 250,
  "ggm_severity_ge2",  "Cutpoint ≥2", 250, 250,
  "ggm_distress_ge2",  "Cutpoint ≥2", 250, 250,
  "ggm_frequency_ge3", "Cutpoint ≥3", 250, 250,
  "ggm_severity_ge3",  "Cutpoint ≥3", 250, 250,
  "ggm_distress_ge3",  "Cutpoint ≥3", 250, 250
) %>%
  mutate(
    rate = repair / attempted,
    short = recode(pipeline,
      ggm_frequency = "Freq", ggm_severity = "Sev", ggm_distress = "Dist",
      ggm_occurrence = "Occ",
      ggm_frequency_ge2 = "Freq≥2", ggm_severity_ge2 = "Sev≥2", ggm_distress_ge2 = "Dist≥2",
      ggm_frequency_ge3 = "Freq≥3", ggm_severity_ge3 = "Sev≥3", ggm_distress_ge3 = "Dist≥3"
    ),
    group = factor(group, levels = c("Ordinal", "Occurrence", "Cutpoint ≥2", "Cutpoint ≥3")),
    short = factor(short, levels = c("Freq", "Sev", "Dist", "Occ",
                                     "Freq≥2", "Sev≥2", "Dist≥2",
                                     "Freq≥3", "Sev≥3", "Dist≥3"))
  )

p_c3 <- ggplot(pd, aes(x = short, y = rate, fill = group)) +
  geom_col(width = 0.72, color = NA) +
  geom_text(aes(label = sprintf("%d/%d", repair, attempted)),
            vjust = -0.35, size = 2.2, family = sans, color = col_text) +
  scale_y_continuous(labels = percent_format(accuracy = 1), limits = c(0, 1.18),
                     expand = c(0, 0)) +
  scale_fill_manual(
    values = c(
      "Ordinal" = col_ggm,
      "Occurrence" = col_main,
      "Cutpoint ≥2" = "#5B8A8A",
      "Cutpoint ≥3" = "#3D6B75"
    ),
    name = NULL
  ) +
  labs(
    title = "3C  Positive-definite repair (thresholded GGM inputs)",
    subtitle = "1500/1500 cutpoint GGM evaluations required PD repair of the latent association",
    x = NULL, y = "PD repair rate"
  ) +
  theme_fig(8.5) +
  theme(
    legend.position = "top",
    legend.margin = margin(0, 0, -4, 0),
    axis.text.x = element_text(size = 7, angle = 35, hjust = 1)
  )

# ===================== Compose =====================
# Flatten right column: C2a / C2b / C3
right <- p_c2a / p_c2b / p_c3 + plot_layout(heights = c(1.2, 0.9, 1.0))
fig <- (p_c1 | right) +
  plot_layout(widths = c(1.15, 1)) +
  plot_annotation(
    title = "Figure 3. Measurement and model decomposition",
    subtitle = "Study 2 · formal decomposition grid, N = 250 paired draws",
    theme = theme(
      plot.background = element_rect(fill = col_bg, color = NA),
      plot.title = element_text(family = serif, face = "bold", size = 13, color = col_main,
                                margin = margin(b = 2)),
      plot.subtitle = element_text(family = sans, size = 9, color = col_muted,
                                   margin = margin(b = 6))
    )
  )

W <- 13.2; H <- 9.4

cairo_pdf(file.path(out_dir, paste0(stem, ".pdf")), width = W, height = H)
print(fig); invisible(dev.off())

svglite::svglite(file.path(out_dir, paste0(stem, ".svg")), width = W, height = H,
                 fix_text_size = FALSE)
print(fig); invisible(dev.off())

png(file.path(out_dir, paste0(stem, ".png")), width = W, height = H, units = "in",
    res = 450, type = "cairo")
print(fig); invisible(dev.off())

# snapshot plotted C1 values
write_csv(c1_rows, file.path(out_dir, "plotted_3a_agreement_arabic1to5.csv"))
write_csv(c2_agree, file.path(out_dir, "plotted_3b_cutpoint_within_arabic1to5.csv"))
write_csv(c2_delta, file.path(out_dir, "plotted_3b_cutpoint_delta_arabic1to5.csv"))
write_csv(pd, file.path(out_dir, "plotted_3c_pd_repair_arabic1to5.csv"))

message("Fig 3 arabic1to5 OK: ", out_dir)
