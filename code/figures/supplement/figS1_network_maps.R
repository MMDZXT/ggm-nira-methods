#!/usr/bin/env Rscript
# Figure S1 — Full-sample network maps (Supplement)
# Shared circular layout; locked edge counts from RESULTS. No showtext.
# Projections / fits ≠ causal or treatment effects. Does not modify formal library.

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(readr)
  library(ggplot2)
  library(scales)
  library(patchwork)
  library(svglite)
})

out_dir <- "/workspace/nira-methods-paper-bot-20261208/work/figures/supplement/figS1_network_maps"
root <- "/workspace/codex-nira-methodology-20261201"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
stem <- "figS1_network_maps"

serif <- "Times New Roman"
sans  <- "Liberation Sans"

col_main  <- "#0F4C5C"
col_bg    <- "#F7F5F2"
col_grid  <- "#E8E4DE"
col_text  <- "#2C2C2C"
col_muted <- "#5A5A5A"
col_phys  <- "#2A6F7F"
col_psych <- "#C17B5C"
col_pos   <- "#536C85"
col_neg   <- "#AC4F31"

psychological_nodes <- c("Wor", "Ten", "Irr", "Sad", "Anx")
domain_for <- function(nodes) ifelse(nodes %in% psychological_nodes, "psychological", "physical")

# Locked RESULTS.md edge retention (verified against study1 RDS)
edge_badge <- c(
  ising_occurrence = "93 / 435 edges (21.4%)",
  ggm_frequency   = "341 / 435 edges (78.4%)",
  ggm_severity   = "360 / 435 edges (82.8%)",
  ggm_distress    = "321 / 435 edges (73.8%)"
)

panel_lab <- c(
  ising_occurrence = "S1A  Occurrence Ising",
  ggm_frequency   = "S1B  Frequency latent GGM",
  ggm_severity   = "S1C  Severity latent GGM",
  ggm_distress    = "S1D  Distress latent GGM"
)

ids <- names(panel_lab)
models <- lapply(ids, function(id) {
  readRDS(file.path(root, "03_results/study1", paste0(id, ".rds")))
})
names(models) <- ids

# Shared layout from Ising node order
nodes <- colnames(models[[1]]$graph)
stopifnot(identical(nodes, colnames(models[["ggm_frequency"]]$graph)))
n <- length(nodes)
angle <- seq(pi / 2, pi / 2 - 2 * pi, length.out = n + 1L)[-(n + 1L)]
layout <- data.frame(
  node = nodes,
  x = cos(angle),
  y = sin(angle),
  domain = domain_for(nodes),
  stringsAsFactors = FALSE
)
# Slight radial push for labels
layout$lx <- 1.16 * layout$x
layout$ly <- 1.16 * layout$y

build_edges <- function(graph, panel_id) {
  e <- which(upper.tri(graph) & graph != 0, arr.ind = TRUE)
  if (!nrow(e)) {
    return(data.frame(x = numeric(), y = numeric(), xend = numeric(), yend = numeric(),
                      w = numeric(), sign = character(), panel = character()))
  }
  w <- graph[e]
  data.frame(
    x = layout$x[e[, 1]],
    y = layout$y[e[, 1]],
    xend = layout$x[e[, 2]],
    yend = layout$y[e[, 2]],
    w = as.numeric(w),
    abs_w = abs(as.numeric(w)),
    sign = ifelse(w > 0, "positive", "negative"),
    panel = panel_id,
    stringsAsFactors = FALSE
  )
}

# Verify edge counts against locked RESULTS
verify <- vapply(ids, function(id) {
  g <- models[[id]]$graph
  as.integer(sum(g[upper.tri(g)] != 0))
}, integer(1))
expected <- c(ising_occurrence = 93L, ggm_frequency = 341L,
              ggm_severity = 360L, ggm_distress = 321L)
stopifnot(identical(verify, expected[ids]))

edges_all <- bind_rows(lapply(ids, function(id) build_edges(models[[id]]$graph, id)))
nodes_all <- bind_rows(lapply(ids, function(id) mutate(layout, panel = id)))

# Within-panel width scaling
edges_all <- edges_all %>%
  group_by(panel) %>%
  mutate(lwd = 0.25 + 2.0 * abs_w / max(abs_w)) %>%
  ungroup()

nodes_all$panel_f <- factor(nodes_all$panel, levels = ids, labels = panel_lab[ids])
edges_all$panel_f <- factor(edges_all$panel, levels = ids, labels = panel_lab[ids])

badge_df <- data.frame(
  panel = ids,
  panel_f = factor(ids, levels = ids, labels = panel_lab[ids]),
  label = unname(edge_badge[ids]),
  x = -1.32, y = 1.28,
  stringsAsFactors = FALSE
)

p <- ggplot() +
  geom_segment(
    data = edges_all,
    aes(x = x, y = y, xend = xend, yend = yend, color = sign, linewidth = lwd),
    alpha = 0.55, lineend = "round"
  ) +
  geom_point(
    data = nodes_all,
    aes(x = x, y = y, fill = domain, shape = domain),
    size = 2.55, color = "white", stroke = 0.35
  ) +
  geom_text(
    data = dplyr::filter(nodes_all, domain == "physical"),
    aes(x = lx, y = ly, label = node),
    size = 2.05, family = sans, fontface = "bold", color = col_phys
  ) +
  geom_text(
    data = dplyr::filter(nodes_all, domain == "psychological"),
    aes(x = lx, y = ly, label = node),
    size = 2.05, family = sans, fontface = "bold", color = col_psych
  ) +
  geom_label(
    data = badge_df,
    aes(x = x, y = y, label = label),
    hjust = 0, vjust = 1, size = 2.15, family = sans,
    fill = "#E8F0F2", color = col_main, label.size = 0,
    label.padding = unit(0.12, "lines")
  ) +
  scale_shape_manual(
    values = c(physical = 21, psychological = 24),
    labels = c(physical = "Physical", psychological = "Psychological"),
    name = "Domain"
  ) +
  scale_fill_manual(
    values = c(physical = col_phys, psychological = col_psych),
    labels = c(physical = "Physical", psychological = "Psychological"),
    name = "Domain"
  ) +
  scale_color_manual(
    values = c(positive = alpha(col_pos, 0.75), negative = alpha(col_neg, 0.75)),
    labels = c(positive = "Positive edge", negative = "Negative edge"),
    name = "Edge"
  ) +
  scale_linewidth_identity() +
  coord_fixed(xlim = c(-1.45, 1.45), ylim = c(-1.40, 1.40), expand = FALSE) +
  facet_wrap(~panel_f, nrow = 2) +
  labs(
    title = "Figure S1  Full-sample network estimates",
    subtitle = "Shared node layout across panels. Edge width scales with |weight| within each panel."
  ) +
  theme_void(base_family = sans, base_size = 9) +
  theme(
    plot.background = element_rect(fill = col_bg, color = NA),
    panel.background = element_rect(fill = "white", color = NA),
    plot.title = element_text(family = serif, face = "bold", size = 11,
                              color = col_main, hjust = 0, margin = margin(b = 2)),
    plot.subtitle = element_text(family = sans, size = 7.5, color = col_muted,
                                 hjust = 0, margin = margin(b = 6)),
    strip.text = element_text(family = sans, face = "bold", size = 8, color = col_main,
                              hjust = 0),
    strip.background = element_rect(fill = "#E8F0F2", color = NA),
    legend.position = "bottom",
    legend.box = "horizontal",
    legend.title = element_text(size = 7.5, face = "bold", color = col_text),
    legend.text = element_text(size = 7, color = col_text),
    plot.margin = margin(8, 10, 6, 8),
    panel.spacing = unit(8, "pt")
  ) +
  guides(
    fill = guide_legend(order = 1, override.aes = list(size = 3, color = "white")),
    shape = guide_legend(order = 1),
    color = guide_legend(order = 2, override.aes = list(linewidth = 1.4, alpha = 1)),
    linewidth = "none"
  )

w_in <- 9.2
h_in <- 9.0

cairo_pdf(file.path(out_dir, paste0(stem, ".pdf")), width = w_in, height = h_in)
print(p)
dev.off()

svglite(file.path(out_dir, paste0(stem, ".svg")), width = w_in, height = h_in)
print(p)
dev.off()

png(file.path(out_dir, paste0(stem, ".png")), width = w_in, height = h_in,
    units = "in", res = 450, type = "cairo")
print(p)
dev.off()

write_csv(
  data.frame(configuration = ids, edges = as.integer(verify), possible = 435L,
             badge = unname(edge_badge[ids])),
  file.path(out_dir, "plotted_edge_counts_snapshot.csv")
)

message("Wrote ", stem, " to ", out_dir)
