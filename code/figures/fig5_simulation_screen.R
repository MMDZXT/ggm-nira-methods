#!/usr/bin/env Rscript
# ARABIC RELABEL sibling of figE_simulation_screen_v2.R (2026-12-08): Figure E/E1–E3 → Figure 5/5A–5C; layout/data unchanged.
# Fig E — Simulation recovery & candidate screen (Study 4 + synthesis) — v2
# v2 (2026-12-08): E2 labels moved clear of error bars + larger; E3 compact 3-card row +
# arrow-connected 5-step model-choice strip. E1 data/logic unchanged. v1 outputs untouched.
# Locked tables only. No showtext. Projections ≠ causal / treatment effects.

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(readr)
  library(ggplot2)
  library(scales)
  library(patchwork)
  library(svglite)
  library(grid)
})

out_dir <- "/workspace/nira-methods-paper-bot-20261208/work/figures/figE_simulation_screen"
tab_dir <- "/workspace/codex-nira-methodology-20261201/05_tables"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
stem <- "fig5_simulation_screen_arabic1to5"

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
col_warn  <- "#F3E6DC"
col_ok    <- "#E8F0F2"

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

t6 <- read_csv(file.path(tab_dir, "tab06_study4_simulation.csv"), show_col_types = FALSE)
t7 <- read_csv(file.path(tab_dir, "tab07_candidate_classification.csv"), show_col_types = FALSE)

# ===================== E1: Top-1 recovery =====================
e1_defs <- tribble(
  ~scenario, ~generator, ~N, ~panel,
  "ising_1200_moderate",  "Ising generator",  1200, "Matched & cross-fit (projection)",
  "ising_400_moderate",   "Ising generator",   400, "Matched & cross-fit (projection)",
  "latent_1200_moderate", "Latent Gaussian",  1200, "Matched & cross-fit (projection)",
  "latent_400_moderate",  "Latent Gaussian",   400, "Matched & cross-fit (projection)",
  "dynamic_1200_moderate","Dynamic transport",1200, "Dynamic intervention ordering",
  "hurdle_1200_moderate", "Latent + hurdle .30",1200, "Zero-hurdle stress",
  "hurdle_1200_high",     "Latent + hurdle .65",1200, "Zero-hurdle stress"
)

e1 <- t6 %>%
  filter(metric == "top1", scenario %in% e1_defs$scenario) %>%
  left_join(e1_defs, by = "scenario") %>%
  mutate(
    method_lab = recode(method, ising = "Ising fit", ggm = "GGM fit"),
    method_lab = factor(method_lab, levels = c("Ising fit", "GGM fit")),
    N_lab = paste0("N = ", format(N, big.mark = ",")),
    matched = case_when(
      generator == "Ising generator" & method == "ising" ~ TRUE,
      generator == "Latent Gaussian" & method == "ggm" ~ TRUE,
      grepl("hurdle", scenario) & method == "ggm" ~ TRUE,
      TRUE ~ FALSE
    ),
    panel = factor(panel, levels = c(
      "Matched & cross-fit (projection)",
      "Dynamic intervention ordering",
      "Zero-hurdle stress"
    )),
    x_lab = paste0(generator, "\n", N_lab)
  )

# Order x within panels
e1 <- e1 %>%
  mutate(x_lab = factor(x_lab, levels = unique(x_lab[order(panel, N, generator)])))

p_e1 <- ggplot(e1, aes(x = x_lab, y = mean, fill = method_lab)) +
  geom_col(position = position_dodge(width = 0.72), width = 0.68, color = NA) +
  geom_errorbar(
    aes(ymin = pmax(0, mean - monte_carlo_se), ymax = pmin(1, mean + monte_carlo_se)),
    position = position_dodge(width = 0.72), width = 0.18, linewidth = 0.4, color = col_text
  ) +
  geom_text(
    aes(label = sprintf("%.2f", mean), y = mean + monte_carlo_se + 0.04),
    position = position_dodge(width = 0.72), size = 2.3, family = sans, color = col_text
  ) +
  facet_wrap(~ panel, nrow = 1, scales = "free_x") +
  scale_fill_manual(values = c("Ising fit" = col_ising, "GGM fit" = col_ggm), name = NULL) +
  scale_y_continuous(limits = c(0, 1.15), breaks = seq(0, 1, 0.25),
                     labels = percent_format(accuracy = 1), expand = c(0, 0)) +
  labs(
    title = "5A  Top-1 recovery (50 screening replications / scenario)",
    subtitle = "Matched Ising 0.66 and matched latent-Gaussian 0.96 at N = 1,200; dynamic ordering recovery is limited",
    x = NULL, y = "Mean Top-1 recovery"
  ) +
  theme_fig(8.5) +
  theme(
    legend.position = "top",
    legend.margin = margin(0, 0, -4, 0),
    axis.text.x = element_text(size = 6.8, lineheight = 0.95)
  )

# Spearman companion for matched N=1200 + dynamic (small inset-style panel)
e1s <- t6 %>%
  filter(metric == "spearman",
         scenario %in% c("ising_1200_moderate", "latent_1200_moderate", "dynamic_1200_moderate")) %>%
  mutate(
    scenario_lab = recode(scenario,
      ising_1200_moderate = "Ising gen.\nN=1,200",
      latent_1200_moderate = "Latent Gauss.\nN=1,200",
      dynamic_1200_moderate = "Dynamic\nN=1,200"
    ),
    method_lab = factor(recode(method, ising = "Ising fit", ggm = "GGM fit"),
                        levels = c("Ising fit", "GGM fit")),
    scenario_lab = factor(scenario_lab, levels = c("Ising gen.\nN=1,200", "Latent Gauss.\nN=1,200", "Dynamic\nN=1,200"))
  )

p_e1s <- ggplot(e1s, aes(x = scenario_lab, y = mean, fill = method_lab)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "#A0A0A0", linewidth = 0.35) +
  geom_col(position = position_dodge(width = 0.7), width = 0.65, color = NA) +
  geom_text(aes(label = sprintf("%.2f", mean),
                y = ifelse(mean >= 0, mean + 0.06, mean - 0.06)),
            position = position_dodge(width = 0.7), size = 2.2, family = sans) +
  scale_fill_manual(values = c("Ising fit" = col_ising, "GGM fit" = col_ggm), guide = "none") +
  scale_y_continuous(limits = c(-0.55, 1.05)) +
  labs(
    title = "Rank Spearman (same scenarios)",
    subtitle = "Defined ranks only (dynamic GGM n_metric = 41)",
    x = NULL, y = "Mean Spearman"
  ) +
  theme_fig(8)

# ===================== E2: Interval calibration (v2) =====================
# RESULTS locked text (100 outer × 60 inner). v2: 4 explicit rows (quantity × contrast),
# separate dodge between point and CI; numeric labels live in a dedicated column to the
# RIGHT of the plotting region (shaded), so no text can touch an error bar or point.
e2 <- tribble(
  ~contrast, ~quantity, ~estimate, ~lower, ~upper,
  "Null joint-KL contrast", "Coverage", 0.910, 0.836, 0.958,
  "Nonzero joint-KL (Δ = 0.625)", "Coverage", 0.900, 0.824, 0.951,
  "Null joint-KL contrast", "Type I error", 0.090, 0.042, 0.164,
  "Nonzero joint-KL (Δ = 0.625)", "Power", 0.980, 0.930, 0.998
) %>%
  mutate(
    row_lab = c(
      "Coverage — null contrast",
      "Coverage — nonzero (Δ = 0.625)",
      "Type I error — null",
      "Power — nonzero (Δ = 0.625)"
    ),
    row_lab = factor(row_lab, levels = rev(row_lab)),
    quantity = factor(quantity, levels = c("Coverage", "Type I error", "Power")),
    num_lab = sprintf("%.1f%%", 100 * estimate),
    ci_lab = sprintf("[%.1f%%, %.1f%%]", 100 * lower, 100 * upper)
  )

q_cols <- c(Coverage = col_main, `Type I error` = col_accent, Power = col_ggm)

# Nominal reference dotted lines (5% for Type I, 95% for coverage/power)
ref <- tibble(
  row_lab = factor(c("Type I error — null", "Coverage — null contrast", "Coverage — nonzero (Δ = 0.625)",
                     "Power — nonzero (Δ = 0.625)"),
                   levels = levels(e2$row_lab)),
  xref = c(0.05, 0.95, 0.95, 0.95)
)
ref_lab <- tibble(x = c(0.05, 0.95), lab = c("nominal 5%", "nominal 95%"))

p_e2 <- ggplot(e2, aes(y = row_lab, color = quantity)) +
  annotate("rect", xmin = 1.045, xmax = 1.50, ymin = -Inf, ymax = Inf, fill = "#EFEBE5", color = NA) +
  annotate("segment", x = 1.045, xend = 1.045, y = -Inf, yend = Inf, color = "#CFC8BE", linewidth = 0.4) +
  geom_segment(data = ref, aes(x = xref, xend = xref, y = as.numeric(row_lab) - 0.42,
                               yend = as.numeric(row_lab) + 0.42),
               linetype = "dotted", linewidth = 0.7, color = "#4A4A4A", inherit.aes = FALSE) +
  geom_text(data = ref_lab, aes(x = x, y = 4.36, label = lab), inherit.aes = FALSE,
            size = 3.5, family = sans, color = "#4A4A4A", vjust = 0.5) +
  geom_errorbar(aes(xmin = lower, xmax = upper), width = 0.30, linewidth = 0.9, orientation = "y") +
  geom_point(aes(x = estimate), size = 4.4) +
  # annotation column: header + values (aligned)
  annotate("text", x = 1.075, y = 4.40, label = "Estimate", hjust = 0, fontface = "bold",
           size = 3.7, family = sans, color = col_main) +
  annotate("text", x = 1.225, y = 4.40, label = "95% MC interval", hjust = 0, fontface = "bold",
           size = 3.7, family = sans, color = col_main) +
  geom_text(aes(x = 1.075, label = num_lab), hjust = 0, fontface = "bold", size = 4.6,
            family = sans, show.legend = FALSE) +
  geom_text(aes(x = 1.225, label = ci_lab), hjust = 0, size = 4.1,
            family = sans, color = col_text, show.legend = FALSE) +
  scale_color_manual(values = q_cols, name = NULL) +
  scale_x_continuous(limits = c(0, 1.50), breaks = seq(0, 1, 0.25),
                     labels = percent_format(accuracy = 1), expand = c(0, 0)) +
  scale_y_discrete(expand = expansion(add = c(0.5, 0.62))) +
  labs(
    title = "5B  Nested Gaussian interval calibration",
    subtitle = "100 outer × 60 inner resamples · bars = exact 95% binomial MC intervals · dotted = nominal 95% / 5%",
    x = NULL, y = NULL
  ) +
  theme_fig(9.5) +
  theme(
    legend.position = "none",
    axis.text.y = element_text(size = 10.5, color = col_text, face = "bold"),
    axis.text.x = element_text(size = 9.5),
    panel.grid.major.y = element_line(color = col_grid, linewidth = 0.3),
    panel.grid.major.x = element_line(color = col_grid, linewidth = 0.3)
  )

# ===================== E3: Compact 3-card result row + 5-step model-choice strip (v2) =====================
e3_flags <- tibble(
  item = c(
    "Cross-model robust candidate\n(Top-5 in both occurrence models\n+ ≥2 ordinal GGMs)",
    "Paired draws with any eligible node\n(joint rule, 1,000 draws)",
    "Highest node-specific\njoint selection frequency"
  ),
  value = c("NONE", "6 / 1,000", "0.2% (Dec. libido)"),
  tone = c("empty", "rare", "rare"),
  y = 3:1
)

cards <- tibble(
  idx = 1:3,
  kicker = c("SHARED ROBUST CANDIDATE", "PAIRED DRAWS WITH ANY ELIGIBLE NODE",
             "HIGHEST NODE-SPECIFIC JOINT SELECTION"),
  value = c("NONE", "6 / 1,000", "0.2%"),
  detail = c("Top-5 in both occurrence models\n+ ≥2 original ordinal GGMs",
             "of 1,000 paired bootstrap draws\n(joint exploratory rule)",
             "Decreased libido"),
  tone = c("empty", "rare", "rare")
) %>%
  mutate(x0 = (idx - 1) / 3 + 0.005, x1 = idx / 3 - 0.005, xc = (x0 + x1) / 2)

card_accent <- ifelse(cards$tone == "empty", col_accent, col_main)
card_val    <- ifelse(cards$tone == "empty", "#8A4F36", col_main)

p_e3_card <- ggplot() +
  geom_rect(data = cards, aes(xmin = x0, xmax = x1, ymin = 0.02, ymax = 0.98, fill = tone),
            color = NA) +
  # top accent bar
  geom_rect(data = cards, aes(xmin = x0, xmax = x1, ymin = 0.945, ymax = 0.98),
            fill = card_accent, color = NA) +
  geom_text(data = cards, aes(x = xc, y = 0.83, label = kicker), hjust = 0.5, vjust = 0.5,
            size = 3.6, family = sans, fontface = "bold", color = card_accent) +
  geom_text(data = cards, aes(x = xc, y = 0.56, label = value), hjust = 0.5, vjust = 0.5,
            size = 11.0, family = serif, fontface = "bold", color = card_val) +
  geom_text(data = cards, aes(x = xc, y = 0.21, label = detail), hjust = 0.5, vjust = 0.5,
            size = 3.9, family = sans, color = col_text) +
  scale_fill_manual(values = c(empty = "#F3DDD3", rare = "#E3EDF0"), guide = "none") +
  coord_cartesian(xlim = c(0, 1), ylim = c(0, 1), clip = "off") +
  labs(
    title = "5C  Cross-model robust candidate screen",
    subtitle = "Exploratory joint rule on observed occurrence + ordinal GGM Top-5 membership",
    x = NULL, y = NULL
  ) +
  theme_void(base_family = sans) +
  theme(
    plot.background = element_rect(fill = col_bg, color = NA),
    plot.title = element_text(family = serif, face = "bold", size = 10.7, color = col_main,
                              margin = margin(b = 3)),
    plot.subtitle = element_text(family = sans, size = 8, color = col_muted, margin = margin(b = 5)),
    plot.margin = margin(5, 8, 2, 6)
  )

# Model-choice: horizontal process strip — 5 filled numbered nodes on a baseline, large text below
cues <- tribble(
  ~step, ~title, ~detail,
  "1", "Binary activation", "Ising: event rates,\nbaseline calibration, MC error",
  "2", "Latent ordinal", "GGM: thresholds,\nPD/conditioning, sparse cells",
  "3", "Same-data contrast", "Establishes pipeline\ndependence (not causation)",
  "4", "Same-family contrast", "Establishes representation\n/ cutpoint dependence",
  "5", "Directional claim", "Needs identified dynamic\nor experimental design"
)
cues <- cues %>%
  mutate(k = as.numeric(step), xc = (k - 0.5) / 5)

# background band + connecting baseline through node centres
band <- tibble(x0 = 0, x1 = 1)
rail <- tibble(xa = cues$xc[1], xb = cues$xc[5])
node_fill <- c("#0F4C5C", "#1F6070", "#2F7484", "#3F8394", col_accent)

p_e3_cues <- ggplot() +
  geom_rect(data = band, aes(xmin = x0, xmax = x1, ymin = 0.02, ymax = 0.98),
            fill = "#EEF3F4", color = NA) +
  geom_segment(data = rail, aes(x = xa, xend = xb, y = 0.80, yend = 0.80),
               color = "#9DB8BF", linewidth = 2.2, lineend = "round") +
  # small forward ticks between nodes
  geom_segment(data = tibble(xm = (cues$xc[-5] + cues$xc[-1]) / 2),
               aes(x = xm - 0.004, xend = xm + 0.006, y = 0.80, yend = 0.80),
               color = col_main, linewidth = 1.0,
               arrow = arrow(length = unit(0.11, "in"), type = "closed")) +
  geom_point(data = cues, aes(x = xc, y = 0.80), shape = 21, size = 13,
             fill = node_fill[cues$k], color = "white", stroke = 1.4) +
  geom_text(data = cues, aes(x = xc, y = 0.80, label = step),
            size = 5.4, family = sans, fontface = "bold", color = "white") +
  geom_text(data = cues, aes(x = xc, y = 0.50, label = title),
            size = 4.8, family = sans, fontface = "bold", color = node_fill[cues$k]) +
  geom_text(data = cues, aes(x = xc, y = 0.22, label = detail),
            size = 3.9, family = sans, color = col_text, lineheight = 1.08) +
  # thin vertical separators between steps
  geom_segment(data = tibble(xs = (1:4) / 5), aes(x = xs, xend = xs, y = 0.10, yend = 0.62),
               color = "#D3DFE2", linewidth = 0.5) +
  coord_cartesian(xlim = c(0, 1), ylim = c(0, 1), clip = "off") +
  labs(title = "Model-choice cues (framework sketch)") +
  theme_void(base_family = sans) +
  theme(
    plot.background = element_rect(fill = col_bg, color = NA),
    plot.title = element_text(family = serif, face = "bold", size = 10.2, color = col_main,
                              margin = margin(b = 3)),
    plot.margin = margin(2, 8, 4, 6)
  )

p_e3 <- p_e3_card / p_e3_cues + plot_layout(heights = c(1.0, 1.0))

# ===================== Compose =====================
top <- (p_e1 | p_e1s) + plot_layout(widths = c(2.15, 1))
fig <- (top / p_e2 / free(p_e3, side = "lr")) +
  plot_layout(heights = c(1.18, 0.90, 1.10)) +
  plot_annotation(
    title = "Figure 5. Simulation recovery and candidate screen",
    subtitle = "Study 4 · 50 reps / scenario; interval calibration 100 × 60; synthesis of joint robust rule",
    theme = theme(
      plot.background = element_rect(fill = col_bg, color = NA),
      plot.title = element_text(family = serif, face = "bold", size = 13, color = col_main,
                                margin = margin(b = 2)),
      plot.subtitle = element_text(family = sans, size = 9, color = col_muted,
                                   margin = margin(b = 6))
    )
  )

W <- 13.0; H <- 10.6

cairo_pdf(file.path(out_dir, paste0(stem, ".pdf")), width = W, height = H)
print(fig); invisible(dev.off())

svglite::svglite(file.path(out_dir, paste0(stem, ".svg")), width = W, height = H,
                 fix_text_size = FALSE)
print(fig); invisible(dev.off())

png(file.path(out_dir, paste0(stem, ".png")), width = W, height = H, units = "in",
    res = 450, type = "cairo")
print(fig); invisible(dev.off())

write_csv(e1, file.path(out_dir, "plotted_5a_top1_arabic1to5.csv"))
write_csv(e1s, file.path(out_dir, "plotted_5a_spearman_arabic1to5.csv"))
write_csv(e2, file.path(out_dir, "plotted_5b_calibration_arabic1to5.csv"))
write_csv(cards, file.path(out_dir, "plotted_5c_screen_arabic1to5.csv"))

message("Fig 5 arabic1to5 OK: ", out_dir)
