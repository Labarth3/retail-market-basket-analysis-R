# -----------------------------------------------------------------------------
# 01 — Import and clean the transactions
#
# Input : data/raw/groceries.csv (basket format, created on first run)
# Output: data/processed/transactions.rds
# -----------------------------------------------------------------------------

suppressPackageStartupMessages(library(arules))
source("R/config.R")

ensure_dir(dirname(config$input_file))
ensure_dir(config$processed_dir)

# 1. Create the raw file from the public Groceries dataset if needed --------
# Groceries: 30 days of real point-of-sale data from a grocery outlet,
# 9,835 baskets, 169 product categories (Hahsler, Hornik & Reutterer, 2006).
if (!file.exists(config$input_file)) {
  data("Groceries", package = "arules")
  baskets <- vapply(
    LIST(Groceries, decode = TRUE),
    function(items) paste(items, collapse = config$item_sep),
    character(1)
  )
  writeLines(baskets, config$input_file)
  message("Created ", config$input_file, " from arules::Groceries")
}

# 2. Read the basket file -----------------------------------------------------
# rm.duplicates = TRUE drops an item listed twice in the same basket.
transactions <- read.transactions(
  file          = config$input_file,
  format        = "basket",
  sep           = config$item_sep,
  rm.duplicates = TRUE,
  quote         = ""
)

# 3. Clean --------------------------------------------------------------------
# - normalise item labels (trim spaces, lower case)
# - drop empty baskets, which carry no information about co-purchases
labels <- tolower(trimws(itemLabels(transactions)))
if (anyDuplicated(labels)) stop("Two items collapse to the same label after cleaning")
itemLabels(transactions) <- labels

n_before <- length(transactions)
transactions <- transactions[size(transactions) > 0]
n_removed <- n_before - length(transactions)

saveRDS(transactions, file.path(config$processed_dir, "transactions.rds"))

cat(sprintf(
  "Imported %s baskets and %s distinct items (%s empty baskets removed).\n",
  format(length(transactions), big.mark = ","),
  nitems(transactions),
  n_removed
))
