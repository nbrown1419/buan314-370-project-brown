# 17_interactive_data.R
# Builds, from the processed data, exactly the data each view of the interactive
# report needs (documentation/interactive_plan.md), and saves them as one data
# file for the page: docs/report_data.json.
#
# - One entry per view: figures 1-10, the correlation heat map and the explorer.
#   Each holds only the fields that view draws or shows on hover, as a list of
#   field names, their codebook labels, and one array of values per record.
# - Built from data/processed/restaurant_inspections.rds, not from the summary
#   tables, so the page and the tables are two independent routes to the same
#   numbers. The checks at the end compare them.
# - No identifiers of people: the processed data hold none (no names, no
#   InspectorComments). The restaurant ID is not written either: figure 5 needs
#   only to know which inspections belong to the same restaurant, so each
#   restaurant gets a plain number (1, 2, ...).
# - Nothing is sampled or rounded: counts are exact and averages and quartiles
#   keep full precision. Where records are summarized or left out, the
#   wrangling log says how (its section "Data for the interactive report").
#
# Reads:  data/processed/restaurant_inspections.rds, documentation/codebook.md
#         output/tables/model_score_predictions.csv, model_score_fit.csv (score model, Figures 4 and 14)
#         output/tables/model_pass_predictions.csv, model_pass_fit.csv (pass model, Figure 5)
#         output/tables/report_key_variables.csv, corr_matrix.csv, model_pass_confusion.csv,
#         model_case_predictions.csv, documentation/wrangling_log.md (Tables 1-6, copied)
#         output/tables/model_score_estimates.csv, model_pass_estimates.csv (the two fitted equations)
#         output/tables/fig*.csv, corr_matrix.csv   (only for the checks)
# Writes: docs/report_data.json
#         docs/index.html                         (only between PAGE DATA START and END: the same
#                                                 data plus every number in the page's text)
#         documentation/wrangling_log.md            (this script's own section)
#         output/tables/report_data_records.csv     (records per view, file size)
#         output/tables/report_data_checks.csv      (one number per view, both routes)
# Stops:  if any check differs.

suppressPackageStartupMessages({ library(dplyr); library(jsonlite) })

dat <- readRDS(file.path("data", "processed", "restaurant_inspections.rds"))
out_path <- file.path("docs", "report_data.json")
NO_NBHD  <- "(no neighborhood)"    # as in the figure tables
MIN_N    <- 30                     # neighborhood size cut-off used in figures 5-10 (eda_plan.md)
X_MIN5   <- 70                     # figure 5 axis starts at 70 (08_figures.R)
tab <- function(f) read.csv(file.path("output", "tables", f), check.names = FALSE, stringsAsFactors = FALSE)
d <- dat %>% mutate(neighborhood = ifelse(is.na(neighborhood), NO_NBHD, as.character(neighborhood)),
                    risk_level = as.integer(as.character(risk_level)))

# ---- Codebook labels -------------------------------------------------------------------
cb <- readLines(file.path("documentation", "codebook.md"), warn = FALSE)
h  <- grep("^\\| Name \\| Label \\|", cb)[1]
cb_rows <- cb[(h + 2):length(cb)]; cb_rows <- cb_rows[seq_len(which(!grepl("^\\|", cb_rows))[1] - 1)]
cbl <- do.call(rbind, lapply(cb_rows, function(r) {
  c <- trimws(strsplit(sub("^\\|", "", sub("\\|\\s*$", "", r)), " \\| ")[[1]])
  data.frame(name = gsub("`", "", c[1]), label = c[2], stringsAsFactors = FALSE) }))
# A variable with no label in the codebook keeps its name (the codebook leaves those labels to the analyst).
lab <- function(v) { l <- cbl$label[cbl$name == v]; if (length(l) && nzchar(l)) l else v }
# Fields that are counts made here, not codebook variables, are described in plain words.
derived <- c(inspections = "Number of routine inspections", restaurants = "Number of distinct restaurants",
             with_p1 = "Inspections with at least one Priority 1 violation",
             restaurant = "Restaurant number (same number = same restaurant)",
             score_row = "Inspection score (points), with scores below 70 in one row",
             after_p1_inspections = "Inspections after a Priority 1 violation",
             after_p1_with_p1 = "...of which with a Priority 1 violation again",
             after_none_inspections = "Inspections after an inspection without one",
             after_none_with_p1 = "...of which with a Priority 1 violation",
             no_earlier_inspections = "Inspections with no earlier routine inspection",
             no_earlier_with_p1 = "...of which with a Priority 1 violation",
             level1 = "Inspections at Risk Level 1", level2 = "Inspections at Risk Level 2", level3 = "Inspections at Risk Level 3",
             n = "Number of routine inspections", mean = "Mean score", median = "Median score",
             q1 = "First quartile", q3 = "Third quartile", min = "Lowest score", max = "Highest score",
             wlo = "Lower whisker", whi = "Upper whisker", below_70 = "Scores below 70 (off the axis)",
             variable = "Variable", r = "Pearson correlation", pairs = "Rows used",
             actual = "Actual inspection score (points)", predicted = "Predicted inspection score (points)",
             error = "Prediction error: actual minus predicted (points)",
             actual_pass = "Actual result: 1 = no Priority 1 violation, 0 = at least one",
             predicted_probability = "Predicted probability of no Priority 1 violation")
label_of <- function(f) if (f %in% names(derived)) derived[[f]] else lab(f)
view <- function(df, title, needs) {
  list(title = title, needs = needs, fields = names(df), labels = unname(vapply(names(df), label_of, "")),
       records = nrow(df), rows = unname(lapply(seq_len(nrow(df)), function(i) unname(as.list(df[i, , drop = FALSE])))))
}
share <- function(k, n) 100 * k / n

# ---- Figure 1: score distribution -------------------------------------------------------
v01 <- d %>% count(score, name = "inspections") %>% arrange(score)
s01 <- list(n = nrow(d), mean = mean(d$score), median = median(d$score),
            q1 = unname(quantile(d$score, 0.25)), q3 = unname(quantile(d$score, 0.75)),
            min = min(d$score), max = max(d$score))
# ---- Figure 2: inspections and restaurants per neighborhood -----------------------------
v02 <- d %>% group_by(neighborhood) %>%
  summarise(inspections = n(), restaurants = n_distinct(facility_id), .groups = "drop") %>% arrange(desc(inspections), neighborhood)
# ---- Figure 3: Priority 1 violations per inspection --------------------------------------
v03 <- d %>% count(n_priority1, name = "inspections") %>% arrange(n_priority1)
# ---- Figure 4: risk levels ----------------------------------------------------------------
v04 <- d %>% group_by(risk_level) %>% summarise(inspections = n(), restaurants = n_distinct(facility_id), .groups = "drop")
# ---- Figure 5: score by neighborhood -------------------------------------------------------
restaurant_no <- match(d$facility_id, sort(unique(d$facility_id)))
v05 <- d %>% group_by(neighborhood) %>%
  summarise(n = n(), median = median(score), mean = mean(score),
            q1 = unname(quantile(score, 0.25)), q3 = unname(quantile(score, 0.75)), min = min(score), max = max(score),
            wlo = min(score[score >= q1 - 1.5 * (q3 - q1)]), whi = max(score[score <= q3 + 1.5 * (q3 - q1)]),
            below_70 = sum(score < X_MIN5), .groups = "drop") %>% arrange(desc(median), desc(n), neighborhood)
v05i <- d %>% mutate(restaurant = restaurant_no, inspection_date = format(inspection_date)) %>%
  arrange(neighborhood, inspection_date, restaurant) %>%
  select(neighborhood, score, restaurant, inspection_date, n_priority1, risk_level)
# ---- Figure 6: share with a Priority 1 violation by neighborhood ----------------------------
v06 <- d %>% group_by(neighborhood) %>% summarise(inspections = n(), with_p1 = sum(pass_no_p1 == 0), .groups = "drop") %>%
  arrange(desc(share(with_p1, inspections)), desc(inspections), neighborhood)
# ---- Figure 7: risk-level mix by neighborhood ------------------------------------------------
v07 <- d %>% group_by(neighborhood) %>%
  summarise(inspections = n(), level1 = sum(risk_level == 1), level2 = sum(risk_level == 2), level3 = sum(risk_level == 3), .groups = "drop") %>%
  arrange(desc(share(level2 + level3, inspections)), desc(inspections), neighborhood)
# ---- Figure 8: score by Priority 1 result (scores below 70 in one row, as in the figure) -----
v08 <- d %>% mutate(score_row = ifelse(score < X_MIN5, "Below 70", as.character(score))) %>%
  count(score_row, pass_no_p1, name = "inspections") %>%
  tidyr::complete(score_row, pass_no_p1, fill = list(inspections = 0L)) %>%
  arrange(desc(suppressWarnings(as.numeric(score_row))), desc(pass_no_p1))
s08 <- d %>% group_by(pass_no_p1) %>% summarise(n = n(), mean = mean(score), median = median(score), .groups = "drop")
# ---- Figure 9: neighborhoods against the city, by year (neighborhoods with 30 or more) ------
big <- d %>% count(neighborhood) %>% filter(n >= MIN_N, neighborhood != NO_NBHD) %>% pull(neighborhood)
v09 <- d %>% filter(neighborhood %in% big) %>% group_by(neighborhood, year) %>%
  summarise(inspections = n(), with_p1 = sum(pass_no_p1 == 0), .groups = "drop") %>%
  tidyr::complete(neighborhood, year, fill = list(inspections = 0L, with_p1 = 0L)) %>% arrange(neighborhood, year)
s09 <- d %>% group_by(year) %>% summarise(inspections = n(), with_p1 = sum(pass_no_p1 == 0), .groups = "drop")
# ---- Figure 10: Priority 1 result by previous result -------------------------------------------
v10 <- d %>% group_by(neighborhood) %>%
  summarise(after_p1_inspections = sum(prev_pass_no_p1 %in% 0), after_p1_with_p1 = sum(prev_pass_no_p1 %in% 0 & pass_no_p1 == 0),
            after_none_inspections = sum(prev_pass_no_p1 %in% 1), after_none_with_p1 = sum(prev_pass_no_p1 %in% 1 & pass_no_p1 == 0),
            no_earlier_inspections = sum(is.na(prev_pass_no_p1)), no_earlier_with_p1 = sum(is.na(prev_pass_no_p1) & pass_no_p1 == 0),
            .groups = "drop") %>%
  filter(after_p1_inspections + after_none_inspections > 0) %>% arrange(neighborhood)
# ---- Correlation heat map (same variables and method as 06_explore.R) ---------------------------
cvars <- c("year", "month", "score", "pass_no_p1", "prev_score", "prev_pass_no_p1", "n_violations",
           "n_priority1", "n_priority2", "n_priority3", "same_day_pair", "score_mismatch", "low_inspection_id")
cmx <- sapply(cvars, function(v) as.numeric(as.character(dat[[v]])))
R <- suppressWarnings(cor(cmx, use = "pairwise.complete.obs"))
N <- crossprod(!is.na(cmx))
vhm <- expand.grid(i = seq_along(cvars), j = seq_along(cvars)) %>%
  transmute(variable = cvars[i], variable_2 = cvars[j], r = R[cbind(i, j)], pairs = N[cbind(i, j)])
derived[["variable_2"]] <- "Second variable"
# ---- Explorer: one record per inspection, the four fields it computes from -----------------------
vex <- d %>% select(neighborhood, year, pass_no_p1, score) %>% arrange(neighborhood, year, score)

# ---- Figure 4 (and 14): the score model's predictions, one per model row ----------------------
# Written by 12_model_score.R from the model fitted on data/processed/model_training_2026.rds;
# no IDs, full precision.
vms <- read.csv(file.path("output", "tables", "model_score_predictions.csv"))
fit_s <- read.csv(file.path("output", "tables", "model_score_fit.csv"), stringsAsFactors = FALSE)
sms <- list(n = nrow(vms), r_squared = as.numeric(fit_s$value[fit_s$measure == "R-squared"]),
            rmse = as.numeric(fit_s$value[fit_s$measure == "Root mean squared error (points)"]))

# ---- Figure 5: the pass model's predicted probabilities, one per model row -------------------
# Written by 13_model_pass.R from the linear probability model fitted on the same model file;
# no IDs, full precision, not capped.
vmp <- read.csv(file.path("output", "tables", "model_pass_predictions.csv"))
names(vmp) <- c("actual_pass", "predicted_probability")
fit_p <- read.csv(file.path("output", "tables", "model_pass_fit.csv"), stringsAsFactors = FALSE)
smp <- list(n = nrow(vmp), cutoff = as.numeric(fit_p$value[fit_p$measure == "Cutoff for a predicted yes"]),
            r_squared = as.numeric(fit_p$value[fit_p$measure == "R-squared"]))

# ---- Tables 1-6: the same tables as the static report, from the same files ---------------------
# Copied, not recomputed: Table 1 from 16_report_static.R's plain-text copy, Tables 2-4 from
# output/tables, Table 5 from the codebook and Table 6 from the wrangling log (steps 1-24, as in
# the static report; this script's own steps describe the page data and are left out).
t1 <- read.csv(file.path("output", "tables", "report_key_variables.csv"), stringsAsFactors = FALSE, check.names = FALSE)
t2 <- read.csv(file.path("output", "tables", "corr_matrix.csv"), stringsAsFactors = FALSE, check.names = FALSE)
if (nrow(t2) != length(cvars)) stop("corr_matrix.csv does not have the expected variables.", call. = FALSE)
t2 <- data.frame(variable = cvars, setNames(as.data.frame(as.matrix(t2[, -1])), cvars), check.names = FALSE)
t3 <- read.csv(file.path("output", "tables", "model_pass_confusion.csv"), stringsAsFactors = FALSE, check.names = FALSE)
t4 <- read.csv(file.path("output", "tables", "model_case_predictions.csv"), stringsAsFactors = FALSE, check.names = FALSE)
t4 <- t4[, c("case", "prev_score", "prev_pass_no_p1", "risk_level", "month", "ward", "predicted_score_points",
             "predicted_probability_no_p1", "predicted_yes_at_0.5", "rows_same_ward", "rows_same_risk_level",
             "rows_same_month", "rows_same_risk_month_ward")]
cells <- function(r) trimws(strsplit(sub("^\\|", "", sub("\\|\\s*$", "", r)), " \\| ")[[1]])
cbh <- grep("^\\| Name \\| Label \\|", cb)[1]
t5 <- do.call(rbind, lapply(cb_rows, function(r) as.data.frame(t(cells(r)), stringsAsFactors = FALSE)))
names(t5) <- c("name", "label", "type", "units", "allowed_values", "missing", "from", "transformation", "notes")
t5$name <- gsub("`", "", t5$name)
wl <- readLines(file.path("documentation", "wrangling_log.md"), warn = FALSE)
t6 <- do.call(rbind, lapply(grep("^\\| [0-9]+ \\|", wl, value = TRUE), function(r) { c <- cells(r); k <- length(c)
  data.frame(step = as.integer(c[1]), script = gsub("`|scripts/", "", c[2]), what = paste(c[3:(k - 3)], collapse = " | "),
             why = c[k - 2], rows_before = c[k - 1], rows_after = c[k], stringsAsFactors = FALSE) }))
t6 <- t6[t6$script != "17_interactive_data.R", ]
t6 <- t6[order(t6$step), ]

# ---- Fitted equations (Sections 5.1 and 5.2): every coefficient, full precision -----------------
eqs <- read.csv(file.path("output", "tables", "model_score_estimates.csv"), stringsAsFactors = FALSE)[, c("term", "estimate")]
eqp <- read.csv(file.path("output", "tables", "model_pass_estimates.csv"), stringsAsFactors = FALSE)[, c("term", "estimate")]

# ---- Assemble and write --------------------------------------------------------------------------
num <- function(df) df %>% mutate(across(where(is.factor), as.character))
views <- list(
  fig01 = c(view(v01, "Figure 1: score distribution", "one bar per score"), list(summary = s01)),
  fig02 = view(v02, "Figure 2: inspections and restaurants per neighborhood", "one row per neighborhood"),
  fig03 = view(v03, "Figure 3: Priority 1 violations per inspection", "one bar per number of violations"),
  fig04 = view(v04, "Figure 4: risk levels", "one bar per risk level"),
  fig05 = c(view(v05, "Figure 5: score by neighborhood", "one box per neighborhood"),
            list(inspections = view(v05i, "Figure 5: every inspection (dots and hover)", "one dot per inspection; same restaurant number = same restaurant"))),
  fig06 = view(v06, "Figure 6: share with a Priority 1 violation by neighborhood", "one point per neighborhood"),
  fig07 = view(v07, "Figure 7: risk-level mix by neighborhood", "one stacked bar per neighborhood"),
  fig08 = c(view(num(v08), "Figure 8: score by Priority 1 result", "one bar per score row and group"),
            list(groups = view(num(s08), "Figure 8: group means and medians", "one row per group"))),
  fig09 = c(view(v09, "Figure 9: neighborhoods against the city, by year", "one dot per neighborhood and year (neighborhoods with 30 or more inspections)"),
            list(city = view(s09, "Figure 9: city share by year", "one row per year"))),
  fig10 = view(v10, "Figure 10: Priority 1 result by previous result", "one row per neighborhood with a previous result"),
  heatmap = c(view(vhm, "Correlation heat map", "one cell per pair of variables (Pearson, pairwise)"),
              list(summary = list(variables = cvars,
                                  # axis labels as in 06_explore.R: the codebook label, or the name marked "(no label yet)"
                                 
                                  axis_labels = unname(vapply(cvars, function(v) { l <- cbl$label[cbl$name == v]
                                    if (length(l) && !is.na(l) && nzchar(l)) l else paste0(v, " (no label yet)") }, "")),
                                  rows = nrow(dat), rows_with_previous = sum(!is.na(dat$prev_score))))),
  model_score = c(view(vms, "Figures 4 and 14: score model, actual and predicted scores", "one point per inspection in the model file"),
                  list(summary = sms)),
  model_pass = c(view(vmp, "Figure 5: pass model, predicted probabilities by actual result", "one value per inspection in the model file; the page bins them 0.025 wide"),
                 list(summary = smp)),
  table1 = view(t1, "Table 1: key variables", "one row per variable (the analyst's descriptions; missing counts from the processed data)"),
  table2 = view(t2, "Table 2: correlation matrix", "one row per variable, as output/tables/corr_matrix.csv"),
  table3 = view(t3, "Table 3: pass model classification table", "as output/tables/model_pass_confusion.csv"),
  table4 = view(t4, "Table 4: both models' predictions for the three cases", "one row per case, as output/tables/model_case_predictions.csv"),
  table5 = view(t5, "Table 5: codebook", "one row per variable, as documentation/codebook.md"),
  table6 = view(t6, "Table 6: wrangling log", "one row per step, as documentation/wrangling_log.md (steps of this script left out)"),
  equation_score = view(eqs, "Section 5.1: fitted equation of the score model", "one row per estimated coefficient, as output/tables/model_score_estimates.csv"),
  equation_pass = view(eqp, "Section 5.2: fitted equation of the pass model", "one row per estimated coefficient, as output/tables/model_pass_estimates.csv"),
  explorer = view(vex, "Explorer: neighborhoods against the city, by year and size", "one record per inspection; the page computes counts, shares and medians")
)
out <- list(
  about = list(written_by = "scripts/17_interactive_data.R", source = "data/processed/restaurant_inspections.rds",
               inspections = nrow(dat), labels_from = "documentation/codebook.md (variables with no label keep their name)",
               no_neighborhood = NO_NBHD, plan = "documentation/interactive_plan.md"),
  views = views)
writeLines(toJSON(out, auto_unbox = TRUE, digits = NA, na = "null", null = "null"), out_path, useBytes = TRUE)
size <- file.size(out_path)

# ---- The same data, written into the page (docs/index.html, PAGE DATA block) ------------------
# The page must carry its own data, so this block is rewritten on every run. It also holds every
# number quoted in the page's text: the values the static report uses (report/static/numbers.tex,
# written by 16_report_static.R), in plain text, so text and figures can never disagree.
nt <- readLines(file.path("report", "static", "numbers.tex"), warn = FALSE)
nt <- regmatches(nt, regexec("^\\\\newcommand\\{\\\\([A-Za-z]+)\\}\\{(.*)\\}$", nt))
nt <- nt[lengths(nt) == 3]
numbers <- setNames(lapply(nt, function(m) gsub("--", "–", gsub("$-$", "−", m[3], fixed = TRUE), fixed = TRUE)),
                    vapply(nt, `[`, "", 2))
yr <- function(x) sub(".* ", "", x)            # last word of a date, e.g. "2 December 2026" -> "2026"
numbers$RefYearCity <- yr(numbers$DownloadDate)   # city page, retrieved on the download date
numbers$RefYearData <- yr(numbers$UpdateDate)     # data set, last updated
numbers$RefYearDict <- yr(numbers$DictVersion)    # data dictionary version
page_path <- file.path("docs", "index.html")
html <- readLines(page_path, warn = FALSE, encoding = "UTF-8")
used <- unique(unlist(regmatches(html, gregexpr('(?<=data-n=")[A-Za-z]+(?=")', html, perl = TRUE))))
missing <- setdiff(used, names(numbers))
if (length(missing)) stop("The page uses numbers with no value: ", paste(missing, collapse = ", "), call. = FALSE)
page_json <- toJSON(list(about = out$about, numbers = numbers[sort(used)], views = views),
                    auto_unbox = TRUE, digits = NA, na = "null", null = "null")
page_json <- gsub("</", "<\\/", page_json, fixed = TRUE)   # cannot end the <script> early
i <- grep("<!-- PAGE DATA START -->", html, fixed = TRUE); k <- grep("<!-- PAGE DATA END -->", html, fixed = TRUE)
if (length(i) != 1 || length(k) != 1 || i > k) stop("docs/index.html needs one PAGE DATA START and one PAGE DATA END marker.", call. = FALSE)
html <- c(html[seq_len(i)], '<script id="page-data" type="application/json">', page_json, "</script>", html[k:length(html)])
writeLines(html, page_path, useBytes = TRUE)
page_size <- file.size(page_path)

# ---- Records per view ------------------------------------------------------------------------------
rec <- data.frame(view = c("fig01", "fig02", "fig03", "fig04", "fig05", "fig05 (inspections)", "fig06", "fig07", "fig08",
                           "fig08 (groups)", "fig09", "fig09 (city)", "fig10", "heatmap", "model_score", "model_pass", "table1", "table2", "table3", "table4", "table5", "table6", "equation_score", "equation_pass", "explorer"),
                  records = c(nrow(v01), nrow(v02), nrow(v03), nrow(v04), nrow(v05), nrow(v05i), nrow(v06), nrow(v07),
                              nrow(v08), nrow(s08), nrow(v09), nrow(s09), nrow(v10), nrow(vhm), nrow(vms), nrow(vmp), nrow(t1), nrow(t2), nrow(t3), nrow(t4), nrow(t5), nrow(t6), nrow(eqs), nrow(eqp), nrow(vex)))
rec <- rbind(rec, data.frame(view = c("file size (bytes)", "numbers in the page text", "docs/index.html size (bytes)"),
                             records = c(size, length(used), page_size)))
write.csv(rec, file.path("output", "tables", "report_data_records.csv"), row.names = FALSE)

# ---- Checks: one number per view, from the data file and from output/tables --------------------------
j <- fromJSON(out_path, simplifyVector = FALSE)$views
col <- function(v, f) vapply(v$rows, function(r) { x <- r[[match(f, unlist(v$fields))]]; if (is.null(x)) NA_real_ else as.numeric(x) }, 0)
colc <- function(v, f) vapply(v$rows, function(r) as.character(r[[match(f, unlist(v$fields))]]), "")
f1 <- tab("fig01_score_distribution_summary.csv"); f6 <- tab("fig06_priority1_share_by_neighborhood.csv")
f9s <- tab("fig09_neighborhood_by_year_summary.csv"); f10s <- tab("fig10_priority1_by_previous_result_summary.csv")
f5 <- tab("fig05_score_by_neighborhood.csv"); f8 <- tab("fig08_score_by_priority1_result.csv"); cm <- tab("corr_matrix.csv")
kv <- function(t, m) t$value[t$measure == m]
nb5 <- colc(j$fig05, "neighborhood")
checks <- data.frame(stringsAsFactors = FALSE,
  view = c("fig01", "fig02", "fig03", "fig04", "fig05", "fig06", "fig07", "fig08", "fig09", "fig10", "heatmap", "explorer", "model_score", "model_pass"),
  number = c("Mean score, all inspections", "Inspections in Downtown West", "Inspections with at least one Priority 1 violation",
             "Inspections at Risk Level 1", "Median score, Downtown West", "Inspections with a Priority 1 violation, sum over neighborhoods",
             "Inspections at Levels 2 and 3, sum over neighborhoods", "Mean score, inspections with no Priority 1 violation",
             "City share with a Priority 1 violation in 2026 (%)", "After a Priority 1 violation: with one again, sum over neighborhoods",
             "Correlation of score with n_priority1", "Inspections in 2026", "Score model: root mean squared error of the predictions (points)",
             "Pass model: inspections classified correctly at the cutoff"),
  data_file = c(
    sum(col(j$fig01, "score") * col(j$fig01, "inspections")) / sum(col(j$fig01, "inspections")),
    col(j$fig02, "inspections")[colc(j$fig02, "neighborhood") == "Downtown West"],
    sum(col(j$fig03, "inspections")[col(j$fig03, "n_priority1") >= 1]),
    col(j$fig04, "inspections")[col(j$fig04, "risk_level") == 1],
    col(j$fig05, "median")[nb5 == "Downtown West"],
    sum(col(j$fig06, "with_p1")),
    sum(col(j$fig07, "level2") + col(j$fig07, "level3")),
    j$fig08$groups$rows[[which(vapply(j$fig08$groups$rows, function(r) r[[1]] == 1, TRUE))]][[3]],
    { ci <- j$fig09$city; y <- col(ci, "year"); share(col(ci, "with_p1")[y == max(y)], col(ci, "inspections")[y == max(y)]) },
    sum(col(j$fig10, "after_p1_with_p1")),
    col(j$heatmap, "r")[colc(j$heatmap, "variable") == "score" & colc(j$heatmap, "variable_2") == "n_priority1"],
    sum(col(j$explorer, "year") == max(col(j$explorer, "year"))),
    sqrt(mean(col(j$model_score, "error")^2)),
    sum((col(j$model_pass, "predicted_probability") >= j$model_pass$summary$cutoff) == (col(j$model_pass, "actual_pass") == 1))),
  output_tables = c(
    as.numeric(kv(f1, "Mean score")),
    tab("fig02_inspections_per_neighborhood.csv")$inspections[tab("fig02_inspections_per_neighborhood.csv")$neighborhood == "Downtown West"],
    as.numeric(gsub(",", "", kv(tab("fig03_priority1_count_summary.csv"), "At least one Priority 1 violation (n_priority1 >= 1, pass_no_p1 = 0): n"))),
    tab("fig04_risk_level.csv")$inspections[tab("fig04_risk_level.csv")$risk_level == "1"],
    f5$median[f5$neighborhood == "Downtown West"],
    sum(f6$with_p1),
    sum(tab("fig07_risk_level_by_neighborhood.csv")$level23),
    f8$mean[f8$pass_no_p1 == 1],
    as.numeric(sub("%\\).*", "", sub(".*\\(", "", kv(f9s, paste0("City ", max(dat$year), ": inspections, median score, with a Priority 1 violation"))))),
    as.numeric(gsub(",", "", sub(" of.*", "", kv(f10s, "After a Priority 1 violation: with one again (%)")))),
    cm[[which(cvars == "n_priority1") + 1]][which(cvars == "score")],   # by position: the headers are codebook labels
    as.numeric(sub(",.*", "", gsub(",(?=\\d{3})", "", kv(f9s, paste0("City ", max(dat$year), ": inspections, median score, with a Priority 1 violation")), perl = TRUE))),
    sms$rmse,
    as.numeric(sub(" of.*", "", fit_p$value[fit_p$measure == "Classified correctly (cutoff 0.5)"]))),
  source_cell = c("fig01_score_distribution_summary.csv: Mean score", "fig02_inspections_per_neighborhood.csv: Downtown West, inspections",
                  "fig03_priority1_count_summary.csv: At least one Priority 1 violation, n", "fig04_risk_level.csv: risk level 1, inspections",
                  "fig05_score_by_neighborhood.csv: Downtown West, median", "fig06_priority1_share_by_neighborhood.csv: with_p1, sum",
                  "fig07_risk_level_by_neighborhood.csv: level23, sum", "fig08_score_by_priority1_result.csv: pass_no_p1 = 1, mean",
                  "fig09_neighborhood_by_year_summary.csv: City 2026, share", "fig10_priority1_by_previous_result_summary.csv: after a Priority 1 violation, with one again",
                  "corr_matrix.csv: Inspection score x n_priority1", "fig09_neighborhood_by_year_summary.csv: City 2026, inspections",
                  "model_score_fit.csv: Root mean squared error (points)", "model_pass_fit.csv: Classified correctly (cutoff 0.5)"))
# The tables round (means to 2 decimals, shares to 1, correlations to 2); compare at the table's precision.
dp <- c(2, 0, 0, 0, 1, 0, 0, 2, 1, 0, 2, 0, 3, 0)
checks$matches <- round(checks$data_file, dp) == round(checks$output_tables, dp)
write.csv(checks, file.path("output", "tables", "report_data_checks.csv"), row.names = FALSE)
if (!all(checks$matches)) { print(checks[!checks$matches, ]); stop("A view's number differs from output/tables.", call. = FALSE) }

# ---- Wrangling log: this script's own section ---------------------------------------------------------
log_path <- file.path("documentation", "wrangling_log.md")
lg <- readLines(log_path, warn = FALSE)
HEAD <- "## Data for the interactive report (`scripts/17_interactive_data.R`)"
cut <- grep(HEAD, lg, fixed = TRUE); if (length(cut)) lg <- lg[seq_len(cut - 1)]
while (length(lg) && lg[length(lg)] == "") lg <- lg[-length(lg)]
cm_ <- function(x) format(x, big.mark = ",", trim = TRUE)
n0 <- cm_(nrow(dat))
step <- function(k, what, why, after) sprintf("| %d | `scripts/17_interactive_data.R` | %s | %s | %s | %s |", k, what, why, n0, cm_(after))
lg <- c(lg, "", HEAD, "",
  paste0("_Written by `scripts/17_interactive_data.R`. Each row builds one view's data in `docs/report_data.json` from the processed file; ",
         "the processed file itself is unchanged. Rows before are processed inspections (steps 37-38: model rows); rows after are the view's records. ",
         "Nothing is sampled or rounded: counts are exact and averages, quartiles and correlations keep full precision._"),
  "", "| Step | Script | What changed | Why | Rows before | Rows after |", "|---|---|---|---|---|---|",
  step(25, "Figure 1: counted inspections at each score (summary: mean, median, quartiles, lowest and highest score, unrounded).", "The view draws one bar per score.", nrow(v01)),
  step(26, "Figure 2: counted inspections and distinct restaurants per neighborhood; missing neighborhood kept as \"(no neighborhood)\".", "One row per neighborhood.", nrow(v02)),
  step(27, "Figure 3: counted inspections by number of Priority 1 violations.", "One bar per count.", nrow(v03)),
  step(28, "Figure 4: counted inspections and distinct restaurants per risk level.", "One bar per level.", nrow(v04)),
  step(29, paste0("Figure 5: per neighborhood, n, median, mean, quartiles, lowest and highest score, whiskers (most extreme scores within 1.5 x the box length) and the number below 70; ",
                  "plus every inspection (score, date, Priority 1 count, risk level) with `facility_id` replaced by a restaurant number 1-", cm_(max(restaurant_no)), " (order of `facility_id`)."),
       "Boxes need the statistics; dots and hover need each inspection; the restaurant number links a restaurant's inspections without writing its ID.", nrow(v05) + nrow(v05i)),
  step(30, "Figure 6: counted inspections and those with a Priority 1 violation per neighborhood.", "One point per neighborhood.", nrow(v06)),
  step(31, "Figure 7: counted inspections at each risk level per neighborhood.", "One stacked bar per neighborhood.", nrow(v07)),
  step(32, "Figure 8: counted inspections per score and Priority 1 result, with scores below 70 in one row (as in the static figure); plus each group's n, mean and median.",
       "One bar per score row and group.", nrow(v08) + nrow(s08)),
  step(33, paste0("Figure 9: counted inspections and those with a Priority 1 violation per neighborhood and year, only for the ", length(big),
                  " neighborhoods with ", MIN_N, " or more inspections (others and no neighborhood left out); years with none kept as 0; plus the city count per year."),
       "The view draws only neighborhoods with 30 or more inspections (interactive_plan.md).", nrow(v09) + nrow(s09)),
  step(34, "Figure 10: per neighborhood, inspections and Priority 1 results after a violation, after none, and with no earlier inspection; neighborhoods with no previous result left out.",
       "One row per neighborhood with a previous result.", nrow(v10)),
  step(35, "Heat map: Pearson correlation (pairwise) and rows used for each pair of the 13 numeric variables, as in 06_explore.R.", "One cell per pair.", nrow(vhm)),
  step(36, "Explorer: kept neighborhood, year, `pass_no_p1` and score for every inspection; all other columns left out.",
       "The page computes counts, shares and medians for any year and minimum size.", nrow(vex)),
  sprintf("| 37 | `scripts/17_interactive_data.R` | Score model (Figures 4 and 14): copied the actual score, predicted score and error for each of the %s model rows from `output/tables/model_score_predictions.csv` (written by `12_model_score.R`), with no IDs and full precision; plus the model's R-squared and root mean squared error. | One point per inspection in the model file. | %s | %s |",
          cm_(nrow(vms)), cm_(nrow(vms)), cm_(nrow(vms))),
  sprintf("| 38 | `scripts/17_interactive_data.R` | Pass model (Figure 5): copied the actual result (1 = no Priority 1 violation) and the predicted probability for each of the %s model rows from `output/tables/model_pass_predictions.csv` (written by `13_model_pass.R`), with no IDs, full precision and no capping; plus the cutoff and R-squared. The page counts them in bins 0.025 wide, as in the static figure. | One value per inspection; the histogram is built on the page. | %s | %s |",
          cm_(nrow(vmp)), cm_(nrow(vmp)), cm_(nrow(vmp))),
  sprintf("| 39 | `scripts/17_interactive_data.R` | Tables 1-6: copied the same tables the static report shows, without recomputing them: Table 1 from `output/tables/report_key_variables.csv` (written by `16_report_static.R`), Tables 2-4 from `corr_matrix.csv`, `model_pass_confusion.csv` and `model_case_predictions.csv`, Table 5 from `documentation/codebook.md` and Table 6 from `documentation/wrangling_log.md` (steps %s, the steps of the processed and model files). | The page shows the same tables as the static report. | %s | %s |",
          paste(range(t6$step), collapse = "-"), cm_(nrow(t1) + nrow(t2) + nrow(t3) + nrow(t4) + nrow(t5) + nrow(t6)), cm_(nrow(t1) + nrow(t2) + nrow(t3) + nrow(t4) + nrow(t5) + nrow(t6))),
  sprintf("| 40 | `scripts/17_interactive_data.R` | Fitted equations: copied every estimated coefficient (term and estimate, full precision) of the score model (%s) and the pass model (%s) from `output/tables/model_score_estimates.csv` and `model_pass_estimates.csv`; the page rounds them as the static report does. | Sections 5.1 and 5.2 give every coefficient. | %s | %s |",
          nrow(eqs), nrow(eqp), cm_(nrow(eqs) + nrow(eqp)), cm_(nrow(eqs) + nrow(eqp))))
writeLines(lg, log_path)

cat("Wrote ", out_path, ": ", format(size, big.mark = ","), " bytes; docs/index.html: ", format(page_size, big.mark = ","),
    " bytes with ", length(used), " numbers for its text\n", sep = "")
print(rec, row.names = FALSE)
print(checks[, c("view", "number", "data_file", "output_tables", "matches")], row.names = FALSE)
