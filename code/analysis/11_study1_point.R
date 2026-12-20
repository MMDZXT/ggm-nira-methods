# Study 1 asks whether native priorities agree across realistic analysis pipelines.
source("01_code/10_network_helpers.R")
data <- readRDS("02_data/representations.rds")
configs <- data.frame(id = c("ising_occurrence", "ggm_frequency", "ggm_severity", "ggm_distress"),
    method = c("ising", rep("ggm", 3)), representation = names(data)[1:4])
set.seed(11261001L)
dir.create("03_results/study1", showWarnings = FALSE)
selected <- commandArgs(TRUE)
if (length(selected)) stopifnot(all(selected %in% configs$method))
for (i in seq_len(nrow(configs))) {
  cfg <- configs[i, ]
  path <- file.path("03_results/study1", paste0(cfg$id, ".rds"))
  if ((length(selected) && !cfg$method %in% selected) || file.exists(path)) next
  message("Fitting ", cfg$id)
  model <- fit_configuration(data[[cfg$representation]], cfg$method,
                             repetitions = 1L)
  atomic_rds(model, path)
}
paths <- file.path("03_results/study1", paste0(configs$id, ".rds"))
if (all(file.exists(paths))) {
  output <- lapply(seq_along(paths), function(i) {
    transform(priority_table(readRDS(paths[i])), configuration = configs$id[i])
  })
  write.csv(do.call(rbind, output), "05_tables/tab02_study1_point_ranks.csv", row.names = FALSE)
}
writeLines(capture.output(sessionInfo()), "08_logs/study1_session_info.txt")
