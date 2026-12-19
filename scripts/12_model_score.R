# 12_model_score.R
# Statement 2, regression model: ordinary linear regression of `score` on the
# predictors the analyst chose (documentation/model_plan.md), fitted on every
# row of the model file. No split, no automatic variable choice, no
# transformation of any variable.
#
# Predictors and how they enter:
#   prev_score       number (points)
#   prev_pass_no_p1  number, 0/1 (1 = no Priority 1 violation last time)
#   risk_level       category; compared with Level 1. risk_level is stored as
#                    an ordered category, which R would otherwise enter as
#                    trend terms; it is entered here as plain categories, as
#                    the plan says (Level 1 = comparison group).
#   month            category; compared with month 1 (January). The 2026 rows
#                    run to 18 November, so month 12 has no rows and no estimate.
#   ward             category; compared with Ward 1 (the lowest ward number).
#                    Missing ward enters as its own group, "(no ward)"
#                    (analyst's decision, 2026-12-13). This group exists only
#                    inside this script; `ward` in the data files is unchanged.
#
# Reads:  data/processed/model_training_2026.rds (1,087 rows)
# Writes: output/tables/model_score_estimates.csv
#         output/tables/model_score_predictions.csv (actual, predicted and error per inspection)
#         output/tables/model_score_fit.csv
#         output/tables/model_score_equation.txt
#         output/tables/model_score_worked_examples.csv
#         output/figures/model_score_predicted_vs_actual.png / .pdf
#         output/figures/model_score_errors_vs_predicted.png / .pdf

source("scripts/figure_style.R")
suppressPackageStartupMessages(library(dplyr))

dat <- readRDS(file.path("data", "processed", "model_training_2026.rds"))
n_file <- nrow(dat)
NO_WARD <- "(no ward)"

md <- dat %>%
  mutate(risk_level = factor(as.character(risk_level), levels = c("1", "2", "3")),
         month = factor(month, levels = sort(unique(month))),
         ward = factor(ifelse(is.na(ward), NO_WARD, as.character(ward)),
                       levels = c(as.character(1:13), NO_WARD)))
stopifnot(levels(md$risk_level)[1] == "1", levels(md$month)[1] == "1",
          levels(md$ward)[1] == "1")

fit <- lm(score ~ prev_score + prev_pass_no_p1 + risk_level + month + ward, data = md)

# Rows left out for missing values, and which variable caused it
model_vars <- c("score", "prev_score", "prev_pass_no_p1", "risk_level", "month", "ward")
missing_by_var <- sapply(model_vars, function(v) sum(is.na(md[[v]])))
n_used <- nobs(fit)
n_left_out <- n_file - n_used

# ---- estimates ---------------------------------------------------------------------
co <- summary(fit)$coefficients
term_label <- function(t) {
  if (t == "(Intercept)") return("Intercept (Level 1, January, Ward 1, prev_score = 0, prev_pass_no_p1 = 0)")
  if (t == "prev_score") return("prev_score (per point)")
  if (t == "prev_pass_no_p1") return("prev_pass_no_p1 = 1")
  if (grepl("^risk_level", t)) return(paste0("risk_level = ", sub("risk_level", "", t), " (vs Level 1)"))
  if (grepl("^month", t)) return(paste0("month = ", sub("month", "", t), " (vs January)"))
  if (grepl("^ward", t)) { w <- sub("ward", "", t)
    return(paste0(if (w == NO_WARD) "ward = (no ward)" else paste0("ward = ", w), " (vs Ward 1)")) }
  t
}
grp_n <- function(t) {         # rows in the group each category term describes
  if (grepl("^risk_level", t)) return(sum(md$risk_level == sub("risk_level", "", t)))
  if (grepl("^month", t)) return(sum(md$month == sub("month", "", t)))
  if (grepl("^ward", t)) return(sum(md$ward == sub("ward", "", t)))
  NA_integer_
}
est <- tibble(term = rownames(co), label = vapply(rownames(co), term_label, ""),
              # full precision: the reports round each number once, when they show it (rounding a
              # rounded value can be off by one in the last digit, e.g. t = 11.4953 -> 11.495 -> 11.49)
              estimate = unname(co[, 1]), std_error = unname(co[, 2]),
              t_value = unname(co[, 3]), p_value = unname(co[, 4]),
              rows_in_group = vapply(rownames(co), grp_n, 1L))
write.csv(est, file.path("output", "tables", "model_score_estimates.csv"), row.names = FALSE, na = "")

r2 <- summary(fit)$r.squared
adj_r2 <- summary(fit)$adj.r.squared
rmse <- sqrt(mean(residuals(fit)^2))
fit_tab <- tibble(
  measure = c("Rows in the model file", "Rows used", "Rows left out for missing values",
              "Estimated terms (including intercept)", "R-squared", "Adjusted R-squared",
              "Root mean squared error (points)", "Comparison group: risk_level",
              "Comparison group: month", "Comparison group: ward",
              "Months with no rows (no estimate)"),
  value = c(n_file, n_used, n_left_out, length(coef(fit)), round(r2, 4), round(adj_r2, 4),
            round(rmse, 3), "Level 1", "1 (January)", "Ward 1",
            paste(setdiff(1:12, as.integer(levels(md$month))), collapse = ", ")))
write.csv(fit_tab, file.path("output", "tables", "model_score_fit.csv"), row.names = FALSE)

# ---- fitted equation -------------------------------------------------------------------
b <- coef(fit)
sgn <- function(x) paste0(if (x < 0) " - " else " + ", formatC(abs(x), format = "f", digits = 4))
ind <- function(t) {
  if (grepl("^risk_level", t)) return(paste0("[risk_level = ", sub("risk_level", "", t), "]"))
  if (grepl("^month", t)) return(paste0("[month = ", sub("month", "", t), "]"))
  if (grepl("^ward", t)) return(paste0("[ward = ", sub("ward", "", t), "]"))
  t
}
eq_terms <- vapply(names(b)[-1], function(t) paste0(sgn(b[[t]]), " x ", ind(t)), "")
equation <- c(
  "Fitted equation, regression model (scripts/12_model_score.R)",
  paste0("Rows used: ", n_used, " of ", n_file, " (data/processed/model_training_2026.rds)"),
  "[x = k] is 1 when the inspection is in that group and 0 otherwise.",
  "Comparison groups (all indicators 0): risk_level 1, month 1 (January), Ward 1.",
  "",
  paste0("predicted score = ", formatC(b[[1]], format = "f", digits = 4)),
  paste0("    ", eq_terms))
writeLines(equation, file.path("output", "tables", "model_score_equation.txt"))

# ---- three worked examples ----------------------------------------------------------------
set.seed(314)
pick <- sort(sample(n_used, 3))
X <- model.matrix(fit)
worked <- bind_rows(lapply(pick, function(i) {
  # every term that is not zero, plus prev_pass_no_p1 even when it is 0
  x <- X[i, ]; on <- names(x)[x != 0 | names(x) == "prev_pass_no_p1"]
  parts <- b[on] * x[on]
  tibble(inspection_id = md$inspection_id[i],
         predictors = paste0("prev_score ", md$prev_score[i], ", prev_pass_no_p1 ", md$prev_pass_no_p1[i],
                             ", risk_level ", md$risk_level[i], ", month ", md$month[i],
                             ", ward ", md$ward[i]),
         term = on,
         value = as.numeric(x[on]), coefficient = round(b[on], 4),
         contribution = round(parts, 4),
         running_total = round(cumsum(parts), 4),
         predicted = round(sum(parts), 4), actual = md$score[i])
}))
stopifnot(all(abs(tapply(worked$predicted, worked$inspection_id, unique) -
                  fitted(fit)[pick][order(md$inspection_id[pick])]) < 1e-3))
write.csv(worked, file.path("output", "tables", "model_score_worked_examples.csv"), row.names = FALSE)

# ---- figures -----------------------------------------------------------------------------
suppressPackageStartupMessages(library(ggplot2))
pd <- tibble(actual = md$score, predicted = fitted(fit), error = residuals(fit))
# The same numbers as a table (one row per inspection, no IDs), for the interactive report.
write.csv(as.data.frame(pd), file.path("output", "tables", "model_score_predictions.csv"), row.names = FALSE)
fmt_n <- format(n_used, big.mark = ",")
cap <- paste0("Source: City of Minneapolis, Food Inspections (downloaded 2 December 2026).\n",
              "Ordinary linear regression on ", fmt_n, " routine restaurant inspections in 2026 ",
              "with a previous routine inspection\n",
              "(data/processed/model_training_2026.rds), one point per inspection. ",
              "Points overlap: scores are whole numbers.")
lims <- range(c(pd$actual, pd$predicted))
p1 <- ggplot(pd, aes(x = actual, y = predicted)) +
  geom_abline(slope = 1, intercept = 0, colour = fig_ink[["text_muted"]], linewidth = 0.5,
              linetype = "dashed") +
  geom_point(colour = fig_ink[["single"]], alpha = 0.35, size = 1.4) +
  coord_equal(xlim = lims, ylim = lims) +
  labs(title = "Predicted against actual inspection score",
       subtitle = paste0("Regression model; dashed line: predicted = actual. R-squared ",
                         sprintf("%.3f", r2), ", RMSE ", sprintf("%.2f", rmse), " points, n = ", fmt_n, "."),
       x = "Actual inspection score (points)", y = "Predicted inspection score (points)",
       caption = cap) +
  theme_project(base_size = 12)
save_figure(p1, "model_score_predicted_vs_actual", width = 6.5, height = 6.5,
            formats = c("png", "pdf"), dpi = 300)

p2 <- ggplot(pd, aes(x = predicted, y = error)) +
  geom_hline(yintercept = 0, colour = fig_ink[["text_muted"]], linewidth = 0.5, linetype = "dashed") +
  geom_point(colour = fig_ink[["single"]], alpha = 0.35, size = 1.4) +
  labs(title = "Prediction errors against predicted inspection score",
       subtitle = paste0("Regression model; error = actual minus predicted; dashed line: no error. n = ",
                         fmt_n, "."),
       x = "Predicted inspection score (points)", y = "Prediction error (points)",
       caption = cap) +
  theme_project(base_size = 12)
save_figure(p2, "model_score_errors_vs_predicted", width = 6.5, height = 4.5,
            formats = c("png", "pdf"), dpi = 300)

# ---- report ----------------------------------------------------------------------------
cat("\nRows in model file:", n_file, "| used:", n_used, "| left out for missing values:", n_left_out, "\n")
cat("Missing values by variable (before the (no ward) group):",
    paste(names(missing_by_var), sum(is.na(dat$ward)) * (names(missing_by_var) == "ward") +
            missing_by_var * (names(missing_by_var) != "ward"), sep = " = ", collapse = "; "), "\n")
cat(sprintf("R-squared %.4f | adjusted %.4f | RMSE %.3f points\n\n", r2, adj_r2, rmse))
print(as.data.frame(select(est, label, estimate, std_error, rows_in_group)), row.names = FALSE)
cat("\n"); writeLines(equation)
cat("\nWorked examples:\n"); print(as.data.frame(worked), row.names = FALSE)
