#!/usr/bin/env Rscript
# Figure S3 — Ising Monte Carlo precision (Supplement)
# Locked ising_tilt_*.csv only. Emphasizes computational precision ≠ patient bootstrap.
# No showtext. Does not modify formal library.

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(ggplot2)
  library(scales)
  library(patchwork)
  library(svglite)
})

out_dir <- "/workspace/nira-methods-paper-bot-20261208/work/figures/supplement/figS3_ising_mc_precision"
supp <- "/workspace/codex-nira-methodology-20261201/06_supplement"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
stem <- "figS3_ising_mc_precision"

serif <- "Times New Roman"
sans  <- "Liberation Sans"

col_main  <- "#0F4C5C"
col_bg    <- "#F7F5F2"
col_grid  <- "#E8E4DE"
col_text  <- "#2C2C2C"
col_muted <- "#5A5A5A"
col_joint <- "#0F4C5C"
col_phys  <- "#2A6F7F"
col_psych <- "#C17B5C"

conv <- read_csv(file.path(supp, "ising_tilt_convergence.csv"), show_col_types = FALSE)
gaps <- read_csv(file.path(supp, "ising_tilt_bridge_leader_mc_error.csv"), show_col_types = FALSE)

stopifnot(max(conv$n_draws) == 1e5)
stopifnot(nrow(gaps) == 2)

conv <- conv %>%
  mutate(
    series = recode(endpoint,
                    joint = "Whole network",
                    physical = "Physical sources",
                    psychological = "Psychological sources"),
    series = factor(series, levels = c("Whole network", "Physical sources", "Psychological sources"))
  )

theme_fig <- function(base = 9) {
  theme_minimal(base_family = sans, base_size = base) %+replace%
    theme(
      plot.background = element_rect(fill = col_bg, color = NA),
      panel.background = element_rect(fill = "white", color = NA),
      panel.grid.major = element_line(color = col_grid, linewidth = 0.3),
      panel.grid.minor = element_blank(),
      plot.title = element_text(family = sans, face = "bold", size = base,
                                color = col_main, hjust = 0, margin = margin(b = 3)),
      plot.subtitle = element_text(family = sans, size = base - 2, color = col_muted,
                                   hjust = 0, margin = margin(b = 5)),
      axis.title = element_text(family = sans, size = base - 1, color = col_text),
      axis.text = element_text(family = sans, size = base - 2, color = col_text),
      legend.title = element_text(family = sans, size = base - 2, face = "bold", color = col_text),
      legend.text = element_text(family = sans, size = base - 2, color = col_text),
      plot.margin = margin(6, 8, 4, 6)
    )
}

p_a <- ggplot(conv, aes(x = n_draws, y = spearman_against_pooled,
                        color = series, shape = series, group = series)) +
  geom_vline(xintercept = 1e5, linetype = "dashed", color = "#A0A0A0", linewidth = 0.4) +
  geom_hline(yintercept = 1, linetype = "dotted", color = "#A0A0A0", linewidth = 0.35) +
  geom_line(linewidth = 0.7) +
  geom_point(size = 2.4) +
  scale_x_log10(
    breaks = sort(unique(conv$n_draws)),
    labels = label_comma()
  ) +
  scale_y_continuous(limits = c(0.55, 1.02), breaks = seq(0.6, 1, by = 0.1),
                     expand = c(0, 0)) +
  scale_color_manual(
    values = c("Whole network" = col_joint,
               "Physical sources" = col_phys,
               "Psychological sources" = col_psych),
    name = NULL
  ) +
  scale_shape_manual(
    values = c("Whole network" = 16, "Physical sources" = 17, "Psychological sources" = 15),
    name = NULL
  ) +
  annotate("text", x = 1e5, y = 0.58, label = "100,000-draw\nreference",
           hjust = 1.05, vjust = 0, size = 2.3, family = sans, color = col_muted) +
  labs(
    title = "S3A  Leading-order convergence vs pooled baseline draws",
    subtitle = "Spearman correlation with the 100,000-draw computational reference (same fitted Ising model).",
    x = "Pooled baseline draws (log scale)",
    y = "Spearman with full run"
  ) +
  theme_fig(8.5) +
  theme(legend.position = "bottom")

gap_df <- gaps %>%
  mutate(
    domain_lab = tools::toTitleCase(source_domain),
    domain_lab = factor(domain_lab, levels = c("Physical", "Psychological")),
    gap_pp = 100 * gap,
    lower = 100 * (gap - 1.96 * mc_se),
    upper = 100 * (gap + 1.96 * mc_se),
    pair = paste(leader, "vs", runner_up)
  )

p_b <- ggplot(gap_df, aes(y = domain_lab, color = domain_lab)) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "#A0A0A0", linewidth = 0.4) +
  geom_errorbarh(aes(xmin = lower, xmax = upper), height = 0.18, linewidth = 1.05) +
  geom_point(aes(x = gap_pp, shape = domain_lab), size = 2.8) +
  geom_text(aes(x = gap_pp, label = pair), vjust = -1.1, size = 2.5,
            family = sans, color = col_text, show.legend = FALSE) +
  scale_color_manual(values = c(Physical = col_phys, Psychological = col_psych), guide = "none") +
  scale_shape_manual(values = c(Physical = 16, Psychological = 17), guide = "none") +
  scale_x_continuous(expand = expansion(mult = c(0.12, 0.18))) +
  labs(
    title = "S3B  Monte Carlo precision of leading bridge gaps",
    subtitle = paste(
      "Normal-approximation interval using the MCSE of the leading gap,",
      "conditional on the fitted model. Widths do not reflect patient resampling."
    ),
    x = "Gap in target reduction (percentage points)",
    y = NULL
  ) +
  theme_fig(8.5) +
  theme(
    panel.grid.major.y = element_blank(),
    axis.text.y = element_text(face = "bold", size = 8.5)
  )

fig <- p_a + p_b +
  plot_layout(widths = c(1.15, 1)) +
  plot_annotation(
    title = "Figure S3  Ising Monte Carlo precision",
    subtitle = paste(
      "Computational precision for the fixed-fit Ising moment diagnostic.",
      "Not a participant bootstrap. Reference: 100,000 pooled baseline draws."
    ),
    theme = theme(
      plot.title = element_text(family = serif, face = "bold", size = 11,
                                color = col_main, hjust = 0),
      plot.subtitle = element_text(family = sans, size = 7.2, color = col_muted,
                                   hjust = 0, margin = margin(b = 4)),
      plot.background = element_rect(fill = col_bg, color = NA)
    )
  )

w_in <- 10.0
h_in <- 4.6

cairo_pdf(file.path(out_dir, paste0(stem, ".pdf")), width = w_in, height = h_in)
print(fig)
dev.off()

svglite(file.path(out_dir, paste0(stem, ".svg")), width = w_in, height = h_in)
print(fig)
dev.off()

png(file.path(out_dir, paste0(stem, ".png")), width = w_in, height = h_in,
    units = "in", res = 450, type = "cairo")
print(fig)
dev.off()

write_csv(conv, file.path(out_dir, "plotted_convergence_snapshot.csv"))
write_csv(gap_df, file.path(out_dir, "plotted_bridge_gap_snapshot.csv"))

message("Wrote ", stem, " to ", out_dir)
message("S3B gaps (pp): ", paste(sprintf("%s=%.4f±%.4f", gap_df$domain_lab,
                                          gap_df$gap_pp, 100 * 1.96 * gaps$mc_se),
                                 collapse = "; "))
