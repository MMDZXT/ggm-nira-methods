#!/usr/bin/env Rscript
# ARABIC RELABEL sibling of figD_bridges_v2.R (2026-12-08): Figure D/D1–D3 → Figure 4/4A–4C; layout/data unchanged.
# Fig D — Bidirectional bridges (Study 3) — v2
# v2 changes: D3 x-axis 0/50/100% + facet padding + panel.spacing.x 20 pt (fix 100%|0% collision);
# D1 leader labels lifted above open circles; D2/all strip padding increased; legend keys = filled circle/triangle.
# Locked tables only. No showtext. Projections ≠ causal / treatment effects.

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(readr)
  library(ggplot2)
  library(scales)
  library(patchwork)
  library(svglite)
})

out_dir <- "/workspace/nira-methods-paper-bot-20261208/work/figures/figD_bridges"
tab_dir <- "/workspace/codex-nira-methodology-20261201/05_tables"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
stem <- "fig4_bridges_arabic1to5"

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
col_phys  <- "#2A6F7F"
col_psych <- "#C17B5C"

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
      strip.text = element_text(family = sans, face = "bold", size = base - 1.5, color = col_main,
                                margin = margin(3.5, 4, 3.5, 4)),
      strip.background = element_rect(fill = "#E8F0F2", color = NA),
      strip.clip = "off",
      plot.margin = margin(5, 8, 4, 6)
    )
}

eng_map <- c(
  Con = "Constipation", Nau = "Nausea", Vom = "Vomit", Dia = "Diarrhea",
  Dec = "Dec. appetite", Mus = "Muscle cramp", Leg = "Leg swelling",
  Sho = "Shortness of breath", Diz = "Dizziness", Rlg = "Restless leg",
  Foo = "Foot numbness", Fat = "Fatigue", Cou = "Cough", Dry = "Dry mouth",
  Bon = "Bone/joint pain", Che = "Chest pain", Hea = "Headache", Mya = "Myalgia",
  Dif = "Diff. concentrating", Dsk = "Dry skin", Itc = "Itching", Wor = "Worry",
  Ten = "Tension", DFA = "Diff. falling asleep", Eaw = "Easy waking",
  Irr = "Irritability", Sad = "Sadness", Anx = "Anxiety", Lib = "Dec. libido",
  Pho = "Dysphoria (sexual)"
)

t5 <- read_csv(file.path(tab_dir, "tab05_study3_bridge_priorities.csv"), show_col_types = FALSE)
t9 <- read_csv(file.path(tab_dir, "tab09_bridge_priority_effects.csv"), show_col_types = FALSE)

cfg_lab <- c(
  ising_occurrence = "Ising Occ",
  ggm_occurrence = "GGM Occ",
  ggm_frequency = "GGM Freq",
  ggm_severity = "GGM Sev",
  ggm_distress = "GGM Dist"
)
cfg_levels <- c("Ising Occ", "GGM Occ", "GGM Freq", "GGM Sev", "GGM Dist")

# ===================== D1: bump / slope ranks =====================
d1 <- t5 %>%
  filter(configuration %in% names(cfg_lab)) %>%
  mutate(
    pipeline = factor(cfg_lab[configuration], levels = cfg_levels),
    direction = ifelse(source_domain == "psychological",
                       "Psychological → Physical",
                       "Physical → Psychological"),
    eng = unname(eng_map[node]),
    family = ifelse(grepl("^ising", configuration), "Ising", "GGM")
  )

# Highlight Top-3 in each pipeline×direction; keep all for lines of highlighted nodes
top_nodes <- d1 %>% filter(rank <= 3) %>% distinct(direction, node)
d1_lines <- d1 %>% semi_join(top_nodes, by = c("direction", "node"))
d1_pts <- d1 %>% filter(rank <= 5)

# Label leaders at GGM Dist and Ising ends
leaders <- d1 %>% filter(rank == 1)

p_d1 <- ggplot(d1_lines, aes(x = pipeline, y = rank, group = node, color = family)) +
  geom_line(linewidth = 0.55, alpha = 0.55) +
  geom_point(data = d1_pts, aes(shape = family), size = 2.0, alpha = 0.9) +
  geom_point(data = leaders, size = 3.1, shape = 21, fill = "white", stroke = 1.1) +
  geom_text(
    data = leaders %>% filter(pipeline %in% c("Ising Occ", "GGM Dist", "GGM Freq")),
    aes(label = eng),
    size = 2.6, family = sans, fontface = "bold",
    vjust = 0, nudge_y = 0.62, show.legend = FALSE, check_overlap = TRUE
  ) +
  scale_y_reverse(breaks = 1:8, limits = c(12.5, -0.35), expand = c(0, 0)) +
  scale_color_manual(values = c(Ising = col_ising, GGM = col_ggm), name = NULL) +
  scale_shape_manual(values = c(Ising = 16, GGM = 17), name = NULL) +
  facet_wrap(~ direction, nrow = 1) +
  labs(
    title = "4A  Source-node priority ranks across pipelines",
    subtitle = "Lines track nodes that are Top-3 in any pipeline; open circles = point-estimate leaders",
    x = NULL, y = "Rank (1 = highest priority)"
  ) +
  theme_fig(8.5) +
  theme(
    axis.text.x = element_text(size = 7, angle = 25, hjust = 1),
    legend.position = "top",
    legend.margin = margin(0, 0, -4, 0)
  ) +
  guides(
    color = guide_legend(override.aes = list(shape = c(17, 16), linetype = c(0, 0), size = 2.6)),
    shape = "none"
  )

# ===================== D2: cross-domain response heatmap (selected) =====================
# Psych sources → all physical targets: use target_mean_change from tab05? 
# tab05 has aggregate target_mean_change per source, not full matrix.
# Full source×target matrix may be in older figures data — use native_priority + target change
# as a compact "leading sources" heatmap: pipelines × source nodes for each direction.

d2_psych <- d1 %>%
  filter(source_domain == "psychological") %>%
  mutate(value = native_priority,
         panel = "Psych → Phys (native priority)")

# For physical sources, keep Top-8 by mean rank across GGM ordinal + show Ising
phys_keep <- d1 %>%
  filter(source_domain == "physical", grepl("^ggm_(frequency|severity|distress)$", configuration)) %>%
  group_by(node) %>%
  summarise(mean_rank = mean(rank), .groups = "drop") %>%
  arrange(mean_rank) %>%
  slice_head(n = 8) %>%
  pull(node)

d2_phys <- d1 %>%
  filter(source_domain == "physical", node %in% phys_keep) %>%
  mutate(value = native_priority,
         panel = "Phys → Psych (native priority; Top-8 by ordinal GGM)")

# Separate scales: Ising bridge effects are tiny — show GGM panels with Ising as separate note strip
d2_ggm_psych <- d2_psych %>% filter(family == "GGM")
d2_ggm_phys  <- d2_phys %>% filter(family == "GGM")

# rank-oriented heatmap fill by rank (lower = darker) for comparable visual across units
d2_all <- bind_rows(
  d2_psych %>% mutate(panel = "Psychological → Physical"),
  d2_phys %>% mutate(panel = "Physical → Psychological")
) %>%
  mutate(
    pipeline = factor(as.character(pipeline), levels = cfg_levels),
    eng = factor(eng, levels = unique(eng[order(rank)]))
  )

# Order nodes by GGM Freq rank within each panel
ord_psych <- d1 %>% filter(configuration == "ggm_frequency", source_domain == "psychological") %>%
  arrange(rank) %>% pull(eng) %>% unique()
ord_phys <- d1 %>% filter(configuration == "ggm_frequency", source_domain == "physical", node %in% phys_keep) %>%
  arrange(rank) %>% pull(eng) %>% unique()

d2_plot <- bind_rows(
  d2_psych %>% mutate(eng = factor(eng, levels = rev(ord_psych)),
                      panel = "Psychological → Physical"),
  d2_phys %>% mutate(eng = factor(eng, levels = rev(ord_phys)),
                     panel = "Physical → Psychological")
)

p_d2 <- ggplot(d2_plot, aes(x = pipeline, y = eng, fill = rank)) +
  geom_tile(color = "white", linewidth = 0.4) +
  geom_text(aes(label = rank, color = rank <= 2), size = 2.3, family = sans, fontface = "bold",
            show.legend = FALSE) +
  scale_color_manual(values = c("TRUE" = "white", "FALSE" = col_text), guide = "none") +
  scale_fill_gradient(
    name = "Rank",
    low = col_main, high = "#DCE8EB",   # rank 1 (low) = darkest
    breaks = c(1, 3, 5, 8, 12, 20)
  ) +
  facet_wrap(~ panel, nrow = 1, scales = "free_y") +
  labs(
    title = "4B  Cross-domain source ranks by pipeline",
    subtitle = "Cell = point rank (1 = leading source). Units differ by family — see LEGEND",
    x = NULL, y = NULL
  ) +
  theme_fig(8.5) +
  theme(
    axis.text.x = element_text(size = 7, angle = 25, hjust = 1),
    axis.text.y = element_text(size = 7),
    legend.position = "right"
  )

# ===================== D3: Top-3 selection frequency =====================
# Use tab09 selection_probability_top3 / top1 for available configs
d3 <- t9 %>%
  mutate(
    pipeline = factor(cfg_lab[configuration], levels = cfg_levels),
    direction = ifelse(source_domain == "psychological",
                       "Psychological → Physical",
                       "Physical → Psychological"),
    eng = unname(eng_map[node]),
    family = ifelse(grepl("^ising", configuration), "Ising", "GGM")
  ) %>%
  filter(!is.na(pipeline), point_rank <= 5)

# Tension / leading annotation
p_d3 <- ggplot(d3, aes(x = selection_probability_top3, y = reorder(eng, selection_probability_top3),
                       color = family)) +
  geom_segment(aes(x = 0, xend = selection_probability_top3,
                   y = reorder(eng, selection_probability_top3),
                   yend = reorder(eng, selection_probability_top3)),
               linewidth = 0.55, alpha = 0.55) +
  geom_point(aes(size = selection_probability_top1), alpha = 0.9) +
  facet_grid(direction ~ pipeline, scales = "free_y", space = "free_y") +
  scale_color_manual(values = c(Ising = col_ising, GGM = col_ggm), guide = "none") +
  scale_size_continuous(name = "Top-1 rate", range = c(1.4, 4.2), labels = percent_format(accuracy = 1)) +
  # v2: only 0/50/100% ticks + padding inside each facet + wider gaps between
  # pipeline columns, so a column's 100% no longer collides with the next 0%.
  scale_x_continuous(breaks = c(0, 0.5, 1), labels = percent_format(accuracy = 1),
                     limits = c(0, 1),
                     expand = expansion(mult = c(0.07, 0.09))) +
  labs(
    title = "4C  Top-3 (and Top-1) selection frequency",
    subtitle = "Bootstrap draws from tab09 (Ising / GGM ordinal: 1,000; point Top-5 nodes shown)",
    x = "Top-3 selection frequency", y = NULL
  ) +
  theme_fig(8) +
  theme(
    axis.text.y = element_text(size = 8),
    axis.text.x = element_text(size = 8),
    axis.title.x = element_text(size = 8.5),
    strip.text = element_text(size = 8, margin = margin(3.5, 4, 3.5, 4)),
    strip.text.y.right = element_text(size = 8, angle = -90, margin = margin(4, 4, 4, 4)),
    panel.spacing.x = unit(20, "pt"),
    legend.position = "top",
    legend.margin = margin(0, 0, -4, 0)
  )

# ===================== Compose =====================
fig <- (p_d1 / p_d2 / p_d3) +
  plot_layout(heights = c(1.05, 1.0, 1.25)) +
  plot_annotation(
    title = "Figure 4. Bidirectional bridge priorities",
    subtitle = "Study 3 · point ranks + bootstrap selection (not clinical prescriptions)",
    theme = theme(
      plot.background = element_rect(fill = col_bg, color = NA),
      plot.title = element_text(family = serif, face = "bold", size = 13, color = col_main,
                                margin = margin(b = 2)),
      plot.subtitle = element_text(family = sans, size = 9, color = col_muted,
                                   margin = margin(b = 6))
    )
  )

W <- 12.8; H <- 11.2

cairo_pdf(file.path(out_dir, paste0(stem, ".pdf")), width = W, height = H)
print(fig); invisible(dev.off())

svglite::svglite(file.path(out_dir, paste0(stem, ".svg")), width = W, height = H,
                 fix_text_size = FALSE)
print(fig); invisible(dev.off())

png(file.path(out_dir, paste0(stem, ".png")), width = W, height = H, units = "in",
    res = 450, type = "cairo")
print(fig); invisible(dev.off())

write_csv(d1, file.path(out_dir, "plotted_4a_ranks_arabic1to5.csv"))
write_csv(d2_plot, file.path(out_dir, "plotted_4b_rank_tiles_arabic1to5.csv"))
write_csv(d3, file.path(out_dir, "plotted_4c_selection_arabic1to5.csv"))

message("Fig 4 arabic1to5 OK: ", out_dir)
