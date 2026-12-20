# Run from the project root. R_LIBS_USER and TMPDIR are set by resume.sh.
options(repos = c(CRAN = "https://cloud.r-project.org"), timeout = 180,
        Ncpus = min(6L, parallel::detectCores()))
packages <- c("remotes", "IsingFit", "IsingSampler", "bootnet", "qgraph", "psych",
              "Rmisc", "pbapply", "snow", "ggplot2", "dplyr", "data.table")
missing <- setdiff(packages, rownames(installed.packages()))
if (length(missing)) install.packages(missing)
# Pin the compatible archived official sampler for every Ising analysis.
sampler_archive <- "refs/archives/IsingSampler_0.2.4.tar.gz"
if (!identical(as.character(utils::packageVersion("IsingSampler")), "0.2.4")) {
  dir.create(dirname(sampler_archive), recursive = TRUE, showWarnings = FALSE)
  if (!file.exists(sampler_archive)) download.file(paste0(
    "https://cloud.r-project.org/src/contrib/Archive/IsingSampler/", basename(sampler_archive)),
    sampler_archive, mode = "wb")
  install.packages(sampler_archive, repos = NULL, type = "source")
}
repos <- c(GGMNIRA = "ywu6888/GGMNIRA", nodeIdentifyR = "JasperNaberman/nodeIdentifyR",
           materials = "ywu6888/GGMNIRA-reproducible-materials",
           bridge_materials = "ywu6888/BGGMNIRA-reproducible-materials")
clone_names <- basename(repos)
sha <- vapply(clone_names, function(repo) {
  system2("git", c("-C", shQuote(file.path("refs", repo)), "rev-parse", "HEAD"),
          stdout = TRUE)[1L]
}, "")
for (pkg in names(repos)[1:2]) {
  description <- suppressWarnings(utils::packageDescription(pkg))
  installed <- is.list(description) && identical(description$RemoteSha, sha[[pkg]])
  if (!installed) {
    tryCatch(remotes::install_github(repos[[pkg]], ref = sha[[pkg]], dependencies = FALSE,
                                     upgrade = "never"), error = function(e) {
      message("GitHub API install failed; using the matching official Git checkout: ", e$message)
      remotes::install_local(file.path("refs", pkg), dependencies = FALSE, upgrade = "never")
    })
  }
}
write.csv(data.frame(repository = repos, commit = sha),
          "03_results/github_commits.csv", row.names = FALSE)
write.csv(as.data.frame(installed.packages()[, c("Package", "Version", "LibPath")]),
          "03_results/package_versions.csv", row.names = FALSE)
writeLines(capture.output(sessionInfo()), "08_logs/setup_session_info.txt")
stopifnot(all(vapply(c(packages, names(repos)[1:2]), requireNamespace, TRUE, quietly = TRUE)))
