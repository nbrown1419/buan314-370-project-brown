# 14_case_predictions.R
# Predictions from both Statement 2 models for three cases the analyst chose
# (the decision-maker's questions). The models are fitted exactly as in
# 12_model_score.R and 13_model_pass.R (same rows, predictors and comparison
# groups); the script stops if the estimates differ from the saved ones.
# Predictions are reported as the models give them: not adjusted, rounded
# only for display in the printed table (the CSV keeps 4 decimals).
#
# Each case is checked against the data: a number outside the range seen in
# the model rows, or a category with no rows, is flagged, because the
# prediction then reaches beyond the data.
#
# Reads:  data/processed/model_training_2026.rds
#         output/tables/model_score_estimates.csv, model_pass_estimates.csv
# Writes: output/tables/model_case_predictions.csv
#         output/tables/model_case_worked_example.csv

suppressPackageStartupMessages(library(dplyr))

dat <- readRDS(file.path("data", "processed", "model_training_2026.rds"))
NO_WARD <- "(no ward)"
prep <- function(d) d %>%
  mutate(risk_level = factor(as.character(risk_level), levels = c("1", "2", "3")),
         month = factor(month, levels = as.character(1:11)),
         ward = factor(ifelse(is.na(ward), NO_WARD, as.character(ward)),
                       levels = c(as.character(1:13), NO_WARD)))
md <- prep(dat)
stopifnot(!anyNA(md$month))     # the 2026 rows run January to November

f_score <- lm(score ~ prev_score + prev_pass_no_p1 + risk_level + month + ward, data = md)
f_pass  <- lm(pass_no_p1 ~ prev_score + prev_pass_no_p1 + risk_level + month + ward, data = md)
same <- function(fit, file) {
  saved <- read.csv(file.path("output", "tables", file))
  all(abs(coef(fit) - saved$estimate) < 1e-9)   # the estimates tables hold full precision
}
stopifnot(same(f_score, "model_score_estimates.csv"), same(f_pass, "model_pass_estimates.csv"))

cases <- tibble::tribble(
  ~case, ~description,                                          ~prev_score, ~prev_pass_no_p1, ~risk_level, ~month, ~ward,
  1L,    "Typical full-service restaurant",                     94,          1L,               "1",         7L,     "7",
  2L,    "Restaurant that had problems last time",              80,          0L,               "1",         8L,     "4",
  3L,    "Low-risk restaurant with a perfect last inspection",  100,         1L,               "3",         3L,     "12")

# ---- range check against the model rows ----------------------------------------------
rng <- range(md$prev_score)
check <- function(k) {
  cs <- cases[k, ]
  notes <- c(
    if (cs$prev_score < rng[1] || cs$prev_score > rng[2])
      sprintf("prev_score %s outside the data (%s to %s)", cs$prev_score, rng[1], rng[2]),
    if (!cs$prev_pass_no_p1 %in% md$prev_pass_no_p1) "prev_pass_no_p1 value not in the data",
    if (sum(md$risk_level == cs$risk_level) == 0) "risk_level has no rows",
    if (sum(as.character(md$month) == as.character(cs$month)) == 0) "month has no rows",
    if (sum(md$ward == cs$ward) == 0) "ward has no rows")
  if (length(notes)) paste(notes, collapse = "; ") else "None: every value is inside the data"
}
rows_like <- function(k) {      # model rows with this case's three category values together
  cs <- cases[k, ]
  sum(md$risk_level == cs$risk_level & as.character(md$month) == as.character(cs$month) & md$ward == cs$ward)
}

nd <- prep(cases %>% mutate(risk_level = as.integer(risk_level)))
pred_score <- predict(f_score, newdata = nd)
pred_pass  <- predict(f_pass, newdata = nd)

out <- cases %>%
  mutate(predicted_score_points = round(pred_score, 4),
         predicted_probability_no_p1 = round(pred_pass, 4),
         predicted_yes_at_0.5 = ifelse(pred_pass >= 0.5, "Yes", "No"),
         outside_data = vapply(seq_len(n()), check, ""),
         rows_same_ward = vapply(ward, function(w) sum(md$ward == w), 1L),
         rows_same_risk_level = vapply(risk_level, function(r) sum(md$risk_level == r), 1L),
         rows_same_month = vapply(month, function(m) sum(as.character(md$month) == as.character(m)), 1L),
         rows_same_risk_month_ward = vapply(seq_len(n()), rows_like, 1L),
         prev_score_range_in_data = paste(rng, collapse = " to "))
write.csv(out, file.path("output", "tables", "model_case_predictions.csv"), row.names = FALSE)

# ---- worked example: case 2, both models -----------------------------------------------
X <- model.matrix(~ prev_score + prev_pass_no_p1 + risk_level + month + ward, data = nd)
k <- 2
on <- colnames(X)[X[k, ] != 0 | colnames(X) == "prev_pass_no_p1"]
worked <- bind_rows(lapply(list(score = f_score, pass = f_pass), function(f) {
  b <- coef(f)[on]
  tibble(term = on, value = X[k, on], coefficient = round(b, 4),
         contribution = round(b * X[k, on], 4), running_total = round(cumsum(b * X[k, on]), 4))
}), .id = "model") %>% mutate(case = k, .before = 1)
stopifnot(abs(sum(coef(f_score)[on] * X[k, on]) - pred_score[k]) < 1e-9,
          abs(sum(coef(f_pass)[on] * X[k, on]) - pred_pass[k]) < 1e-9)
write.csv(worked, file.path("output", "tables", "model_case_worked_example.csv"), row.names = FALSE)

print(as.data.frame(out), row.names = FALSE)
cat("\nWorked example, case 2:\n"); print(as.data.frame(worked), row.names = FALSE)
