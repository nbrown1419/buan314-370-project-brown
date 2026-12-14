# 00_run_all.R
# Master script: runs every numbered script in order.
# Open "BUAN-314 Final Project.Rproj" in RStudio, then run:
#   source("scripts/00_run_all.R")

scripts <- c(
  "scripts/01_download_data.R",
  "scripts/02_audit_raw_data.R",
  "scripts/03_clean_data.R",
  "scripts/04_write_codebook.R",
  "scripts/05_validate_data.R",
  "scripts/06_explore.R",
  "scripts/07_figure_style.R",
  "scripts/08_figures.R",
  "scripts/09_report_data.R",
  "scripts/10_predictor_candidates.R",
  "scripts/11_model_data.R",
  "scripts/12_model_score.R",
  "scripts/13_model_pass.R",
  "scripts/14_case_predictions.R"
)

for (s in scripts) {
  message("==== Running ", s, " ====")
  source(s, local = new.env())
}
message("All scripts finished.")
