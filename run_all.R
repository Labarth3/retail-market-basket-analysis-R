# Run the whole pipeline from the project root:
#   Rscript run_all.R            # analysis only
#   Rscript run_all.R --report   # analysis + HTML report in docs/

steps <- c(
  "R/01_import_clean.R",
  "R/02_eda.R",
  "R/03_apriori_rules.R",
  "R/04_rules_filtering.R",
  "R/05_visualization.R"
)

for (step in steps) {
  cat("\n==========", step, "==========\n")
  source(step, echo = FALSE, local = new.env())
}

if ("--report" %in% commandArgs(trailingOnly = TRUE)) {
  cat("\n========== reports/report.Rmd ==========\n")
  rmarkdown::render("reports/report.Rmd", output_dir = "docs",
                    output_file = "index.html", knit_root_dir = getwd(), quiet = TRUE)
  cat("Report written to docs/index.html\n")
}
