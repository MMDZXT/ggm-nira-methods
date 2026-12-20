#!/usr/bin/env Rscript
# ARABIC RELABEL sibling of figB_ising_vs_ggm_v2.R (2026-12-08): Figure B/B1–B5 → Figure 2/2A–2E; layout/data unchanged.
# Fig B v2 — Ising vs GGM primary contrast (Study 1)
# v2 (2026-12-08): in-figure small-print notes removed (moved to LEGEND.md); no showtext (cairo + system fonts → live, editable text).
# Locked tables only. Projections ≠ causal / treatment effects.

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(readr)
  library(ggplot2)
  library(scales)
  library(patchwork)
  library(svglite)
})

out_dir <- "/workspace/nira-methods-paper-bot-20261208/work/figures/figB_ising_vs_ggm"
tab_dir <- "/workspace/codex-nira-methodology-20261201/05_tables"
dict_path <- "/workspace/codex-nira-methodology-20261201/02_data/data_dictionary.csv"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# System fonts via fontconfig (as in Fig A v3); no showtext.
serif <- "Times New Roman"
sans  <- "Liberation Sans"

col_main  <- "#0F4C5C"
col_ising <- "#2A6F7F"
col_ggm   <- "#8B5E4B"
col_bg    <- "#F7F5F2"
col_grid  <- "#E8E4DE"
col_text  <- "#2C2C2C"
col_muted <- "#5A5A5A"
col_phys  <- "#2A6F7F"
col_psych <- "#C17B5C"
col_accent <- "#C17B5C"

theme_fig <- function(base = 9) {
  theme_minimal(base_family = sans, base_size = base) %+replace%
    theme(
      plot.background = element_rect(fill = col_bg, color = NA),
      panel.background = element_rect(fill = "white", color = NA),
      panel.grid.major = element_line(color = col_grid, linewidth = 0.3),
      panel.grid.minor = element_blank(),
      plot.title = element_text(family = serif, face = "bold", size = base + 1.5,
                                color = col_main, hjust = 0, margin = margin(b = 4)),
      plot.subtitle = element_text(family = sans, size = base - 1.5, color = col_muted,
                                   hjust = 0, margin = margin(b = 6)),
      axis.title = element_text(family = sans, size = base - 1, color = col_text),
      axis.text = element_text(family = sans, size = base - 2, color = col_text),
      legend.title = element_text(family = sans, size = base - 2, face = "bold", color = col_text),
      legend.text = element_text(family = sans, size = base - 2, color = col_text),
      strip.text = element_text(family = sans, face = "bold", size = base - 1.5, color = col_main),
      strip.background = element_rect(fill = "#E8F0F2", color = NA),
      plot.margin = margin(6, 8, 4, 6)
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

dict <- read_csv(dict_path, show_col_types = FALSE) %>%
  filter(representation == "occurrence") %>%
  distinct(node, .keep_all = TRUE) %>%
  mutate(eng = unname(eng_map[node]))

tab02 <- read_csv(file.path(tab_dir, "tab02_study1_point_ranks.csv"), show_col_types = FALSE)
tab03 <- read_csv(file.path(tab_dir, "tab03_study2_point_ranks.csv"), show_col_types = FALSE)
agree <- read_csv(file.path(tab_dir, "bootstrap_primary_agreement.csv"), show_col_types = FALSE)
summ  <- read_csv(file.path(tab_dir, "bootstrap_primary_summaries.csv"), show_col_types = FALSE)

ranks_point <- bind_rows(
  tab02 %>%
    filter(configuration %in% c("ising_occurrence", "ggm_frequency", "ggm_severity", "ggm_distress")) %>%
    select(configuration, node, rank, native_priority),
  tab03 %>%
    filter(configuration == "ggm_occurrence") %>%
    select(configuration, node, rank, native_priority)
) %>%
  left_join(dict %>% select(node, domain, eng), by = "node")

# ---- B1 ----
ising_r <- ranks_point %>%
  filter(configuration == "ising_occurrence") %>%
  select(node, domain, eng, ising_rank = rank)

b1 <- ranks_point %>%
  filter(configuration %in% c("ggm_frequency", "ggm_severity", "ggm_distress")) %>%
  select(configuration, node, ggm_rank = rank) %>%
  left_join(ising_r, by = "node") %>%
  mutate(
    panel = factor(
      recode(configuration,
             ggm_frequency = "Frequency GGM",
             ggm_severity = "Severity GGM",
             ggm_distress = "Distress GGM"),
      levels = c("Frequency GGM", "Severity GGM", "Distress GGM")
    ),
    highlight = ising_rank <= 3 | ggm_rank <= 3
  )
top_pts <- b1 %>% filter(highlight)

p_b1 <- ggplot(b1, aes(x = ising_rank, y = ggm_rank)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "#A0A0A0", linewidth = 0.4) +
  geom_point(data = dplyr::filter(b1, !highlight), aes(color = domain, shape = domain),
             size = 1.55, alpha = 0.4) +
  geom_point(data = top_pts, aes(color = domain, shape = domain), size = 2.7, alpha = 0.98) +
  geom_text(data = top_pts, aes(label = eng, color = domain),
            size = 2.05, family = sans, fontface = "bold",
            vjust = -0.9, show.legend = FALSE, check_overlap = TRUE) +
  scale_color_manual(
    values = c(physical = col_phys, psychological = col_psych),
    labels = c(physical = "Physical (circle)", psychological = "Psychological (triangle)"),
    name = NULL
  ) +
  scale_shape_manual(
    values = c(physical = 16, psychological = 17),
    labels = c(physical = "Physical (circle)", psychological = "Psychological (triangle)"),
    name = NULL
  ) +
  scale_x_continuous(breaks = c(1, 10, 20, 30), limits = c(0.5, 30.5), expand = c(0.02, 0)) +
  scale_y_reverse(breaks = c(1, 10, 20, 30), limits = c(30.5, 0.5), expand = c(0.02, 0)) +
  facet_wrap(~panel, nrow = 1) +
  labs(
    title = "2A  Point-rank contrast (occurrence Ising vs ordinal GGM)",
    x = "Occurrence Ising rank (1 = highest)", y = "Ordinal GGM rank (1 = highest)"
  ) +
  theme_fig(8.5) +
  theme(legend.position = "bottom")

# ---- B2 ----
pipe_order <- c("ising_occurrence", "ggm_occurrence", "ggm_frequency", "ggm_severity", "ggm_distress")
pipe_lab <- c(
  ising_occurrence = "Ising\nOcc.",
  ggm_occurrence = "GGM\nOcc.",
  ggm_frequency = "GGM\nFreq.",
  ggm_severity = "GGM\nSev.",
  ggm_distress = "GGM\nDist."
)

point_top5 <- ranks_point %>%
  filter(configuration %in% pipe_order, rank <= 5) %>%
  mutate(in_top5 = 1L)

sel <- summ %>%
  filter(endpoint == "joint", domain == "all", metric == "top5",
         configuration %in% pipe_order) %>%
  select(configuration, node, sel_top5 = estimate)

union_nodes <- bind_rows(
  point_top5 %>% select(node),
  sel %>% filter(sel_top5 >= 0.40) %>% select(node)
) %>% distinct(node) %>% pull(node)

ising_order <- ranks_point %>%
  filter(configuration == "ising_occurrence") %>%
  arrange(rank) %>% pull(node)
node_order <- c(intersect(ising_order, union_nodes), setdiff(union_nodes, ising_order))

heat <- expand_grid(configuration = pipe_order, node = node_order) %>%
  left_join(point_top5 %>% select(configuration, node, point_rank = rank, in_top5),
            by = c("configuration", "node")) %>%
  left_join(sel, by = c("configuration", "node")) %>%
  left_join(dict %>% select(node, domain, eng), by = "node") %>%
  mutate(
    in_top5 = replace_na(in_top5, 0L),
    sel_top5 = replace_na(sel_top5, 0),
    pipe = factor(configuration, levels = pipe_order, labels = unname(pipe_lab[pipe_order])),
    # reverse so Ising leaders appear at top of heatmap
    node_lab = factor(eng, levels = rev(unname(eng_map[node_order]))),
    border_top5 = in_top5 == 1
  )

p_b2 <- ggplot(heat, aes(x = pipe, y = node_lab)) +
  geom_tile(aes(fill = sel_top5), color = "white", linewidth = 0.4) +
  geom_tile(data = dplyr::filter(heat, border_top5),
            fill = NA, color = col_main, linewidth = 0.85) +
  geom_text(data = dplyr::filter(heat, border_top5),
            aes(label = point_rank), size = 2.2, family = sans,
            fontface = "bold", color = "white") +
  scale_fill_gradient(
    low = "#F4F1EC", high = col_main, limits = c(0, 1),
    name = "Bootstrap\nTop-5 rate",
    labels = percent_format(accuracy = 1)
  ) +
  labs(
    title = "2B  Top-5 membership × bootstrap selection (primary 1,000)",
    subtitle = "Fill = Top-5 selection probability; outlined cells = full-sample Top-5 (number = point rank).",
    x = NULL, y = NULL
  ) +
  theme_fig(8.5) +
  theme(
    axis.text.x = element_text(size = 7, face = "bold", color = col_text, lineheight = 0.9),
    axis.text.y = element_text(size = 6.5),
    panel.grid = element_blank(),
    legend.position = "right"
  )

# ---- B3 ----
b3 <- agree %>%
  filter(endpoint == "joint", domain == "all",
         a == "ising_occurrence",
         b %in% c("ggm_occurrence", "ggm_frequency", "ggm_severity", "ggm_distress"),
         metric %in% c("spearman", "jaccard5")) %>%
  mutate(
    contrast = factor(
      recode(b,
             ggm_occurrence = "vs Occ. GGM",
             ggm_frequency = "vs Freq. GGM",
             ggm_severity = "vs Sev. GGM",
             ggm_distress = "vs Dist. GGM"),
      levels = c("vs Occ. GGM", "vs Freq. GGM", "vs Sev. GGM", "vs Dist. GGM")
    ),
    metric_lab = factor(
      ifelse(metric == "spearman", "Spearman rank ρ", "Top-5 Jaccard"),
      levels = c("Spearman rank ρ", "Top-5 Jaccard")
    )
  )

p_b3 <- ggplot(b3, aes(x = median, y = contrast)) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "#888888", linewidth = 0.4) +
  geom_errorbar(aes(xmin = lower, xmax = upper), width = 0.2, linewidth = 0.75, color = col_main) +
  geom_point(size = 2.8, color = col_main) +
  facet_wrap(~metric_lab, scales = "free_x", nrow = 1) +
  # drop the tick labels that collided across the facet boundary (Spearman "0.0" vs Jaccard "−0.050")
  scale_x_continuous(breaks = function(lim) {
    # Spearman facet spans ~[-0.71, 0.03]; Jaccard facet [-0.05, 0.05]
    if (lim[1] < -0.2) c(-0.6, -0.4, -0.2, 0) else c(0, 0.025, 0.05)
  }) +
  labs(
    title = "2C  Paired resampling agreement (1,000 draws)",
    subtitle = "Median and empirical 95% range",
    x = NULL, y = "Occurrence Ising vs"
  ) +
  theme_fig(8.5)

# ---- B4 ----
dens <- tibble(
  pipeline = factor(c("Ising Occ.", "GGM Freq.", "GGM Sev.", "GGM Dist."),
                    levels = c("Ising Occ.", "GGM Freq.", "GGM Sev.", "GGM Dist.")),
  density = c(0.214, 0.784, 0.828, 0.738),
  edges = c("93/435", "341/435", "360/435", "321/435"),
  family = c("Ising", "GGM", "GGM", "GGM")
)

p_b4 <- ggplot(dens, aes(x = pipeline, y = density, fill = family)) +
  geom_col(width = 0.72, color = NA) +
  geom_text(aes(label = paste0(percent(density, accuracy = 0.1), "\n", edges)),
            vjust = -0.15, size = 2.3, family = sans, lineheight = 0.95, color = col_text) +
  scale_fill_manual(values = c(Ising = col_ising, GGM = col_ggm), name = NULL) +
  scale_y_continuous(limits = c(0, 1.08), labels = percent_format(accuracy = 1), expand = c(0, 0)) +
  labs(
    title = "2D  Edge density (full-sample fits)",
    x = NULL, y = "Edge density"
  ) +
  theme_fig(8.5) +
  theme(legend.position = "bottom", panel.grid.major.x = element_blank())

# ---- B5 ----
ten <- summ %>%
  filter(endpoint == "joint", domain == "all", node == "Ten",
         metric %in% c("top1", "top5"),
         configuration %in% pipe_order) %>%
  mutate(
    pipe = factor(
      recode(configuration,
             ising_occurrence = "Ising Occ.",
             ggm_occurrence = "GGM Occ.",
             ggm_frequency = "GGM Freq.",
             ggm_severity = "GGM Sev.",
             ggm_distress = "GGM Dist."),
      levels = c("Ising Occ.", "GGM Occ.", "GGM Freq.", "GGM Sev.", "GGM Dist.")
    ),
    metric_lab = ifelse(metric == "top1", "Top-1", "Top-5")
  )

p_b5 <- ggplot(ten, aes(x = pipe, y = estimate, fill = metric_lab)) +
  geom_col(position = position_dodge(width = 0.75), width = 0.68) +
  geom_text(aes(label = percent(estimate, accuracy = 0.1)),
            position = position_dodge(width = 0.75), vjust = -0.3,
            size = 2.0, family = sans, color = col_text) +
  scale_fill_manual(values = c("Top-1" = col_accent, "Top-5" = col_main), name = NULL) +
  scale_y_continuous(limits = c(0, 1.15), labels = percent_format(accuracy = 1), expand = c(0, 0)) +
  labs(
    title = "2E  Tension (Ten) selection frequencies",
    x = NULL, y = "Selection rate"
  ) +
  theme_fig(8.5) +
  theme(legend.position = "bottom", axis.text.x = element_text(size = 6.5),
        panel.grid.major.x = element_blank())

# ---- Assemble ----
design <- "
AAAAAA
BBBBCC
BBBBCC
DDDDEE
"

fig <- (p_b1 + p_b2 + p_b3 + p_b4 + p_b5) +
  plot_layout(design = design) +
  plot_annotation(
    title = "Figure 2. Ising vs GGM primary contrast (Study 1 whole-network priorities)",
    subtitle = "Primary paired resampling, N = 1,000",
    theme = theme(
      plot.title = element_text(family = serif, face = "bold", size = 13, color = col_main),
      plot.subtitle = element_text(family = sans, size = 8.5, color = col_ggm),
      plot.background = element_rect(fill = col_bg, color = NA)
    )
  )

# Caption removed → trim the empty strip at the bottom; height reduced proportionally.
w_in <- 12.2; h_in <- 10.75
stem <- file.path(out_dir, "fig2_ising_vs_ggm_arabic1to5")
ggsave(paste0(stem, ".pdf"), fig, width = w_in, height = h_in, device = cairo_pdf)
svglite::svglite(paste0(stem, ".svg"), width = w_in, height = h_in,
                 fix_text_size = FALSE)   # no textLength lock → text stays freely editable
print(fig); invisible(dev.off())
ggsave(paste0(stem, ".png"), fig, width = w_in, height = h_in, dpi = 450,
       device = png, type = "cairo")
message("Fig 2 arabic1to5 OK")
print(as.data.frame(b3[, c("contrast", "metric_lab", "median", "lower", "upper")]))
