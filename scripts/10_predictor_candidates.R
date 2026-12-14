# 10_predictor_candidates.R
# Evidence for candidate predictors of the two Statement 2 targets, before any
# model is fitted (nothing is fitted here). The analyst chooses the predictors.
#
# Rows: the training history named in Statement 2, the 2026 routine restaurant
# inspections (year == 2026). Their prev_score and prev_pass_no_p1 come from
# 2023-2025 inspections (03_clean_data.R, step 19). Nothing in the data is
# changed; rows with a missing value are left out only of the numbers that
# need that value, and the count behind every number is written beside it.
#
# Targets:  score (numeric) and pass_no_p1 (1 = no Priority 1 violation).
# Evidence: numeric candidates - Pearson correlation r with the target;
#           categorical candidates - the target's average in each group, the
#           gap between the highest and lowest group average, and eta (the
#           correlation ratio, 0 to 1: how much of the target's spread lines
#           up with the groups; for a 0/1 or numeric candidate eta = |r|).
# Checks:   associations between every pair of candidates (|r|, eta or
#           Cramer's V, all 0 to 1), flagged above 0.8.
#
# Reads:  data/processed/restaurant_inspections.rds
# Writes: output/tables/predictor_candidates_evidence.csv
#         output/tables/predictor_candidates_group_means.csv
#         output/tables/predictor_candidates_pairs.csv
#         output/tables/predictor_candidates_excluded.csv
#         output/tables/corr_matrix_training_2026.csv
#         output/tables/corr_rows_used_training_2026.csv
#
# Two correlation matrices exist. output/tables/corr_matrix.csv (06_explore.R)
# is an exploration result on all 4,663 inspections, 2023-2026. The one
# written here uses only the 1,242 training rows (2026) named in Statement 2,
# and is the one that belongs with the models.

suppressPackageStartupMessages(library(dplyr))

dat <- readRDS(file.path("data", "processed", "restaurant_inspections.rds"))
train <- filter(dat, year == 2026)
n_train <- nrow(train)
MISSING <- "(missing)"   # shown as its own group for the evidence only; not stored

targets <- c("score", "pass_no_p1")
# Candidate predictors named in Statement 2; all known when the inspection is scheduled.
cand <- tibble::tribble(
  ~variable,         ~kind,         ~known_when_scheduled,
  "prev_score",      "numeric",     "Yes: earlier inspection",
  "prev_pass_no_p1", "categorical (0/1)", "Yes: earlier inspection",
  "risk_level",      "categorical (ordered 1-3)", "Yes: set by the city from food preparation, not from inspection results (dictionary)",
  "month",           "categorical (1-12)", "Yes, if the inspection happens in the month it is scheduled for",
  "neighborhood",    "categorical (82 + missing)", "Yes: restaurant location",
  "ward",            "categorical (13 + missing)", "Yes: restaurant location")

as_group <- function(x) { x <- as.character(x); ifelse(is.na(x), MISSING, x) }

eta <- function(y, g) {            # correlation ratio of numeric y on groups g
  ok <- !is.na(y) & !is.na(g)
  y <- y[ok]; g <- g[ok]
  m <- ave(y, g)
  sqrt(sum((m - mean(y))^2) / sum((y - mean(y))^2))
}
cramers_v <- function(a, b) {
  tab <- table(a, b)
  chi <- suppressWarnings(chisq.test(tab, correct = FALSE)$statistic)
  as.numeric(sqrt(chi / (sum(tab) * (min(dim(tab)) - 1))))
}

evidence <- list(); group_means <- list()
for (tg in targets) for (i in seq_len(nrow(cand))) {
  v <- cand$variable[i]
  y <- train[[tg]]
  if (v == "prev_score") {
    ok <- !is.na(train[[v]])
    r <- cor(train[[v]][ok], y[ok])
    evidence[[length(evidence) + 1]] <- tibble(
      target = tg, candidate = v, kind = cand$kind[i],
      known_when_scheduled = cand$known_when_scheduled[i],
      measure = "Pearson r", value = round(r, 3), rows = sum(ok),
      highest_group = NA, highest_mean = NA, highest_n = NA,
      lowest_group = NA, lowest_mean = NA, lowest_n = NA, gap = NA)
    next
  }
  # Categorical: group averages. prev_pass_no_p1 rows with no earlier
  # inspection are left out (they have no previous result to group by);
  # neighborhood and ward keep their missing rows as a "(missing)" group.
  g <- if (v == "prev_pass_no_p1") as.character(train[[v]]) else as_group(train[[v]])
  ok <- !is.na(g)
  gm <- tibble(group = g[ok], y = y[ok]) %>%
    group_by(group) %>% summarise(n = n(), mean = mean(y), .groups = "drop")
  group_means[[length(group_means) + 1]] <- mutate(gm, target = tg, candidate = v, .before = 1) %>%
    mutate(mean = round(mean, 3))
  # For the gap, groups of fewer than 20 rows are left out (their averages
  # rest on too few inspections); eta uses every group.
  big <- filter(gm, n >= 20)
  hi <- big[which.max(big$mean), ]; lo <- big[which.min(big$mean), ]
  evidence[[length(evidence) + 1]] <- tibble(
    target = tg, candidate = v, kind = cand$kind[i],
    known_when_scheduled = cand$known_when_scheduled[i],
    measure = "eta (correlation ratio)", value = round(eta(y[ok], g[ok]), 3), rows = sum(ok),
    highest_group = hi$group, highest_mean = round(hi$mean, 3), highest_n = hi$n,
    lowest_group = lo$group, lowest_mean = round(lo$mean, 3), lowest_n = lo$n,
    gap = round(hi$mean - lo$mean, 3),
    groups_used_for_gap = paste0(nrow(big), " of ", nrow(gm), " groups (20 or more rows)"))
}
evidence <- bind_rows(evidence)
# Ordered or 0/1 candidates also get Pearson r (risk level as 1-3, month as 1-12).
extra_r <- bind_rows(lapply(targets, function(tg) bind_rows(lapply(
  c("prev_pass_no_p1", "risk_level", "month"), function(v) {
    x <- as.numeric(as.character(train[[v]])); ok <- !is.na(x)
    tibble(target = tg, candidate = v, pearson_r = round(cor(x[ok], train[[tg]][ok]), 3),
           pearson_rows = sum(ok))
  }))))
evidence <- left_join(evidence, extra_r, by = c("target", "candidate"))
write.csv(evidence, file.path("output", "tables", "predictor_candidates_evidence.csv"),
          row.names = FALSE, na = "")
write.csv(bind_rows(group_means), file.path("output", "tables", "predictor_candidates_group_means.csv"),
          row.names = FALSE)

# ---- pairs of candidates ------------------------------------------------------
num_of <- function(v) as.numeric(as.character(train[[v]]))
pair_value <- function(a, b) {
  is_cat <- function(v) v %in% c("month", "neighborhood", "ward")
  if (!is_cat(a) && !is_cat(b)) {          # both numeric or ordered/0-1: |r|
    x <- num_of(a); y <- num_of(b); ok <- !is.na(x) & !is.na(y)
    return(list("|Pearson r|", abs(cor(x[ok], y[ok])), sum(ok)))
  }
  if (is_cat(a) && is_cat(b)) {            # both categorical: Cramer's V
    x <- as_group(train[[a]]); y <- as_group(train[[b]])
    return(list("Cramer's V", cramers_v(x, y), length(x)))
  }
  numv <- if (is_cat(a)) b else a; catv <- if (is_cat(a)) a else b
  x <- num_of(numv); g <- as_group(train[[catv]]); ok <- !is.na(x)
  list("eta", eta(x[ok], g[ok]), sum(ok))
}
pairs <- t(combn(cand$variable, 2))
pairs <- bind_rows(lapply(seq_len(nrow(pairs)), function(k) {
  p <- pair_value(pairs[k, 1], pairs[k, 2])
  tibble(candidate_1 = pairs[k, 1], candidate_2 = pairs[k, 2], measure = p[[1]],
         value = round(p[[2]], 3), rows = p[[3]], above_0.8 = ifelse(p[[2]] > 0.8, "YES", ""))
}))
write.csv(pairs, file.path("output", "tables", "predictor_candidates_pairs.csv"), row.names = FALSE)

# ---- variables in the processed data not proposed, and why ------------------------
# r is left blank when the variable has one value in every training row
# (low_inspection_id and year), since no correlation exists then.
r_t <- function(v, tg) {
  x <- as.numeric(train[[v]])
  if (sd(x) == 0) return(NA_real_)
  round(cor(x, train[[tg]]), 3)
}
excluded <- tibble::tribble(
  ~variable, ~reason,
  "score", "Another version of the classification target; also the regression target",
  "pass_no_p1", "Another version of the regression target; also the classification target",
  "n_violations", "Not known when scheduled: counted at the inspection; score = 100 minus violation points",
  "n_priority1", "Not known when scheduled, and another version of pass_no_p1 (0 exactly when pass_no_p1 = 1)",
  "n_priority2", "Not known when scheduled: counted at the inspection",
  "n_priority3", "Not known when scheduled: counted at the inspection",
  "same_day_pair", "Not known when scheduled: flags a second inspection on the same day",
  "score_mismatch", "Not known when scheduled: data-quality flag on the inspection's own score",
  "low_inspection_id", "Not known when scheduled: data-quality flag on the inspection's own record (0 in every 2026 row)",
  "year", "Constant in the training rows (all 2026)",
  "inspection_id, facility_id", "Identifiers, not measurements",
  "inspection_datetime, inspection_date, week", "Finer versions of month; the statement names month") %>%
  mutate(r_with_score = sapply(variable, function(v) if (v %in% names(train) && is.numeric(train[[v]]) && v != "score") r_t(v, "score") else NA),
         r_with_pass_no_p1 = sapply(variable, function(v) if (v %in% names(train) && is.numeric(train[[v]]) && v != "pass_no_p1") r_t(v, "pass_no_p1") else NA),
         rows = n_train)
write.csv(excluded, file.path("output", "tables", "predictor_candidates_excluded.csv"),
          row.names = FALSE, na = "")

# ---- correlation matrix on the training rows ---------------------------------------
# The two targets and the candidates that can be written as numbers:
# prev_pass_no_p1 (0/1), risk_level as 1-3 (ordered) and month as 1-12.
# neighborhood and ward are categories with no order, so they cannot enter a
# Pearson matrix; their evidence is the eta and Cramer's V values above.
# Pairwise: pairs with prev_score or prev_pass_no_p1 use the 1,087 rows that
# have a previous inspection; the rows behind each pair are saved alongside.
cm_vars <- c("score", "pass_no_p1", "prev_score", "prev_pass_no_p1", "risk_level", "month")
cm <- sapply(cm_vars, function(v) as.numeric(as.character(train[[v]])))
r_train <- cor(cm, use = "pairwise.complete.obs")
n_train_mat <- crossprod(!is.na(cm))
write.csv(data.frame(variable = cm_vars, round(r_train, 3), check.names = FALSE),
          file.path("output", "tables", "corr_matrix_training_2026.csv"), row.names = FALSE)
write.csv(data.frame(variable = cm_vars, n_train_mat, check.names = FALSE),
          file.path("output", "tables", "corr_rows_used_training_2026.csv"), row.names = FALSE)

cat("Training rows (2026):", n_train, "; with a previous inspection:",
    sum(!is.na(train$prev_score)), "; neighborhood missing:", sum(is.na(train$neighborhood)),
    "; ward missing:", sum(is.na(train$ward)), "\n\n")
print(as.data.frame(select(evidence, target, candidate, measure, value, rows, pearson_r,
                           highest_group, highest_mean, highest_n, lowest_group, lowest_mean,
                           lowest_n, gap)), row.names = FALSE)
cat("\n"); print(as.data.frame(pairs), row.names = FALSE)
cat("\n"); print(as.data.frame(excluded), row.names = FALSE)
cat("\nCorrelation matrix, training rows (2026):\n"); print(round(r_train, 3))
cat("\nRows used for each pair:\n"); print(n_train_mat)
