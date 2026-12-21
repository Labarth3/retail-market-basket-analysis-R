# Retail Market Basket Analysis in R

[![R pipeline](https://github.com/Labarth3/retail-market-basket-analysis-R/actions/workflows/r-pipeline.yml/badge.svg)](https://github.com/Labarth3/retail-market-basket-analysis-R/actions/workflows/r-pipeline.yml)

**Which products do customers buy together, and how can a store use it?**

This project analyses **9,835 real supermarket baskets** with association
rule mining (the Apriori algorithm) and turns the strongest patterns into
retail recommendations: store layout, product bundles and cross-selling.

📄 **Full report:** [labarth3.github.io/retail-market-basket-analysis-R](https://labarth3.github.io/retail-market-basket-analysis-R/)
(source: [`reports/report.Rmd`](reports/report.Rmd), rendered to [`docs/index.html`](docs/index.html))

![Strongest product associations](figures/top_rules.png)

---

## Table of contents

1. [The idea in 30 seconds](#the-idea-in-30-seconds)
2. [Key results](#key-results)
3. [Business recommendations](#business-recommendations)
4. [Data](#data)
5. [Method](#method)
6. [How to run it](#how-to-run-it)
7. [Project structure](#project-structure)
8. [Limitations and next steps](#limitations-and-next-steps)

---

## The idea in 30 seconds

Every shopping basket is a list of products. If many baskets that contain
**liquor** also contain **bottled beer**, we can write a *rule*:

> {liquor} → {bottled beer}

Three numbers tell us whether a rule is worth acting on:

| Metric | Question it answers | Example (liquor → bottled beer) |
|---|---|---|
| **Support** | How often does the pair appear at all? | 0.47% of all baskets (46 baskets) |
| **Confidence** | When A is bought, how often is B bought too? | 42% of liquor baskets contain beer |
| **Lift** | Is that more than chance? (1 = no link) | **5.2×** more likely than for an average basket |

Lift is the key metric: very popular products such as whole milk appear
"with" everything, so a high confidence alone can be misleading.

## Key results

| | |
|---|---|
| Baskets analysed | 9,835 |
| Product categories | 169 |
| Median basket size | 3 products (22% of baskets contain a single product) |
| Rules mined (non-redundant) | 775 |
| Rules kept (lift ≥ 2, ≥ 30 baskets, statistically significant) | 592 |

**Findings**

- **Staples drive traffic.** Whole milk is in 25.6% of baskets, other
  vegetables in 19.3%, rolls/buns in 18.4%.
- **Liquor → bottled beer** is the strongest association (lift 5.2).
- **"Cooking from scratch" trips.** Herbs, beef, onions or rice in the
  basket make root vegetables 3.8 to 4.9 times more likely.
- **Fresh dairy + fruit cluster.** Butter, curd, whipped/sour cream, yogurt
  and tropical fruit reinforce each other (lift 3.9 to 4.5).

| If the basket contains | it also tends to contain | Confidence | Lift | Baskets |
|---|---|---:|---:|---:|
| liquor | bottled beer | 42% | 5.24 | 46 |
| herbs + whole milk | root vegetables | 54% | 4.95 | 41 |
| herbs + other vegetables | root vegetables | 50% | 4.59 | 38 |
| butter + other vegetables + yogurt | tropical fruit | 48% | 4.54 | 30 |
| beef + tropical fruit | root vegetables | 49% | 4.53 | 37 |
| curd + tropical fruit + whole milk | yogurt | 61% | 4.37 | 39 |
| herbs | root vegetables | 43% | 3.96 | 69 |

The complete list is in [`outputs/rules_filtered.csv`](outputs/rules_filtered.csv).

<p align="center">
  <img src="figures/rules_network.png" width="80%" alt="Network of the top 25 rules">
</p>

## Business recommendations

| Pattern | Suggested action |
|---|---|
| Liquor → bottled beer | Place beer next to the spirits aisle; "party" bundle (spirits + beer + soda). |
| Herbs, beef, onions, rice → root vegetables | Recipe displays and meal kits (e.g. stew: beef + root vegetables + herbs); put fresh herbs inside the vegetable section. |
| Dairy ↔ tropical fruit | Cross-merchandise fruit in the dairy aisle; "breakfast" bundle (yogurt + fruit). |
| Whole milk in 1 basket out of 4 | Keep milk at the back of the store so shoppers pass complementary products; no need to discount a product that already brings traffic. |
| 22% single-product baskets | "Customers also buy" suggestions at checkout, on receipts or in the app, based on the one-product rules. |

## Data

The **Groceries** dataset ships with the R package
[`arules`](https://cran.r-project.org/package=arules): 30 days of real
point-of-sale transactions from a local grocery outlet, with products grouped
into 169 categories (Hahsler, Hornik & Reutterer, 2006). It is public and
anonymous: no customers, prices or dates, only which products were bought
together.

The first script exports it to `data/raw/groceries.csv` (one basket per line,
products separated by commas). **To analyse your own data**, replace that file
with a file in the same format and run the pipeline again.

## Method

1. **Import and clean** (`R/01_import_clean.R`): read the baskets, normalise
   product names, remove duplicates inside a basket and empty baskets.
2. **Explore** (`R/02_eda.R`): product frequencies and basket sizes.
3. **Mine rules** (`R/03_apriori_rules.R`): Apriori with support ≥ 0.3%
   (≈ 30 baskets) and confidence ≥ 40%, rules of 2 to 4 products; redundant
   rules are removed.
4. **Filter** (`R/04_rules_filtering.R`): keep rules with lift ≥ 2, at least
   30 baskets and a significant **Fisher exact test** (α = 0.05, Bonferroni
   correction for testing many rules at once).
5. **Visualise** (`R/05_visualization.R`): charts in `figures/`.
6. **Report** (`reports/report.Rmd`): narrative HTML report.

All thresholds live in one place: [`R/config.R`](R/config.R).

## How to run it

**Requirements:** a recent [R](https://cran.r-project.org/) (4.5 or newer recommended, so that the latest `arules` installs directly) and, for the HTML
report, [Pandoc](https://pandoc.org/) (bundled with RStudio).

```bash
git clone https://github.com/Labarth3/retail-market-basket-analysis-R.git
cd retail-market-basket-analysis-R

Rscript R/00_setup.R          # install the R packages (once)
Rscript run_all.R             # run the analysis (a few seconds)
Rscript run_all.R --report    # same, and rebuild docs/index.html

Rscript -e 'testthat::test_dir("tests/testthat")'   # check the results
```

In RStudio: open the folder as a project, make sure the working directory is
the project root, then run `source("run_all.R")`.

Every push is re-run from scratch by
[GitHub Actions](.github/workflows/r-pipeline.yml), which also runs the tests.

## Project structure

```
.
├── R/
│   ├── config.R              # paths, thresholds, helper functions
│   ├── 00_setup.R            # package installation
│   ├── 01_import_clean.R     # baskets -> transactions
│   ├── 02_eda.R              # product frequencies, basket sizes
│   ├── 03_apriori_rules.R    # Apriori + redundancy removal
│   ├── 04_rules_filtering.R  # lift / count / Fisher test filter
│   └── 05_visualization.R    # charts
├── run_all.R                 # runs the whole pipeline
├── reports/report.Rmd        # full written report
├── docs/index.html           # rendered report (GitHub Pages)
├── figures/                  # charts used in the README and report
├── outputs/                  # CSV results (rules, frequencies, summary)
├── tests/testthat/           # automated checks
└── data/                     # generated on first run, not versioned
```

## Limitations and next steps

- **Association is not causation**: a rule shows co-occurrence, not that
  promoting A will sell B. Recommendations should be tested (A/B test on a
  few stores).
- **One store, one month, no prices**: seasonality and margins are unknown,
  so rules cannot be ranked by profit. Adding prices would allow a
  revenue-weighted lift.
- **Aggregated categories** ("other vegetables") make some rules less
  specific than product-level data would.

## Tools

R · arules · dplyr · ggplot2 · ggraph · R Markdown · testthat · GitHub Actions

## Author

**Rayan Belharat**, [GitHub @Labarth3](https://github.com/Labarth3)

*Data reference: Hahsler, M., Hornik, K., & Reutterer, T. (2006).
Implications of probabilistic data modeling for mining association rules.
In* From Data and Information Analysis to Knowledge Engineering *(pp.
598–605). Springer.*
