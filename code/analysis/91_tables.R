# Standalone formatted document independent of a document conversion service.
paths <- sort(list.files("05_tables", "[.]csv$", full.names = TRUE))
escape <- function(x) {
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  gsub(">", "&gt;", x, fixed = TRUE)
}
format_column <- function(x) {
  missing <- is.na(x)
  if (is.numeric(x)) x <- format(signif(x, 4), trim = TRUE, scientific = FALSE)
  x[missing] <- ""
  escape(as.character(x))
}
legend <- readLines("05_tables/TABLE_LEGENDS.md")
key <- function(id) {
  if (grepl("^tab[0-9]{2}", id)) return(as.character(as.integer(substr(id, 4, 5))))
  if (endsWith(id, "_summaries")) return("Bootstrap summaries")
  "Bootstrap agreement and differences"
}
table_note <- function(id) {
  line <- legend[startsWith(legend, paste0("| ", key(id), " | "))]
  stopifnot(length(line) == 1L)
  sub(" [|]$", "", sub("^[|] [^|]+ [|] ", "", line))
}
tables <- lapply(paths, function(path) {
  dat <- read.csv(path, check.names = FALSE)
  cells <- lapply(dat, format_column)
  rows <- if (nrow(dat)) apply(as.data.frame(cells), 1, function(row) {
    paste0("<tr><td>", paste(row, collapse = "</td><td>"), "</td></tr>")
  }) else ""
  id <- tools::file_path_sans_ext(basename(path))
  c(sprintf('<section id="%s"><h2>%s</h2>', id, gsub("_", " ", id, fixed = TRUE)),
    sprintf('<p>%s rows. <a href="%s">Download CSV</a></p>', nrow(dat), basename(path)),
    paste0("<p>", escape(table_note(id)), "</p>"),
    '<div class="scroll"><table><thead>',
    paste0("<tr><th>", paste(escape(names(dat)), collapse = "</th><th>"), "</th></tr></thead><tbody>"),
    rows, "</tbody></table></div></section>")
})
writeLines(c('<!doctype html><html lang="en"><meta charset="utf-8"><title>Network intervention priorities — study tables</title>',
             '<style>body{font:15px system-ui;color:#212631;margin:3rem auto;width:min(92%,75rem)} h1,h2{color:#225e84} h2{margin-top:2rem} .scroll{overflow:auto;max-height:46rem} table{border-collapse:collapse;white-space:nowrap;font-variant-numeric:tabular-nums} th{background:#225e84;color:white;position:sticky;top:0} td,th{padding:.35rem .55rem;text-align:left;border-bottom:1px solid #e4e8ed} tr:nth-child(even){background:#f3f6f8}</style>',
             '<h1>Network intervention priorities</h1><p>Analysis tables from the available checkpoint. Native priorities use their pipeline-specific units. <a href="TABLE_LEGENDS.md">Full table notes</a>.</p>',
             unlist(tables, use.names = FALSE), '</html>'), "05_tables/study_tables.html")
