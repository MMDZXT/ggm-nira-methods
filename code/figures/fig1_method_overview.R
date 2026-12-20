#!/usr/bin/env Rscript
# ARABIC RELABEL sibling of figA_method_overview_v3.R (2026-12-08): on-figure Figure A → Figure 1 only; layout/data unchanged.
# Fig A v2 — Methodological overview (high-density technical roadmap)
# Revision 2026-12-08: removes top-half overlap (v1 Layer-1 cards collided with the
# representation matrix), enlarges all type, restructures layers:
#   Layer 1: 4 full-width data cards  +  full-width representation × model matrix
#   Layer 2: Study 1–4 in a 2×2 grid, each with Q → M → R rows (one line, 12 pt)
#   Layer 3: 5 resampling tiers in one row, prominent counts
# No showtext: native cairo / svglite devices with system fonts (Times New Roman,
# Liberation Sans) so pt sizes are identical in PDF / PNG / SVG.
# Locked numbers only. Workflow arrows ≠ causal / treatment effects.
# Revision v3 2026-12-08: Layer-2 title spells out the Q / M / R mapping with the
#   initials "Question", "Method", "Response" as bold, enlarged, accent-coloured (capital) initials;
#   Study-card Q/M/R rows no longer overflow: canvas widened 13.5 → 14.4 in and row
#   inner paddings tightened (same wording, same 12.5 pt body type).

suppressPackageStartupMessages({
  library(grid)
  library(grDevices)
})

args <- commandArgs(trailingOnly = TRUE)
out_dir <- if (length(args) >= 1) args[1] else
  "/workspace/nira-methods-paper-bot-20261208/work/figures/figA_method_overview"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
stem <- "fig1_method_overview_arabic1to5"

## ---- canvas (inches) ---------------------------------------------------------
W <- 14.4
H <- 11.62

## ---- palette -----------------------------------------------------------------
col_main   <- "#0F4C5C"
col_ising  <- "#2A6F7F"
col_ggm    <- "#8B5E4B"
col_sim    <- "#5B8A8A"
col_accent <- "#C17B5C"
col_bg     <- "#F7F5F2"
col_panel  <- "#FFFFFF"
col_rule   <- "#D9D3CB"
col_text   <- "#222222"
col_muted  <- "#4F4F4F"
col_chip_a <- "#D6E4E7"   # Ising tint
col_chip_b <- "#EDE3DC"   # GGM tint
col_warn   <- "#F3EDE6"
col_q      <- "#EEF5F6"
col_m      <- "#F7F1ED"
col_r      <- "#F1F1EE"
serif <- "Times New Roman"
sans  <- "Liberation Sans"

## ---- inch-based helpers (t = distance from TOP of canvas, inches) -----------
I <- function(v) unit(v, "inches")
yc <- function(t, h) I(H - t - h / 2)          # centre y of a box whose top is t, height h
xc <- function(l, w) I(l + w / 2)              # centre x of a box whose left is l, width w

box <- function(l, t, w, h, fill, border = NA, lwd = 1, r = 0.06) {
  grid.roundrect(x = xc(l, w), y = yc(t, h), width = I(w), height = I(h),
                 r = I(r), gp = gpar(fill = fill, col = border, lwd = lwd))
}
rect_ <- function(l, t, w, h, fill, border = NA, lwd = 1) {
  grid.rect(x = xc(l, w), y = yc(t, h), width = I(w), height = I(h),
            gp = gpar(fill = fill, col = border, lwd = lwd))
}
txt <- function(s, l, t, size = 12, col = col_text, face = "plain", fam = sans,
                just = c("left", "centre"), lh = 1.05) {
  # l = x (left/centre/right per just[1]); t = vertical centre, from top
  grid.text(s, x = I(l), y = I(H - t), just = just,
            gp = gpar(fontfamily = fam, fontsize = size, col = col, fontface = face,
                      lineheight = lh))
}
# multi-run text on one line; runs = list of list(s=, size=, col=, face=, fam=, dy=)
# dy = baseline shift in inches (positive = up). Returns end x (inches).
runs_w <- function(runs) sum(sapply(runs, function(r)
  tw(r$s, r$size %||% 12, r$fam %||% sans, r$face %||% "plain")))
`%||%` <- function(a, b) if (is.null(a)) b else a
txt_runs <- function(runs, l, t, just = "left") {
  tot <- runs_w(runs)
  x <- if (just == "centre") l - tot / 2 else if (just == "right") l - tot else l
  for (r in runs) {
    grid.text(r$s, x = I(x), y = I(H - t + (r$dy %||% 0)), just = c("left", "centre"),
              gp = gpar(fontfamily = r$fam %||% sans, fontsize = r$size %||% 12,
                        col = r$col %||% col_text, fontface = r$face %||% "plain"))
    x <- x + tw(r$s, r$size %||% 12, r$fam %||% sans, r$face %||% "plain")
  }
  invisible(x)
}

tw <- function(s, size = 12, fam = sans, face = "plain") {
  convertWidth(grobWidth(textGrob(s, gp = gpar(fontsize = size, fontfamily = fam,
                                                fontface = face))), "inches", TRUE)
}
arrow_down <- function(x, t_from, t_to, col = col_main, lwd = 1.6) {
  grid.lines(x = I(c(x, x)), y = I(c(H - t_from, H - t_to)),
             arrow = arrow(length = I(0.09), type = "closed"),
             gp = gpar(col = col, fill = col, lwd = lwd))
}
arrow_right <- function(l_from, l_to, t, col = col_muted, lwd = 1.4) {
  grid.lines(x = I(c(l_from, l_to)), y = I(c(H - t, H - t)),
             arrow = arrow(length = I(0.08), type = "closed"),
             gp = gpar(col = col, fill = col, lwd = lwd))
}

## ---- geometry ----------------------------------------------------------------
PL <- 0.18; PR <- W - 0.18                 # layer panel left / right
CL <- PL + 0.26; CR <- PR - 0.20           # content left / right (after accent bar)
CW <- CR - CL

title_t <- 0;    title_h <- 0.52
L1_t <- 0.68;    L1_b <- 4.64
L2_t <- 4.80;    L2_b <- 9.34
L3_t <- 9.50;    L3_b <- 11.02
FT_t <- 11.14;   FT_b <- 11.52

layer_panel <- function(t, b, accent) {
  box(PL, t, PR - PL, b - t, col_panel, col_main, 1.3, 0.08)
  rect_(PL + 0.07, t + 0.10, 0.08, b - t - 0.20, accent)
}

draw_figA <- function() {
  grid.newpage()
  grid.rect(gp = gpar(fill = col_bg, col = NA))

  ## ================= Title bar =================
  rect_(0, title_t, W, title_h, col_main)
  txt("Figure 1. Methodological overview: measurement · models · four studies · resampling",
      0.30, title_h / 2, 19, "white", "bold", serif)
  txt("GGM-NIRA / Ising-NIRA",
      W - 0.30, title_h / 2, 12.5, "#D6E4E7", "bold", sans, just = c("right", "centre"))

  ## ================= Layer 1: data & measurement =================
  layer_panel(L1_t, L1_b, col_main)
  txt("1   DATA & MEASUREMENT", CL, L1_t + 0.25, 14, col_main, "bold")
  txt("Haemodialysis symptom survey  ·  Dialysis Symptom Index (DSI)",
      CR, L1_t + 0.25, 12, col_muted, "italic", just = c("right", "centre"))

  # --- four data cards, full width ---
  cards_t <- L1_t + 0.46; cards_h <- 1.02
  gap <- 0.18
  cw <- (CW - 3 * gap) / 4
  cards <- list(
    list(n = "N = 1,866",  s = "MHD symptom records"),
    list(n = "30 nodes",   s = "Dialysis Symptom Index"),
    list(n = "5 psychological", s = "Worry · Tension · Irritability\nSadness · Anxiety"),
    list(n = "25 physical", s = "remaining DSI items\n(incl. difficulty concentrating)")
  )
  for (i in seq_along(cards)) {
    l <- CL + (i - 1) * (cw + gap)
    box(l, cards_t, cw, cards_h, col_chip_a, col_ising, 1.0, 0.08)
    txt(cards[[i]]$n, l + cw / 2, cards_t + 0.31, 24, col_main, "bold", serif,
        just = c("centre", "centre"))
    txt(cards[[i]]$s, l + cw / 2, cards_t + 0.72, 12, col_text, "plain", sans,
        just = c("centre", "centre"), lh = 1.1)
  }

  # --- representation × model matrix, full width ---
  cap_t <- cards_t + cards_h + 0.25
  txt("Symptom representations × model inputs (same participants)", CL, cap_t, 13, col_main, "bold")
  txt("Each representation modelled independently; threshold variants ≥2 and ≥3 within each ordinal attribute",
      CR, cap_t, 11.5, col_muted, "italic", just = c("right", "centre"))

  tbl_t <- cap_t + 0.20
  hdr_h <- 0.38; row_h <- 0.35
  tbl_b <- tbl_t + hdr_h + 4 * row_h
  # columns: representation | binary Ising | latent Gaussian GGM | cutpoints
  fr <- c(2.7, 3.5, 3.8, 2.84)
  fr <- fr / sum(fr) * CW
  cx <- CL + c(0, cumsum(fr))           # column boundaries (5 values)
  heads <- c("Symptom representation", "Binary Ising (IsingFit)",
             "Latent Gaussian GGM (qgraph)", "Cutpoint variants")
  hfill <- c(col_main, col_ising, col_ggm, col_accent)
  for (j in 1:4) {
    rect_(cx[j], tbl_t, fr[j], hdr_h, hfill[j], "white", 1.2)
    txt(heads[j], cx[j] + fr[j] / 2, tbl_t + hdr_h / 2, 12.5, "white", "bold",
        just = c("centre", "centre"))
  }
  rows <- list(
    c("Occurrence",  "binary input",  "Primary Ising",  "Tetrachoric GGM",        "—  (already binary)"),
    c("Frequency",   "ordinal input", "Cutpoint Ising", "Polychoric GGM (ordinal)", "≥2  /  ≥3"),
    c("Severity",    "ordinal input", "Cutpoint Ising", "Polychoric GGM (ordinal)", "≥2  /  ≥3"),
    c("Distress",    "ordinal input", "Cutpoint Ising", "Polychoric GGM (ordinal)", "≥2  /  ≥3")
  )
  for (i in seq_along(rows)) {
    rt <- tbl_t + hdr_h + (i - 1) * row_h
    r <- rows[[i]]
    prim <- (i == 1)
    f1 <- if (prim) "#E3EDEF" else "#F4F2EF"
    f2 <- if (prim) "#BFD6DB" else "#F7F5F2"
    f3 <- if (prim) "#E6D5CB" else "#FBF8F5"
    f4 <- if (prim) "#F4F2EF" else "#FBF8F5"
    fills <- c(f1, f2, f3, f4)
    for (j in 1:4) rect_(cx[j], rt, fr[j], row_h, fills[j], "white", 1.2)
    # representation cell: name bold + coding tag
    txt(r[1], cx[1] + 0.18, rt + row_h / 2, 12.5, col_main, "bold")
    txt(paste0("(", r[2], ")"), cx[1] + 0.18 + tw(r[1], 12.5, face = "bold") + 0.12,
        rt + row_h / 2, 11.5, col_muted, "italic")
    txt(r[3], cx[2] + fr[2] / 2, rt + row_h / 2, 12, if (prim) col_main else col_text,
        if (prim) "bold" else "plain", just = c("centre", "centre"))
    txt(r[4], cx[3] + fr[3] / 2, rt + row_h / 2, 12, if (prim) col_ggm else col_text,
        if (prim) "bold" else "plain", just = c("centre", "centre"))
    txt(r[5], cx[4] + fr[4] / 2, rt + row_h / 2, 12, if (prim) col_muted else col_accent,
        "bold", just = c("centre", "centre"))
  }
  rect_(CL, tbl_t, CW, tbl_b - tbl_t, NA, col_rule, 0.8)

  ## ================= Layer 2: four studies, 2×2 =================
  layer_panel(L2_t, L2_b, col_ggm)
  # Layer-2 title: initials of Question / Method / Response are bold caps, 17 pt, accent colour
  ini <- function(ch) list(s = ch, size = 17.5, col = col_accent, face = "bold")
  rest <- function(w) list(s = w, size = 14.5, col = col_main, face = "bold")
  sep  <- list(s = "   →   ", size = 14, col = col_muted, face = "plain")
  txt_runs(list(
    list(s = "2   FOUR STUDIES", size = 14, col = col_main, face = "bold"),
    list(s = "    ·    ", size = 14, col = col_muted, face = "plain"),
    ini("Q"), rest("uestion"), sep,
    ini("M"), rest("ethod"), sep,
    ini("R"), rest("esponse estimand")
  ), CL, L2_t + 0.26)
  # estimand chips on the right of the layer title
  chip_h <- 0.32
  c2 <- "GGM: joint KL / marginal KL"; c1 <- "Ising: expected active-count reduction"
  w2 <- tw(c2, 12, face = "bold") + 0.36; w1 <- tw(c1, 12, face = "bold") + 0.36
  box(CR - w2, L2_t + 0.26 - chip_h / 2, w2, chip_h, col_chip_b, col_ggm, 1.0, 0.10)
  txt(c2, CR - w2 / 2, L2_t + 0.26, 12, col_ggm, "bold", just = c("centre", "centre"))
  box(CR - w2 - 0.14 - w1, L2_t + 0.26 - chip_h / 2, w1, chip_h, col_chip_a, col_ising, 1.0, 0.10)
  txt(c1, CR - w2 - 0.14 - w1 / 2, L2_t + 0.26, 12, col_ising, "bold", just = c("centre", "centre"))

  studies <- list(
    list(id = "Study 1", title = "Native whole-network priority", accent = col_ising,
         q = "Same participants: do Ising-NIRA and GGM-NIRA rank the same targets?",
         m = "Occurrence Ising-NIRA vs ordinal / occurrence GGM-NIRA (paired)",
         r = "Ising: Δ expected active count · GGM: joint KL · ranks, Top-5"),
    list(id = "Study 2", title = "Decomposition of disagreement", accent = col_ggm,
         q = "Discordance source: model family, representation, or both?",
         m = "Same-data, same-model, both-vary contrasts; cutpoints ≥2 vs ≥3",
         r = "Within-draw Spearman & Top-5 Jaccard · PD-repair diagnostics"),
    list(id = "Study 3", title = "Bidirectional bridge sources", accent = col_ising,
         q = "Which sources most shift the opposite domain under each projection?",
         m = "Physical → psychological (5 targets) · psychological → physical (25 targets)",
         r = "Ising: mean target P(active) · GGM: opposite-domain marginal KL"),
    list(id = "Study 4", title = "Simulation recovery screen", accent = col_ggm,
         q = "When do projections recover generating priorities vs directional dynamics?",
         m = "Matched / mismatched generators · N = 400 & 1,200 · 50 reps / scenario",
         r = "Top-1 recovery · rank RMSE · nested interval calibration 100 × 60")
  )

  grid_t <- L2_t + 0.52
  flow_h <- 0.36
  grid_b <- L2_b - 0.12 - flow_h - 0.08
  sgap_x <- 0.18; sgap_y <- 0.14
  sw <- (CW - sgap_x) / 2
  sh <- (grid_b - grid_t - sgap_y) / 2

  for (i in seq_along(studies)) {
    s <- studies[[i]]
    col_i <- (i - 1) %% 2; row_i <- (i - 1) %/% 2
    l <- CL + col_i * (sw + sgap_x)
    t <- grid_t + row_i * (sh + sgap_y)
    box(l, t, sw, sh, "#FBFAF8", s$accent, 1.3, 0.08)
    # header
    hd_h <- 0.42
    hd_r <- 0.08 - 0.012
    grid.roundrect(x = xc(l + 0.012, sw - 0.024), y = yc(t + 0.012, hd_r), width = I(sw - 0.024), height = I(2 * hd_r),
                   r = I(hd_r), gp = gpar(fill = s$accent, col = NA))
    rect_(l + 0.012, t + 0.012 + hd_r, sw - 0.024, hd_h - hd_r, s$accent)
    txt(s$id, l + 0.20, t + 0.015 + hd_h / 2, 14, "white", "bold", sans)
    txt(s$title, l + 0.20 + tw(s$id, 14, face = "bold") + 0.22, t + 0.015 + hd_h / 2,
        13.5, "white", "plain", serif)

    # Q / M / R rows
    body_t <- t + 0.015 + hd_h + 0.09
    body_b <- t + sh - 0.10
    rgap <- 0.15
    rh <- (body_b - body_t - 2 * rgap) / 3
    labs <- c("Q", "M", "R"); fills <- c(col_q, col_m, col_r)
    texts <- c(s$q, s$m, s$r)
    seg_w <- 0.40          # v3: narrower Q/M/R tag (was 0.50)
    row_in <- 0.10         # v3: row inset from study-card edge (was 0.14)
    txt_gap <- 0.12        # v3: gap between tag and text (was 0.18)
    for (j in 1:3) {
      rt <- body_t + (j - 1) * (rh + rgap)
      rl <- l + row_in; rw <- sw - 2 * row_in
      box(rl, rt, rw, rh, fills[j], col_rule, 0.8, 0.05)
      # coloured left segment carrying the Q / M / R letter (flush with the row, inside it)
      ins <- 0.018
      rect_(rl + ins, rt + ins, seg_w - ins, rh - 2 * ins, s$accent)
      txt(labs[j], rl + seg_w / 2, rt + rh / 2, 14, "white", "bold", just = c("centre", "centre"))
      txt(texts[j], rl + seg_w + txt_gap, rt + rh / 2, 12.5, col_text)
      if (j < 3) arrow_down(rl + seg_w / 2, rt + rh + 0.02, rt + rh + rgap - 0.02,
                            col = s$accent, lwd = 1.6)
    }
  }

  # analysis flow strip
  fl_t <- grid_b + 0.08
  box(CL, fl_t, CW, flow_h, "#F4F2EE", col_rule, 0.8, 0.06)
  txt("Analysis flow (not causal):", CL + 0.18, fl_t + flow_h / 2, 12, col_main, "bold")
  steps <- c("Data", "Representation", "Model fit", "Perturbation projection", "Rank / overlap", "Resampling")
  x <- CL + 0.18 + tw("Analysis flow (not causal):", 12, face = "bold") + 0.22
  for (k in seq_along(steps)) {
    txt(steps[k], x, fl_t + flow_h / 2, 12, col_text)
    x <- x + tw(steps[k], 12)
    if (k < length(steps)) {
      arrow_right(x + 0.10, x + 0.36, fl_t + flow_h / 2, col_muted, 1.3)
      x <- x + 0.46
    }
  }

  ## ================= Layer 3: resampling =================
  layer_panel(L3_t, L3_b, col_accent)
  txt("3   RESAMPLING HIERARCHY & EVIDENCE CALIBRATION", CL, L3_t + 0.23, 14, col_main, "bold")
  tiers <- list(
    list(lab = "Primary paired",  n = "1,000",         d = "Ising ↔ GGM joint / bridge", fill = col_main),
    list(lab = "Decomposition",   n = "250",           d = "model × representation",     fill = col_ising),
    list(lab = "GGM-only",        n = "1,000",         d = "ordinal / occurrence GGM",   fill = col_ggm),
    list(lab = "Simulation",      n = "50 / scenario", d = "N = 400 & 1,200 screens",    fill = col_sim),
    list(lab = "Interval calibration", n = "100 × 60", d = "nested Gaussian KL CI",      fill = col_accent)
  )
  tt <- L3_t + 0.42; tb <- L3_b - 0.10
  th <- tb - tt
  tgap <- 0.16
  twn <- (CW - 4 * tgap) / 5
  for (i in seq_along(tiers)) {
    tr <- tiers[[i]]
    l <- CL + (i - 1) * (twn + tgap)
    box(l, tt, twn, th, tr$fill, NA, 0, 0.08)
    # three stacked lines with explicit spacing (label / count / detail)
    txt(tr$lab, l + twn / 2, tt + 0.18,          13, "white", "bold", just = c("centre", "centre"))
    txt(tr$n,   l + twn / 2, tt + 0.53,          25, "white", "bold", serif, just = c("centre", "centre"))
    txt(tr$d,   l + twn / 2, tt + th - 0.17,     12, "#F4F1ED", "plain", just = c("centre", "centre"))
  }

  ## ================= Footer =================
  rect_(PL, FT_t, PR - PL, FT_b - FT_t, col_warn, col_ggm, 1.0)
  txt("Evidence note:   Cross-sectional network projections   ≠   causal mechanisms   ≠   treatment effects.   Arrows encode analysis workflow only.",
      W / 2, (FT_t + FT_b) / 2, 11.5, col_ggm, "bold", just = c("centre", "centre"))
}

## ---- export ------------------------------------------------------------------
cairo_pdf(file.path(out_dir, paste0(stem, ".pdf")), width = W, height = H)
draw_figA(); invisible(dev.off())

svglite::svglite(file.path(out_dir, paste0(stem, ".svg")), width = W, height = H,
               fix_text_size = FALSE)   # no textLength lock → text stays freely editable
draw_figA(); invisible(dev.off())

png(file.path(out_dir, paste0(stem, ".png")), width = W, height = H, units = "in",
    res = 450, type = "cairo")
draw_figA(); invisible(dev.off())

message("Fig 1 arabic1to5 OK: ", out_dir)
