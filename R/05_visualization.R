# -----------------------------------------------------------------------------
# 05 — Visualise the rules
#
# Input : data/processed/rules_all.rds, data/processed/rules_filtered.rds
# Output: figures/rules_scatter.png, figures/top_rules.png,
#         figures/rules_network.png
# -----------------------------------------------------------------------------

suppressPackageStartupMessages({
  library(arules)
  library(dplyr)
  library(ggplot2)
  library(scales)
  library(igraph)
  library(tidygraph)
  library(ggraph)
})
source("R/config.R")

ensure_dir(config$figures_dir)
theme_set(theme_minimal(base_size = 13) +
            theme(plot.title.position = "plot",
                  panel.grid.minor = element_blank()))

rules_all      <- readRDS(file.path(config$processed_dir, "rules_all.rds"))
rules_filtered <- readRDS(file.path(config$processed_dir, "rules_filtered.rds"))

all_df  <- rules_to_df(rules_all)
kept_df <- rules_to_df(rules_filtered)

# 1. Support vs confidence for every mined rule -----------------------------
all_df$status <- ifelse(
  paste(all_df$lhs, all_df$rhs) %in% paste(kept_df$lhs, kept_df$rhs),
  "Kept", "Filtered out"
)
p_scatter <- ggplot(all_df, aes(support, confidence)) +
  geom_point(data = subset(all_df, status == "Filtered out"),
             colour = "grey80", size = 1.2, alpha = 0.6) +
  geom_point(data = subset(all_df, status == "Kept"),
             aes(colour = lift), size = 2.2, alpha = 0.9) +
  scale_colour_gradient(low = "#9cc3d5", high = "#0b3c5d", name = "Lift") +
  scale_x_log10(labels = percent_format(accuracy = 0.1)) +
  scale_y_continuous(labels = percent) +
  labs(
    title = "Every mined rule: support vs confidence",
    subtitle = sprintf("%d rules kept (coloured) out of %s mined (grey)",
                       nrow(kept_df), format(nrow(all_df), big.mark = ",")),
    x = "Support (share of baskets, log scale)", y = "Confidence"
  )
ggsave(file.path(config$figures_dir, "rules_scatter.png"), p_scatter,
       width = 9, height = 6, dpi = 150, bg = "white")

# 2. Top rules by lift --------------------------------------------------------
top <- kept_df |>
  arrange(desc(lift)) |>
  slice_head(n = 15) |>
  mutate(rule = paste0(lhs, "  \u2192  ", rhs))

p_top <- ggplot(top, aes(x = lift, y = reorder(rule, lift))) +
  geom_col(aes(fill = confidence), width = 0.7) +
  geom_vline(xintercept = 1, linetype = "dashed", colour = "grey40") +
  geom_text(aes(label = sprintf("x%.1f", lift)), hjust = -0.15, size = 3.5) +
  scale_fill_gradient(low = "#f2c9a1", high = "#b3541e", labels = percent,
                      name = "Confidence") +
  scale_x_continuous(expand = expansion(mult = c(0, 0.1))) +
  labs(
    title = "Strongest product associations (top 15 by lift)",
    subtitle = "Lift = how many times more likely than chance the products are bought together",
    x = "Lift", y = NULL
  )
ggsave(file.path(config$figures_dir, "top_rules.png"), p_top,
       width = 11, height = 7, dpi = 150, bg = "white")

# 3. Network of the top rules ------------------------------------------------
# One edge per (LHS item -> RHS item) pair, weighted by the best lift.
edges <- kept_df |>
  arrange(desc(lift)) |>
  slice_head(n = config$top_n_rules) |>
  tidyr::separate_rows(lhs, sep = " \\+ ") |>
  group_by(from = lhs, to = rhs) |>
  summarise(lift = max(lift), support = max(support), .groups = "drop")

graph <- as_tbl_graph(edges, directed = TRUE) |>
  mutate(degree = centrality_degree(mode = "all"))

set.seed(42)
p_network <- ggraph(graph, layout = "fr") +
  geom_edge_link(aes(edge_width = lift, edge_alpha = lift),
                 arrow = arrow(length = unit(2.5, "mm"), type = "closed"),
                 end_cap = circle(4, "mm"), colour = "#2f6f8f") +
  geom_node_point(aes(size = degree), colour = "#c8743a") +
  geom_node_text(aes(label = name), repel = TRUE, size = 3.6) +
  scale_edge_width(range = c(0.4, 2), name = "Lift") +
  scale_edge_alpha(range = c(0.35, 0.9), guide = "none") +
  scale_size(range = c(2, 7), name = "Connections") +
  labs(title = sprintf("How the products of the top %d rules connect", config$top_n_rules),
       subtitle = "Arrow: \"customers who buy A also buy B\"") +
  theme_void(base_size = 13) +
  theme(plot.margin = margin(10, 10, 10, 10))
ggsave(file.path(config$figures_dir, "rules_network.png"), p_network,
       width = 10, height = 8, dpi = 150, bg = "white")

cat("Figures written to", config$figures_dir, "\n")
