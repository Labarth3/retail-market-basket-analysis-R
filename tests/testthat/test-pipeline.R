# Run from the project root:  Rscript -e 'testthat::test_dir("tests/testthat")'

suppressPackageStartupMessages(library(arules))

root <- normalizePath(file.path(testthat::test_path(), "..", ".."))
source(file.path(root, "R", "config.R"))

test_that("rules_to_df returns readable left- and right-hand sides", {
  tx <- as(list(c("a", "b"), c("a", "b"), c("a", "b", "c"), c("c")), "transactions")
  rules <- apriori(tx, parameter = list(supp = 0.5, conf = 0.9, minlen = 2),
                   control = list(verbose = FALSE))
  df <- rules_to_df(rules)
  expect_true(all(c("lhs", "rhs", "support", "confidence", "lift", "count") %in% names(df)))
  expect_false(any(grepl("[{}]", c(df$lhs, df$rhs))))
  expect_true(any(df$lhs == "a" & df$rhs == "b"))
})

test_that("Apriori finds a planted association", {
  set.seed(1)
  baskets <- replicate(500, sample(letters[1:10], 3), simplify = FALSE)
  baskets[1:100] <- lapply(baskets[1:100], \(b) unique(c(b, "x", "y")))
  tx <- as(baskets, "transactions")
  rules <- apriori(tx, parameter = list(supp = 0.05, conf = 0.8, minlen = 2),
                   appearance = list(lhs = "x", rhs = "y"),
                   control = list(verbose = FALSE))
  expect_equal(length(rules), 1)
  expect_gt(quality(rules)$lift, 4)
})

test_that("pipeline outputs exist and respect the configured thresholds", {
  rules_csv <- file.path(root, config$output_dir, "rules_filtered.csv")
  skip_if_not(file.exists(rules_csv), "Run `Rscript run_all.R` first")

  rules <- read.csv(rules_csv)
  expect_gt(nrow(rules), 0)
  expect_true(all(rules$lift >= config$min_lift))
  expect_true(all(rules$count >= config$min_count))
  expect_true(all(rules$confidence >= config$min_confidence))
  expect_true(all(rules$support >= config$min_support))
  expect_false(is.unsorted(rev(rules$lift)))   # sorted by decreasing lift

  freq <- read.csv(file.path(root, config$output_dir, "item_frequency.csv"))
  expect_equal(nrow(freq), 169)
  expect_equal(freq$item[1], "whole milk")
})
