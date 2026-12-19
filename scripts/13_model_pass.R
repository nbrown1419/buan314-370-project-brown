# 13_model_pass.R
# Statement 2, classification model: a linear probability model, i.e. an
# ordinary linear regression of the 0/1 target `pass_no_p1` on the predictors
# the analyst chose (documentation/model_plan.md), fitted on every row of the
# model file. No other kind of model, no split, no automatic variable choice,
# no transformation. Predicted probabilities are kept exactly as the
# regression gives them: not trimmed, rounded or capped, so some may fall
# below 0 or above 1. A prediction of 0.5 or more counts as a yes.
#
# Target: `pass_no_p1` already exists as a 0/1 column (03_clean_data.R,
# step 17): 1 = the inspection found no Priority 1 violation, 0 = at least one.
# Its coding is in documentation/codebook.md ("How the 0 and 1 variables are
# coded"). It is not created again here; the script checks the coding instead.
#
# Predictors and comparison groups are the same as the score model
# (12_model_score.R): prev_score (number), prev_pass_no_p1 (0/1), risk_level
# (categories, compared with Level 1), month (categories, compared with
# January; no December rows), ward (categories, compared with Ward 1; missing
# ward is its own "(no ward)" group, inside this script only).
#
# Reads:  data/processed/model_training_2026.rds (1,087 rows)
# Writes: output/tables/model_pass_estimates.csv
#         output/tables/model_pass_predictions.csv (actual 0/1 and predicted probability per inspection)
#         output/tables/model_pass_fit.csv
#         output/tables/model_pass_equation.txt
#         output/tables/model_pass_confusion.csv
#         output/figures/model_pass_predicted_by_actual.png / .pdf

source("scripts/figure_style.R")
suppressPackageStartupMessages(library(dplyr))

dat <- readRDS(file.path("data", "processed", "model_training_2026.rds"))
n_file <- nrow(dat)
NO_WARD <- "(no ward)"
CUTOFF <- 0.5

# The target's coding, checked against the column it is built from.
stopifnot(all(dat$pass_no_p1 %in% c(0L, 1L)),
          all(dat$pass_no_p1 == as.integer(dat$n_priority1 == 0)))

md <- dat %>%
  mutate(risk_level = factor(as.character(risk_level), levels = c("1", "2", "3")),
         month = factor(month, levels = sort(unique(month))),
         ward = factor(ifelse(is.na(ward), NO_WARD, as.character(ward)),
                       levels = c(as.character(1:13), NO_WARD)))
stopifnot(levels(md$risk_level)[1] == "1", levels(md$month)[1] == "1", levels(md$ward)[1] == "1")

fit <- lm(pass_no_p1 ~ prev_score + prev_pass_no_p1 + risk_level + month + ward, data = md)
n_used <- nobs(fit)
p_hat <- fitted(fit)            # untouched: not trimmed, rounded or capped
y <- md$pass_no_p1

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
grp_n <- function(t) {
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
write.csv(est, file.path("output", "tables", "model_pass_estimates.csv"), row.names = FALSE, na = "")

# ---- fitted equation -------------------------------------------------------------------
b <- coef(fit)
sgn <- function(x) paste0(if (x < 0) " - " else " + ", formatC(abs(x), format = "f", digits = 4))
ind <- function(t) {
  if (grepl("^risk_level", t)) return(paste0("[risk_level = ", sub("risk_level", "", t), "]"))
  if (grepl("^month", t)) return(paste0("[month = ", sub("month", "", t), "]"))
  if (grepl("^ward", t)) return(paste0("[ward = ", sub("ward", "", t), "]"))
  t
}
equation <- c(
  "Fitted equation, linear probability model (scripts/13_model_pass.R)",
  paste0("Target: pass_no_p1 (1 = no Priority 1 violation). Rows used: ", n_used, " of ", n_file,
         " (data/processed/model_training_2026.rds)"),
  "[x = k] is 1 when the inspection is in that group and 0 otherwise.",
  "Comparison groups (all indicators 0): risk_level 1, month 1 (January), Ward 1.",
  "",
  paste0("predicted probability of no Priority 1 violation = ", formatC(b[[1]], format = "f", digits = 4)),
  paste0("    ", vapply(names(b)[-1], function(t) paste0(sgn(b[[t]]), " x ", ind(t)), "")))
writeLines(equation, file.path("output", "tables", "model_pass_equation.txt"))

# ---- fit, range of predictions, classification --------------------------------------
r2 <- summary(fit)$r.squared
below0 <- sum(p_hat < 0); above1 <- sum(p_hat > 1)
pred_yes <- as.integer(p_hat >= CUTOFF)
conf <- table(predicted = factor(pred_yes, levels = c(1, 0)), actual = factor(y, levels = c(1, 0)))
correct <- sum(diag(conf))
n_yes <- sum(y == 1); n_no <- sum(y == 0)
majority <- if (n_yes >= n_no) "1 (no Priority 1 violation)" else "0 (at least one Priority 1 violation)"
majority_n <- max(n_yes, n_no)

conf_tab <- tibble(
  predicted = c("Yes (1): probability 0.5 or more", "No (0): probability below 0.5", "Total"),
  actual_yes = c(conf["1", "1"], conf["0", "1"], n_yes),
  actual_no = c(conf["1", "0"], conf["0", "0"], n_no),
  total = c(sum(conf["1", ]), sum(conf["0", ]), n_used))
write.csv(conf_tab, file.path("output", "tables", "model_pass_confusion.csv"), row.names = FALSE)

pct <- function(k, n) sprintf("%.1f%%", 100 * k / n)
fit_tab <- tibble(
  measure = c("Rows in the model file", "Rows used", "Rows left out for missing values",
              "Estimated terms (including intercept)", "R-squared",
              "Smallest predicted probability", "Largest predicted probability",
              "Predictions below 0", "Predictions above 1",
              "Cutoff for a predicted yes",
              "Classified correctly (cutoff 0.5)",
              "Correct by always guessing the more common category",
              "More common category",
              "Share of yes rows in the data (actual)", "Average predicted probability",
              "Comparison groups"),
  value = c(n_file, n_used, n_file - n_used, length(b), sprintf("%.4f", r2),
            sprintf("%.4f", min(p_hat)), sprintf("%.4f", max(p_hat)),
            paste0(below0, " of ", n_used, " (", pct(below0, n_used), ")"),
            paste0(above1, " of ", n_used, " (", pct(above1, n_used), ")"),
            CUTOFF,
            paste0(correct, " of ", n_used, " (", pct(correct, n_used), ")"),
            paste0(majority_n, " of ", n_used, " (", pct(majority_n, n_used), ")"),
            majority,
            paste0(n_yes, " of ", n_used, " (", sprintf("%.4f", n_yes / n_used), ")"),
            sprintf("%.4f", mean(p_hat)),
            "risk_level 1, month 1 (January), Ward 1"))
write.csv(fit_tab, file.path("output", "tables", "model_pass_fit.csv"), row.names = FALSE)
stopifnot(abs(mean(p_hat) - mean(y)) < 1e-10)   # holds for any linear regression with an intercept

# ---- figure: predicted probability for actual yes and actual no rows ------------------
suppressPackageStartupMessages(library(ggplot2))
pd <- tibble(p = p_hat, actual = fig_label("pass_no_p1", y))
# The same numbers as a table (one row per inspection, no IDs), for the interactive report.
write.csv(data.frame(actual = y, predicted = p_hat), file.path("output", "tables", "model_pass_predictions.csv"), row.names = FALSE)
counts <- table(pd$actual)
levels(pd$actual) <- paste0("Actual: ", levels(pd$actual), " (n = ", counts[levels(pd$actual)], ")")
cols <- setNames(fig_colors("pass_no_p1"), levels(pd$actual))
fmt_n <- format(n_used, big.mark = ",")
p1 <- ggplot(pd, aes(x = p, fill = actual)) +
  geom_histogram(binwidth = 0.025, boundary = 0, colour = "white", linewidth = 0.2) +
  geom_vline(xintercept = CUTOFF, colour = fig_ink[["text"]], linewidth = 0.5, linetype = "dashed") +
  geom_vline(xintercept = c(0, 1), colour = fig_ink[["text_muted"]], linewidth = 0.4, linetype = "dotted") +
  facet_wrap(~ actual, ncol = 1) +
  scale_fill_manual(values = cols, guide = "none") +
  scale_x_continuous(breaks = seq(-0.25, 1.25, 0.25)) +
  labs(title = "Predicted probability of no Priority 1 violation, by actual result",
       subtitle = paste0("Linear probability model. Dashed line: cutoff 0.5 (at or right of it = predicted yes). ",
                         "Dotted lines: 0 and 1.\nBins 0.025 wide. Probabilities are not capped."),
       x = "Predicted probability of no Priority 1 violation",
       y = "Inspections",
       caption = paste0("Source: City of Minneapolis, Food Inspections (downloaded 2 December 2026).\n",
                        "Ordinary linear regression on ", fmt_n, " routine restaurant inspections in 2026 ",
                        "with a previous routine inspection\n(data/processed/model_training_2026.rds).")) +
  theme_project(base_size = 12) +
  theme(strip.text = element_text(face = "bold", hjust = 0, margin = margin(t = 4, b = 6)),
        strip.clip = "off")
save_figure(p1, "model_pass_predicted_by_actual", width = 6.5, height = 5.5,
            formats = c("png", "pdf"), dpi = 300)

# ---- report ----------------------------------------------------------------------------
cat("\nRows in model file:", n_file, "| used:", n_used, "| left out:", n_file - n_used, "\n")
cat(sprintf("R-squared %.4f | smallest p %.4f | largest p %.4f | below 0: %d (%s) | above 1: %d (%s)\n",
            r2, min(p_hat), max(p_hat), below0, pct(below0, n_used), above1, pct(above1, n_used)))
cat("\nTwo-by-two table (rows predicted, columns actual):\n"); print(as.data.frame(conf_tab), row.names = FALSE)
cat(sprintf("\nCorrect: %d of %d (%s) | always guessing %s: %d of %d (%s)\n",
            correct, n_used, pct(correct, n_used), majority, majority_n, n_used, pct(majority_n, n_used)))
cat(sprintf("Share of yes rows: %d of %d = %.6f | average predicted probability = %.6f\n\n",
            n_yes, n_used, n_yes / n_used, mean(p_hat)))
print(as.data.frame(select(est, label, estimate, std_error, rows_in_group)), row.names = FALSE)
cat("\n"); writeLines(equation)
