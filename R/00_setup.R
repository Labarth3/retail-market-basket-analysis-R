# -----------------------------------------------------------------------------
# 00 — Install the R packages used by the project (run once).
# -----------------------------------------------------------------------------

packages <- c(
  "arules",     # transactions + Apriori algorithm
  "dplyr",      # data manipulation
  "tidyr",
  "readr",
  "ggplot2",    # charts
  "ggrepel",
  "scales",
  "igraph",     # rule network
  "tidygraph",
  "ggraph",
  "rmarkdown",  # HTML report
  "knitr",
  "testthat"    # tests
)

missing <- packages[!vapply(packages, requireNamespace, logical(1), quietly = TRUE)]

if (length(missing) > 0) {
  message("Installing: ", paste(missing, collapse = ", "))
  repos <- getOption("repos")
  if (is.null(repos) || identical(unname(repos["CRAN"]), "@CRAN@")) {
    repos <- c(CRAN = "https://cloud.r-project.org")
  }
  install.packages(missing, repos = repos)
} else {
  message("All packages are already installed.")
}
