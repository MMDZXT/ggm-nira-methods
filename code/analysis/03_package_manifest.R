stopifnot(as.character(packageVersion("IsingSampler")) == "0.2.4",
          requireNamespace("nodeIdentifyR", quietly = TRUE),
          requireNamespace("GGMNIRA", quietly = TRUE))
write.csv(as.data.frame(installed.packages()[, c("Package", "Version", "LibPath")]),
          "03_results/package_versions.csv", row.names = FALSE)
writeLines(capture.output(sessionInfo()), "08_logs/setup_session_info.txt")
