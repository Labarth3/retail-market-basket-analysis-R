# -----------------------------------------------------------------------------
# 02 — Exploratory data analysis
#
# Input : data/processed/transactions.rds
# Output: outputs/item_frequency.csv, outputs/basket_sizes.csv,
#         outputs/summary.txt, figures/top_items.png, figures/basket_sizes.png
# -----------------------------------------------------------------------------

suppressPackageStartupMessages({
  library(arules)
  library(dplyr)
  library(ggplot2)
  library(scales)
})
source("R/config.R")

ensure_dir(config$output_dir)
ensure_dir(config$figures_dir)

transactions <- readRDS(file.path(config$processed_dir, "transactions.rds"))

# Item frequencies ----------------------------------------------------------
item_freq <- tibble(
  item    = itemLabels(transactions),
  baskets = as.integer(itemFrequency(transactions, type = "absolute")),
  support = itemFrequency(transactions, type = "relative")
) |>
  arrange(desc(baskets))

write.csv(item_freq, file.path(config$output_dir, "item_frequency.csv"), row.names = FALSE)

# Basket sizes --------------------------------------------------------------
basket_sizes <- tibble(items_in_basket = size(transactions)) |>
  count(items_in_basket, name = "baskets")

write.csv(basket_sizes, file.path(config$output_dir, "basket_sizes.csv"), row.names = FALSE)

# Text summary --------------------------------------------------------------
sizes <- size(transactions)
summary_lines <- c(
  sprintf("Baskets              : %s", format(length(transactions), big.mark = ",")),
  sprintf("Distinct items       : %d", nitems(transactions)),
  sprintf("Mean basket size     : %.2f items", mean(sizes)),
  sprintf("Median basket size   : %d items", as.integer(median(sizes))),
  sprintf("Single-item baskets  : %.1f%%", 100 * mean(sizes == 1)),
  sprintf("Matrix density       : %.2f%%", 100 * mean(sizes) / nitems(transactions)),
  "",
  sprintf("Top %d items:", config$top_n_items),
  sprintf("  %-25s %6s baskets  (%4.1f%%)",
          head(item_freq$item, config$top_n_items),
          format(head(item_freq$baskets, config$top_n_items), big.mark = ","),
          100 * head(item_freq$support, config$top_n_items))
)
writeLines(summary_lines, file.path(config$output_dir, "summary.txt"))
cat(summary_lines, sep = "\n")

# Figures -------------------------------------------------------------------
theme_set(theme_minimal(base_size = 13) +
            theme(plot.title.position = "plot",
                  panel.grid.minor = element_blank()))

p_items <- item_freq |>
  slice_head(n = config$top_n_items) |>
  ggplot(aes(x = support, y = reorder(item, support))) +
  geom_col(fill = "#2f6f8f", width = 0.7) +
  geom_text(aes(label = percent(support, accuracy = 0.1)),
            hjust = -0.15, size = 3.5, colour = "grey25") +
  scale_x_continuous(labels = percent, expand = expansion(mult = c(0, 0.12))) +
  labs(
    title = sprintf("Top %d products by share of baskets", config$top_n_items),
    subtitle = "Whole milk appears in roughly one basket out of four",
    x = "Share of baskets containing the product", y = NULL
  )
ggsave(file.path(config$figures_dir, "top_items.png"), p_items,
       width = 9, height = 7, dpi = 150, bg = "white")

p_sizes <- basket_sizes |>
  filter(items_in_basket <= 20) |>
  ggplot(aes(x = items_in_basket, y = baskets)) +
  geom_col(fill = "#c8743a", width = 0.8) +
  scale_y_continuous(labels = comma) +
  labs(
    title = "How many products are in a basket?",
    subtitle = sprintf("Median basket: %d items; baskets above 20 items not shown",
                       as.integer(median(sizes))),
    x = "Products in the basket", y = "Number of baskets"
  )
ggsave(file.path(config$figures_dir, "basket_sizes.png"), p_sizes,
       width = 9, height = 5, dpi = 150, bg = "white")

cat("\nEDA outputs written to", config$output_dir, "and", config$figures_dir, "\n")
