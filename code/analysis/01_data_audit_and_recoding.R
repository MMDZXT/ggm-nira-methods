# Preserve recorded values. Use occurrence only to audit the status of F/S/D zeros.
source_path <- "00_source/dsi_hemodialysis_symptoms.sav"
raw <- foreign::read.spss(source_path, use.value.labels = FALSE,
                          use.missings = TRUE, to.data.frame = TRUE)
stopifnot(identical(dim(raw), c(1866L, 207L)))
nodes <- read.delim("00_source/symptom_short_names.txt", header = FALSE,
                    nrows = 30, col.names = c("node", "label"),
                    quote = "", fileEncoding = "UTF-8")
nodes$item <- sprintf("S%02d", seq_len(30))
nodes$domain <- ifelse(seq_len(30) %in% c(22, 23, 26:28), "psychological", "physical")
stopifnot(identical(nodes$node[nodes$domain == "psychological"],
                    c("Wor", "Ten", "Irr", "Sad", "Anx")))
row_id <- seq_len(nrow(raw))
source_columns <- list(occurrence = paste0("Q23_Choice", 1:30),
                       frequency = paste0("Q", 24:53, "_Row1"),
                       severity = paste0("Q", 24:53, "_Row2"),
                       distress = paste0("Q", 24:53, "_Row3"))
write_csv <- function(x, path) write.csv(x, path, row.names = FALSE, na = "")
write_csv(data.frame(source_file = source_path, rows = nrow(raw), columns = ncol(raw),
                     md5 = unname(tools::md5sum(source_path))),
          "03_results/source_manifest.csv")
reps <- lapply(source_columns, function(columns) setNames(raw[columns], nodes$node))
dictionary <- list()
summaries <- list()
categories <- list()
discrepancies <- list()
missing_patterns <- list()
for (rep in names(reps)) {
  x <- reps[[rep]]
  allowed <- if (rep == "occurrence") 0:1 else 0:5
  stopifnot(all(is.na(as.matrix(x)) | as.matrix(x) %in% allowed))
  dictionary[[rep]] <- transform(nodes, representation = rep,
                                 source_variable = source_columns[[rep]],
                                 allowed_values = paste(allowed, collapse = "|"))
  missing_patterns[[rep]] <- data.frame(representation = rep, missing_items = rowSums(is.na(x)))
  for (j in seq_along(x)) {
    value <- x[[j]]
    occurrence <- reps$occurrence[[j]]
    z <- value - mean(value, na.rm = TRUE)
    var_pop <- mean(z^2, na.rm = TRUE)
    key <- paste(rep, j)
    summaries[[key]] <- data.frame(representation = rep, node = names(x)[j],
      min = min(value, na.rm = TRUE), max = max(value, na.rm = TRUE),
      missing = sum(is.na(value)), mean = mean(value, na.rm = TRUE),
      sd = sd(value, na.rm = TRUE), skew = mean(z^3, na.rm = TRUE) / var_pop^1.5,
      excess_kurtosis = mean(z^4, na.rm = TRUE) / var_pop^2 - 3,
      floor = mean(value == 0, na.rm = TRUE),
      ceiling = mean(value == max(allowed), na.rm = TRUE),
      structural_zero = if (rep == "occurrence") NA_integer_ else
        sum(value == 0 & occurrence == 0, na.rm = TRUE),
      zero_with_occurrence = if (rep == "occurrence") NA_integer_ else
        sum(value == 0 & occurrence == 1, na.rm = TRUE))
    categories[[key]] <- data.frame(representation = rep, node = names(x)[j],
       value = allowed, n = tabulate(match(value, allowed), length(allowed)))
    basis <- if (rep == "occurrence") raw[[names(x)[j]]] else value
    off <- which(occurrence != (basis > 0) | xor(is.na(occurrence), is.na(basis)))
    discrepancies[[key]] <- data.frame(
      row_id = off, node = rep.int(names(x)[j], length(off)),
      comparison = rep.int(if (rep == "occurrence") "short_composite_positive" else rep, length(off)),
      occurrence = occurrence[off], compared_value = basis[off])
  }
}
# Composite arithmetic is used exclusively to audit the archived short variables.
composite <- lapply(seq_len(30), function(j) {
  archived <- raw[[nodes$node[j]]]
  rebuilt <- reps$frequency[[j]] + reps$severity[[j]] + reps$distress[[j]]
  off <- which(archived != rebuilt | xor(is.na(archived), is.na(rebuilt)))
  data.frame(row_id = off, node = rep.int(nodes$node[j], length(off)),
             archived = archived[off], rebuilt = rebuilt[off])
})
write_csv(do.call(rbind, composite), "06_supplement/composite_value_discrepancies.csv")
write_csv(do.call(rbind, discrepancies), "06_supplement/occurrence_coding_discrepancies.csv")
write_csv(do.call(rbind, categories), "06_supplement/category_counts.csv")
write_csv(do.call(rbind, summaries), "05_tables/tab01_item_descriptives.csv")
write_csv(as.data.frame(with(do.call(rbind, missing_patterns), table(representation, missing_items))),
          "06_supplement/row_missingness_counts.csv")
for (rep in setdiff(names(reps), "occurrence")) {
  for (cutoff in c(2L, 3L)) {
    name <- paste0(rep, "_ge", cutoff)
    reps[[name]] <- as.data.frame(lapply(reps[[rep]], function(z) as.integer(z >= cutoff)))
    dictionary[[name]] <- transform(dictionary[[rep]], representation = name,
                                   allowed_values = "0|1", rule = paste0(">=", cutoff))
  }
}
dictionary <- lapply(dictionary, function(x) {
  if (!"rule" %in% names(x)) x$rule <- "recorded SPSS value"
  x
})
write_csv(do.call(rbind, dictionary), "02_data/data_dictionary.csv")
source_labels <- attr(raw, "variable.labels")
write_csv(data.frame(source_variable = names(raw), source_label = unname(source_labels[names(raw)]),
                     storage = vapply(raw, typeof, ""), analysis_input = names(raw) %in% unlist(source_columns)),
          "06_supplement/spss_variable_codebook.csv")
write_csv(data.frame(row_id = row_id, none_selected = raw$Q23_Choice31,
                     occurrence_count = rowSums(reps$occurrence)),
          "06_supplement/none_option_audit.csv")
sparsity <- list()
for (rep in names(reps)) {
  x <- reps[[rep]]
  write_csv(data.frame(row_id = row_id, x), file.path("02_data", paste0(rep, ".csv")))
  # Spearman is a descriptive association screen. Latent correlations are estimated at model fitting.
  write.csv(cor(x, method = "spearman", use = "pairwise.complete.obs"),
            file.path("06_supplement", paste0(rep, "_spearman.csv")))
  allowed <- if (rep %in% c("frequency", "severity", "distress")) 0:5 else 0:1
  sparsity[[rep]] <- do.call(rbind, combn(seq_along(x), 2, simplify = FALSE,
    FUN = function(ix) {
      cells <- table(factor(x[[ix[1]]], allowed), factor(x[[ix[2]]], allowed))
      data.frame(representation = rep, node1 = names(x)[ix[1]], node2 = names(x)[ix[2]],
                 n = sum(cells), zero_cells = sum(cells == 0), cells_below_5 = sum(cells < 5),
                 total_cells = length(cells))
    }))
}
write_csv(do.call(rbind, sparsity), "06_supplement/pair_cell_sparsity.csv")
saveRDS(reps, "02_data/representations.rds")
writeLines(capture.output(sessionInfo()), "08_logs/data_audit_session_info.txt")
