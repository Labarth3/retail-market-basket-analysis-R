# -----------------------------------------------------------------------------
# 04 — Keep only rules that are strong, frequent enough and significant
#
# Input : data/processed/rules_all.rds, data/processed/transactions.rds
# Output: data/processed/rules_filtered.rds, outputs/rules_filtered.csv,
#         outputs/top_rules.csv
# -----------------------------------------------------------------------------

suppressPackageStartupMessages({
  library(arules)
  library(dplyr)
})
source("R/config.R")

transactions <- readRDS(file.path(config$processed_dir, "transactions.rds"))
rules        <- readRDS(file.path(config$processed_dir, "rules_all.rds"))

# Fisher's exact test: is the association real or could it be chance?
# Bonferroni correction because thousands of rules are tested at once.
significant <- is.significant(
  rules, transactions,
  method = "fisher", alpha = config$significance, adjust = "bonferroni"
)

keep <- quality(rules)$lift  >= config$min_lift &
        quality(rules)$count >= config$min_count &
        significant

rules_filtered <- sort(rules[keep], by = "lift")
saveRDS(rules_filtered, file.path(config$processed_dir, "rules_filtered.rds"))

df <- rules_to_df(rules_filtered) |>
  mutate(across(c(support, confidence, coverage, lift), \(x) round(x, 4))) |>
  arrange(desc(lift), desc(confidence))

write.csv(df, file.path(config$output_dir, "rules_filtered.csv"), row.names = FALSE)
write.csv(head(df, config$top_n_rules), file.path(config$output_dir, "top_rules.csv"),
          row.names = FALSE)

cat(sprintf(
  "%d of %s rules kept (lift >= %s, >= %d baskets, significant at %s after Bonferroni).\n\n",
  length(rules_filtered), format(length(rules), big.mark = ","),
  config$min_lift, config$min_count, config$significance
))
print(head(df[, c("lhs", "rhs", "support", "confidence", "lift", "count")], 10),
      row.names = FALSE)
