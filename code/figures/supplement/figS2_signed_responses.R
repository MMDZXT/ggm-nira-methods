#!/usr/bin/env Rscript
# Figure S2 — Signed cross-domain response heatmaps (Supplement)
# Locked bridge_response_*.csv only. No showtext.
# Projections ≠ causal or treatment effects. Does not modify formal library.

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(readr)
  library(ggplot2)
  library(scales)
  library(patchwork)
  library(svglite)
})

out_dir <- "/workspace/nira-methods-paper-bot-20261208/work/figures/supplement/figS2_signed_responses"
root <- "/workspace/codex-nira-methodology-20261201"
supp <- file.path(root, "06_supplement")
tab_dir <- file.path(root, "05_tables")
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
stem <- "figS2_signed_responses"

serif <- "Times New Roman"
sans  <- "Liberation Sans"

col_main  <- "#0F4C5C"
col_bg    <- "#F7F5F2"
col_text  <- "#2C2C2C"
col_muted <- "#5A5A5A"

psychological_nodes <- c("Wor", "Ten", "Irr", "Sad", "Anx")
domain_for <- function(nodes) ifelse(nodes %in% psychological_nodes, "psychological", "physical")

# Bridge leaders first (Study 3 point ranks / RESULTS), then remaining nodes
phys_leaders <- c("Dif", "Lib", "Pho", "Bon", "Eaw")
psych_order  <- c("Ten", "Wor", "Anx", "Irr", "Sad")

pipe_meta <- data.frame(
  id = c("ising_occurrence", "ggm_frequency", "ggm_severity", "ggm_distress"),
  row_lab = c("Occurrence Ising", "Frequency GGM", "Severity GGM", "Distress GGM"),
  unit = c("Δ probability", "Δ latent mean", "Δ latent mean", "Δ latent mean"),
  letters_phys = c("S2A", "S2C", "S2E", "S2G"),
  letters_psych = c("S2B", "S2D", "S2F", "S2H"),
  stringsAsFactors = FALSE
)

# Confirm leaders appear in tab05
bridge <- read_csv(file.path(tab_dir, "tab05_study3_bridge_priorities.csv"), show_col_types = FALSE)
top_phys <- bridge %>%
  filter(source_domain == "physical", rank <= 3) %>%
  distinct(node) %>% pull(node)
top_psych <- bridge %>%
  filter(source_domain == "psychological", rank <= 3) %>%
  distinct(node) %>% pull(node)
stopifnot(all(phys_leaders %in% top_phys) || all(c("Dif", "Lib", "Pho") %in% top_phys))
stopifnot(all(c("Ten", "Wor", "Anx") %in% top_psych))

order_sources <- function(names_src, source_domain) {
  if (source_domain == "physical") {
    rest <- setdiff(names_src, phys_leaders)
    # Keep remaining in original matrix column order
    c(intersect(phys_leaders, names_src), rest)
  } else {
    rest <- setdiff(names_src, psych_order)
    c(intersect(psych_order, names_src), rest)
  }
}

make_panel <- function(id, source_domain, letter, row_lab, unit) {
  path <- file.path(supp, paste0("bridge_response_", id, ".csv"))
  stopifnot(file.exists(path))
  response <- as.matrix(read.csv(path, row.names = 1, check.names = FALSE))
  src_mask <- domain_for(colnames(response)) == source_domain
  tgt_mask <- domain_for(rownames(response)) != source_domain
  cross <- response[tgt_mask, src_mask, drop = FALSE]
  src_names <- order_sources(colnames(cross), source_domain)
  # Targets: psych in psych_order for physical sources; physical in matrix order otherwise
  if (source_domain == "physical") {
    tgt_names <- intersect(psych_order, rownames(cross))
    tgt_names <- c(tgt_names, setdiff(rownames(cross), tgt_names))
  } else {
    tgt_names <- rownames(cross)
  }
  cross <- cross[tgt_names, src_names, drop = FALSE]
  lim <- max(abs(cross))
  if (!is.finite(lim) || lim == 0) lim <- 1

  df <- as.data.frame(as.table(cross), stringsAsFactors = FALSE)
  names(df) <- c("target", "source", "value")
  df$target <- factor(df$target, levels = rev(tgt_names))
  df$source <- factor(df$source, levels = src_names)

  title <- sprintf("%s  %s · %s sources", letter, row_lab,
                   tools::toTitleCase(source_domain))
  subtitle <- sprintf("%s · native range ±%.3f", unit, lim)

  ggplot(df, aes(x = source, y = target, fill = value)) +
    geom_tile(color = "white", linewidth = 0.15) +
    scale_fill_gradient2(
      low = "#2166AC", mid = "#F7F5F2", high = "#B2182B",
      midpoint = 0, limits = c(-lim, lim),
      name = unit,
      guide = guide_colorbar(
        barwidth = unit(0.35, "cm"),
        barheight = unit(2.4, "cm"),
        title.position = "top",
        title.hjust = 0.5
      )
    ) +
    labs(title = title, subtitle = subtitle, x = NULL, y = NULL) +
    theme_minimal(base_family = sans, base_size = 8) +
    theme(
      plot.background = element_rect(fill = col_bg, color = NA),
      panel.background = element_rect(fill = "white", color = NA),
      panel.grid = element_blank(),
      plot.title = element_text(family = sans, face = "bold", size = 7.8,
                                color = col_main, hjust = 0, margin = margin(b = 1)),
      plot.subtitle = element_text(family = sans, size = 6.5, color = col_muted,
                                   hjust = 0, margin = margin(b = 3)),
      axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1, size = 5.8,
                                 color = col_text),
      axis.text.y = element_text(size = 6.2, color = col_text),
      legend.title = element_text(size = 6, face = "bold", color = col_text),
      legend.text = element_text(size = 5.5, color = col_text),
      plot.margin = margin(4, 4, 2, 4)
    )
}

panels <- list()
for (i in seq_len(nrow(pipe_meta))) {
  m <- pipe_meta[i, ]
  panels[[length(panels) + 1]] <- make_panel(m$id, "physical", m$letters_phys, m$row_lab, m$unit)
  panels[[length(panels) + 1]] <- make_panel(m$id, "psychological", m$letters_psych, m$row_lab, m$unit)
}

# Layout 4 rows × 2 cols
row_plots <- lapply(0:3, function(r) {
  panels[[2 * r + 1]] + panels[[2 * r + 2]] + plot_layout(widths = c(1, 1))
})

fig <- wrap_elements(
  full = (row_plots[[1]] / row_plots[[2]] / row_plots[[3]] / row_plots[[4]]) +
    plot_annotation(
      title = "Figure S2  Signed cross-domain response",
      subtitle = paste(
        "Left: physical sources → psychological targets. Right: psychological sources → physical targets.",
        "Values = perturbed − baseline. Blue = decrease, red = increase; pale near zero.",
        "Ising units are activation-probability differences; GGM units are fitted latent means.",
        "Source columns lead with Study 3 bridge leaders. Model projections, not causal effects."
      ),
      theme = theme(
        plot.title = element_text(family = serif, face = "bold", size = 11,
                                  color = col_main, hjust = 0),
        plot.subtitle = element_text(family = sans, size = 6.8, color = col_muted,
                                     hjust = 0, margin = margin(b = 4)),
        plot.background = element_rect(fill = col_bg, color = NA)
      )
    )
)

# Simpler patchwork without wrap_elements for reliable export
fig <- (panels[[1]] + panels[[2]]) /
  (panels[[3]] + panels[[4]]) /
  (panels[[5]] + panels[[6]]) /
  (panels[[7]] + panels[[8]]) +
  plot_annotation(
    title = "Figure S2  Signed cross-domain response",
    subtitle = paste(
      "Left: physical sources → psychological targets. Right: psychological sources → physical targets.",
      "Values = perturbed − baseline. Blue = decrease, red = increase; pale near zero.",
      "Ising: Δ activation probability. GGM: Δ fitted latent mean. Leader-first source order.",
      "Model projections, not causal or treatment effects."
    ),
    theme = theme(
      plot.title = element_text(family = serif, face = "bold", size = 11,
                                color = col_main, hjust = 0),
      plot.subtitle = element_text(family = sans, size = 6.8, color = col_muted,
                                   hjust = 0, margin = margin(b = 4)),
      plot.background = element_rect(fill = col_bg, color = NA)
    )
  )

w_in <- 10.2
h_in <- 12.4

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

# Snapshot panel limits for verification
lims <- lapply(seq_len(nrow(pipe_meta)), function(i) {
  m <- pipe_meta[i, ]
  path <- file.path(supp, paste0("bridge_response_", m$id, ".csv"))
  response <- as.matrix(read.csv(path, row.names = 1, check.names = FALSE))
  out <- lapply(c("physical", "psychological"), function(src) {
    src_mask <- domain_for(colnames(response)) == src
    tgt_mask <- domain_for(rownames(response)) != src
    cross <- response[tgt_mask, src_mask, drop = FALSE]
    data.frame(id = m$id, source = src, lim = max(abs(cross)),
               min = min(cross), max = max(cross))
  })
  bind_rows(out)
})
write_csv(bind_rows(lims), file.path(out_dir, "plotted_panel_limits_snapshot.csv"))

message("Wrote ", stem, " to ", out_dir)
