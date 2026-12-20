# Rank individual sources within direction. Construct-joint KL is a separate estimand.
source("01_code/10_network_helpers.R")
files <- list.files("03_results/study1", pattern = "[.]rds$", full.names = TRUE)
stopifnot(length(files) == 4L)
same_binary <- "03_results/study2/ggm_occurrence.rds"
if (file.exists(same_binary)) files <- c(files, same_binary)
get_id <- function(path) tools::file_path_sans_ext(basename(path))
tables <- lapply(files, function(path) {
  model <- readRDS(path)
  tab <- transform(bridge_table(model), configuration = get_id(path))
  refs <- centrality_reference(model$graph)
  stopifnot(identical(tab$node, refs$node))
  tab <- cbind(tab, refs[c("bridge_strength", "bridge_ei")])
  write.csv(model$response$change,
            file.path("06_supplement", paste0("bridge_response_", get_id(path), ".csv")))
  if (model$method == "ggm") {
    result <- GGMNIRA::GGM_NIRA(theta = model$fit$theta, manipulation_I = model$dose,
      type = domain_for(colnames(model$graph)), result_type = "construct_joint", verbose = FALSE)
    write.csv(GGMNIRA::GGMNIRA_result(result, result_type = "construct_joint"),
              file.path("06_supplement", paste0("construct_joint_", get_id(path), ".csv")),
              row.names = FALSE)
  }
  tab
})
write.csv(do.call(rbind, tables), "05_tables/tab05_study3_bridge_priorities.csv", row.names = FALSE)
