# The results of Scheuch & Voigt (2026), "From Concept to Factor: The
# Construction Premium" (working paper), that lecture 15 shows. The files are
# small extracts of the aggregate results of the paper's replication package
# (data/analysis): no stock-level data. Students do not run this script: the
# files are part of the repository. Run it only after a new version of the
# paper, then commit the new files.
#
# From the repository root, with the replication package next to this
# repository: uvr run data-raw/construction_premium.R

library(tidyverse)
library(nanoparquet)

paper_results <- "../apt-and-nse/data/analysis"

# The common construction premium of each choice: posterior mean and standard
# deviation, in CAPM alpha per year relative to the average choice of its
# decision
theta <- read_parquet(file.path(paper_results, "theta.parquet"))
construction_premia <- theta |>
  filter(parameter == "common effect") |>
  select(decision, choice, mean_pa, sd_pa)

# Out of sample: the factors of each characteristic sorted every month into
# ten groups by their posterior construction premium, CAPM alphas in percent
# per year relative to the average factor, before costs ("before costs") and
# after half the quoted spread ("net 1")
construction_sort <- read_parquet(
  file.path(paper_results, "construction_sort.parquet")
) |>
  filter(measure %in% c("before costs", "net 1")) |>
  select(
    portfolio,
    measure,
    capm_alpha_pa,
    capm_t_statistic,
    microcap_share,
    turnover
  )

# Facts about the model and the sort: the number of characteristics, the
# number of factors (paths) of each, the months of the out-of-sample sort and
# the share of the quoted half-spread at which the high-minus-low difference
# breaks even
n_characteristics <- sum(theta$parameter == "concept alpha")
n_paths <- nrow(read_parquet(
  file.path(paper_results, "paths.parquet"),
  col_select = "concept"
))
sort_months <- read_parquet(
  file.path(paper_results, "construction_portfolios.parquet"),
  col_select = "date"
)$date
break_even <- read_parquet(file.path(paper_results, "break_even.parquet")) |>
  filter(comparison == "construction") |>
  pull(break_even)
construction_facts <- tibble(
  n_characteristics = n_characteristics,
  paths_per_characteristic = n_paths / n_characteristics,
  sort_start = min(sort_months),
  sort_end = max(sort_months),
  break_even = break_even
)

write_parquet(construction_premia, "data/construction_premia.parquet")
write_parquet(construction_sort, "data/construction_sort.parquet")
write_parquet(construction_facts, "data/construction_facts.parquet")
