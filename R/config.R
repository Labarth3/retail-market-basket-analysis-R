# -----------------------------------------------------------------------------
# Project configuration — every path and threshold used by the pipeline.
# Change values here, never inside the individual scripts.
# -----------------------------------------------------------------------------

config <- list(
  # Input: a basket-format CSV, one transaction per line, items separated by
  # commas (no header, no transaction id). When the file does not exist,
  # 01_import_clean.R creates it from the public "Groceries" dataset that
  # ships with the arules package.
  input_file    = "data/raw/groceries.csv",
  item_sep      = ",",

  # Folders written by the pipeline
  processed_dir = "data/processed",
  output_dir    = "outputs",
  figures_dir   = "figures",

  # Apriori mining thresholds
  # - support:    share of baskets that contain the whole rule (LHS + RHS)
  # - confidence: P(RHS | LHS), how often the rule is true when LHS is bought
  # - lift:       confidence / P(RHS); > 1 means the items are bought together
  #               more often than chance would predict
  min_support    = 0.003,  # rule seen in at least ~30 of 9,835 baskets
  min_confidence = 0.40,
  min_len        = 2,
  max_len        = 4,

  # Business filter applied after mining
  min_lift         = 2.0,
  min_count        = 30,    # absolute number of baskets supporting the rule
  significance     = 0.05,  # Fisher exact test, with Bonferroni correction

  # Reporting
  top_n_items = 20,
  top_n_rules = 25
)

# Small helper used by every script
ensure_dir <- function(path) dir.create(path, recursive = TRUE, showWarnings = FALSE)

# Turn an arules "rules" object into a tidy data frame
rules_to_df <- function(rules) {
  df <- data.frame(
    lhs = labels(arules::lhs(rules)),
    rhs = labels(arules::rhs(rules)),
    arules::quality(rules),
    row.names = NULL,
    stringsAsFactors = FALSE
  )
  # "{a,b}" -> "a + b" (item labels never contain " + ")
  df$lhs <- gsub(",", " + ", gsub("[{}]", "", df$lhs), fixed = TRUE)
  df$rhs <- gsub("[{}]", "", df$rhs)
  df
}
