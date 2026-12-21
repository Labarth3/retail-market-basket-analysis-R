# -----------------------------------------------------------------------------
# 03 — Mine association rules with the Apriori algorithm
#
# Input : data/processed/transactions.rds
# Output: data/processed/rules_all.rds
# -----------------------------------------------------------------------------

suppressPackageStartupMessages(library(arules))
source("R/config.R")

transactions <- readRDS(file.path(config$processed_dir, "transactions.rds"))

rules <- apriori(
  transactions,
  parameter = list(
    supp   = config$min_support,
    conf   = config$min_confidence,
    minlen = config$min_len,
    maxlen = config$max_len,
    target = "rules"
  ),
  control = list(verbose = FALSE)
)

# Remove redundant rules: a rule is redundant when a more general rule
# (fewer items on the left-hand side) has the same or higher confidence.
n_mined <- length(rules)
rules <- rules[!is.redundant(rules)]

saveRDS(rules, file.path(config$processed_dir, "rules_all.rds"))

cat(sprintf(
  "Apriori (support >= %s, confidence >= %s): %s rules mined, %s kept after removing redundant rules.\n",
  config$min_support, config$min_confidence,
  format(n_mined, big.mark = ","), format(length(rules), big.mark = ",")
))
