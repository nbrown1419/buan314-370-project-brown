# 11_model_data.R
# Builds the rows the Statement 2 models are fitted on. Nothing is fitted here.
#
# Step 22: keep the 2026 inspections only. Statement 2 names 2026 as the
#          training history; 2023-2025 inspections only supply each
#          restaurant's previous result (already in prev_score and
#          prev_pass_no_p1, step 19). Anticipated in step 20.
# Step 23: drop the training rows with no previous routine inspection
#          (prev_score and prev_pass_no_p1 missing). Approved by the analyst
#          on 2026-12-13 ("Drop those rows"); both predictors are in the model
#          plan (documentation/model_plan.md).
# All 21 columns are kept, and no value is filled in or recoded. The 19 kept
# rows with no ward are left as they are; the models put them in their own
# "(no ward)" group (analyst's decision, 2026-12-13; 12_model_score.R).
#
# Reads:  data/processed/restaurant_inspections.rds
# Writes: data/processed/model_training_2026.rds and .csv
#         documentation/wrangling_log.md (its own section, rewritten each run)

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
})

dat <- readRDS(file.path("data", "processed", "restaurant_inspections.rds"))
commas <- function(x) format(x, big.mark = ",", trim = TRUE)

n0 <- nrow(dat)
s22 <- filter(dat, year == 2026)
n1 <- nrow(s22)
s23 <- filter(s22, !is.na(prev_score))
n2 <- nrow(s23)
stopifnot(!anyNA(s23$prev_pass_no_p1),          # the two are missing on the same rows
          ncol(s23) == ncol(dat))

saveRDS(s23, file.path("data", "processed", "model_training_2026.rds"))
write_csv(s23, file.path("data", "processed", "model_training_2026.csv"), na = "")

# ---- wrangling log: this script's own section --------------------------------------
# 03_clean_data.R rewrites the main table; this section sits below it and is
# replaced on every run, so running the scripts again never duplicates it.
log_path <- file.path("documentation", "wrangling_log.md")
log <- readLines(log_path, warn = FALSE)
HEAD <- "## Model training file (`scripts/11_model_data.R`)"
cut <- grep(HEAD, log, fixed = TRUE)
if (length(cut)) log <- log[seq_len(cut - 1)]
while (length(log) && log[length(log)] == "") log <- log[-length(log)]
section <- c(
  "", HEAD, "",
  paste0("_Written by `scripts/11_model_data.R`. Starts from the processed file ",
         "(`data/processed/restaurant_inspections.rds`) and writes ",
         "`data/processed/model_training_2026.rds`; the processed file itself is unchanged._"),
  "",
  "| Step | Script | What changed | Why | Rows before | Rows after |",
  "|---|---|---|---|---|---|",
  paste0("| 22 | `scripts/11_model_data.R` | Kept the 2026 inspections only (removed ",
         commas(n0 - n1), " from 2023-2025). | Statement 2 names 2026 as the training history; ",
         "earlier years only supply each restaurant's previous result (step 19). | ",
         commas(n0), " | ", commas(n1), " |"),
  paste0("| 23 | `scripts/11_model_data.R` | Dropped the ", commas(n1 - n2),
         " inspections with no previous routine inspection (`prev_score` and `prev_pass_no_p1` missing). | ",
         "Analyst's decision, 2026-12-13: both are model predictors (documentation/model_plan.md). | ",
         commas(n1), " | ", commas(n2), " |"))
writeLines(c(log, section), log_path)

cat("Model training file: ", commas(n0), " -> ", commas(n1), " (2026) -> ", commas(n2),
    " (with a previous inspection); ", ncol(s23), " columns; ",
    commas(n_distinct(s23$facility_id)), " restaurants; ward missing in ",
    sum(is.na(s23$ward)), " rows.\n", sep = "")
