# 16_report_static.R
# Builds the generated parts of the LaTeX report in report/static/ (compiled in
# Overleaf). The analyst's text is in report/static/main.tex and
# report/static/sections/*.tex: her draft sentences as written, with every number
# replaced by a command defined in numbers.tex. Those files are written by hand
# and never touched here, so no number in the report is typed by hand.
#
# Reads:  output/tables/*.csv              numbers in the text, and every table
#         output/figures/*.pdf, corr_heatmap.png  the five figures the draft uses, and the other
#                                          nine finished figures for Appendix D (all copied)
#         data/processed/*.rds             date range, restaurant, ward and column counts
#         documentation/codebook.md        Appendix A and Table 1's definitions
#         documentation/wrangling_log.md   Appendix B and the cleaning counts
#         documentation/data_provenance.md data citation, dates, raw-file shape,
#                                          the city's inspection-frequency quote
# Writes: report/static/numbers.tex        every number quoted in the text, as a command
#         report/static/tables/*.tex       Tables 1-4 and the two fitted equations
#         report/static/appendix/*.tex     codebook and wrangling log
#         report/static/references.bib     data citation, data dictionary, city page
#         output/tables/report_key_variables.csv  Table 1 as plain text, for the interactive report
#         report/static/figures/*          copies of the figures the report uses (14)
# Stops:  if a file it needs is missing, or a table does not have the expected shape.

out_dir <- file.path("report", "static")
for (d in c("tables", "appendix", "figures")) dir.create(file.path(out_dir, d), showWarnings = FALSE, recursive = TRUE)
need <- function(p) { if (!file.exists(p)) stop("Missing: ", p, call. = FALSE); p }
tab  <- function(f) utils::read.csv(need(file.path("output", "tables", f)), stringsAsFactors = FALSE, check.names = FALSE)
kv   <- function(f) { d <- tab(f); stats::setNames(as.list(d$value), d$measure) }
num  <- function(x) as.numeric(gsub("[^0-9.eE+-]", "", x))

# ---- Formatting -------------------------------------------------------------------------
cm  <- function(x) format(round(as.numeric(x)), big.mark = ",", trim = TRUE)           # 4,663
neg <- function(s) sub("^-", "$-$", s)                                                  # true minus sign
f1  <- function(x) neg(sprintf("%.1f", as.numeric(x)))                                  # 59.0
f2  <- function(x) neg(sprintf("%.2f", as.numeric(x)))
f3  <- function(x) neg(sprintf("%.3f", as.numeric(x)))
sg  <- function(x) ifelse(as.numeric(x) > 0, paste0("+", f1(x)), f1(x))                 # +10.0
pc0 <- function(x) { x <- as.numeric(x); if (x == 0) "0" else f1(x) }                  # 0% stays "0"
words <- c("one","two","three","four","five","six","seven","eight","nine","ten",
           "eleven","twelve","thirteen","fourteen","fifteen","sixteen","seventeen","eighteen","nineteen","twenty")
date_long <- function(d) paste(as.integer(format(d, "%d")), format(d, "%B %Y"))         # 2 December 2026
of <- function(s) {   # "Name: 7 of 36 (19.4%)" -> list(name, a, b, pct)
  m <- regmatches(s, regexec("^(.*):\\s+([0-9][0-9,]*) of ([0-9,]+) \\(([0-9.]+)%\\)", s))[[1]]
  if (length(m) != 5) stop("Cannot read: ", s, call. = FALSE)
  list(name = trimws(m[2]), a = num(m[3]), b = num(m[4]), pct = num(m[5]))
}
esc <- function(x) {   # plain text -> LaTeX
  x <- as.character(x); x[is.na(x)] <- ""
  x <- gsub("\\", "\001", x, fixed = TRUE)
  for (ch in c("&", "%", "$", "#", "_", "{", "}")) x <- gsub(ch, paste0("\\", ch), x, fixed = TRUE)
  x <- gsub("~", "\\textasciitilde{}", x, fixed = TRUE)
  x <- gsub("\001", "\\textbackslash{}", x, fixed = TRUE)
  x <- gsub("`([^`]*)`", "\\\\texttt{\\1}", x)
  rep <- c("\u2264" = "$\\leq$", "\u2265" = "$\\geq$", "\u2013" = "--", "\u2014" = "---", "\u2212" = "$-$",
           "\u2018" = "`", "\u2019" = "'", "\u201c" = "``", "\u201d" = "''", "\u00d7" = "$\\times$",
           "\u2192" = "$\\rightarrow$", "\u2026" = "\\ldots{}", "\u00e9" = "\\'{e}", "\u00a0" = "~")
  for (k in names(rep)) x <- gsub(k, rep[[k]], x, fixed = TRUE)
  x <- gsub('"([^"]*)"', "``\\1''", x)
  x
}
breakable <- function(x) gsub("\\\\_", "\\\\_\\\\allowbreak{}", x)   # long variable names may wrap

M <- list()   # macro name -> LaTeX text
add <- function(...) { a <- list(...); for (k in names(a)) M[[k]] <<- as.character(a[[k]]) }

# ---- Data files ---------------------------------------------------------------------------
proc  <- readRDS(need(file.path("data", "processed", "restaurant_inspections.rds")))
model <- readRDS(need(file.path("data", "processed", "model_training_2026.rds")))
prov  <- readLines(need(file.path("documentation", "data_provenance.md")), warn = FALSE)
pv <- function(pattern) { m <- regmatches(prov, regexpr(pattern, prov, perl = TRUE)); if (!length(m)) stop("Not in data_provenance.md: ", pattern, call. = FALSE); m[1] }

# ---- Data and dates ------------------------------------------------------------------------
dl_date  <- as.Date(sub(".*download on ", "", pv("download on [0-9-]{10}")))
upd_date <- as.Date(sub(".*publisher: ", "", pv("publisher: [0-9-]{10}")))
dict_ver <- sub(".*Data dictionary version: ", "", pv("Data dictionary version: [A-Za-z]+ [0-9]{4}"))
freq     <- sub(".*inspection every ", "", sub(" months.*", "", pv("routine inspection every [0-9, or]+ months")))
raw_rows <- num(sub(".*\\| ", "", pv("Rows in `Food_Inspections.csv`[^|]*\\| [0-9,]+")))
raw_cols <- num(sub(".*\\| ([0-9,]+)$", "\\1", pv("Columns in `Food_Inspections.csv` \\| [0-9,]+")))
dates <- as.Date(proc$inspection_date)
yrs   <- sort(unique(proc$year))
add(DownloadDate = date_long(dl_date), UpdateDate = date_long(upd_date), DictVersion = dict_ver,
    RawRows = cm(raw_rows), RawCols = cm(raw_cols), RoutineFreq = freq,
    FirstDate = date_long(min(dates)), LastDate = date_long(max(dates)),
    LastDayMonth = paste(as.integer(format(max(dates), "%d")), format(max(dates), "%B")),
    YearFirst = min(yrs), YearLast = max(yrs), YearPrior = max(yrs) - 1, YearNext = max(yrs) + 1,
    YearA = yrs[1], YearB = yrs[2], YearC = yrs[3], YearD = yrs[4],
    NInsp = cm(nrow(proc)), ProcCols = ncol(proc), Restaurants = cm(length(unique(proc$facility_id))),
    NWards = length(unique(na.omit(proc$ward))), NNbhd = length(unique(na.omit(proc$neighborhood))))

# ---- Section 4: figure summaries -----------------------------------------------------------
s1 <- kv("fig01_score_distribution_summary.csv")
add(ScoreMedian = s1[["Median score"]], ScoreMean = sprintf("%.2f", num(s1[["Mean score"]])),
    ScoreQone = s1[["First quartile"]], ScoreQthree = s1[["Third quartile"]],
    PerfectN = cm(s1[["Scoring 100 (n)"]]), PerfectPct = f1(s1[["Scoring 100 (% of n)"]]),
    ScoreMin = s1[["Minimum"]])
s3 <- kv("fig03_priority1_count_summary.csv")
add(AnyPoneN = cm(num(s3[["At least one Priority 1 violation (n_priority1 >= 1, pass_no_p1 = 0): n"]])),
    AnyPonePct = f1(s3[["At least one Priority 1 violation: % of all"]]),
    NoPoneN = cm(num(s3[["No Priority 1 violation (n_priority1 = 0, pass_no_p1 = 1): n"]])),
    TwoPoneN = cm(num(s3[["2 or more: n"]])), TwoPonePct = f1(s3[["2 or more: % of all"]]))
s4 <- kv("fig04_risk_level_summary.csv")
add(LevOneN = cm(num(s4[["Risk Level 1: n"]])), LevOnePct = f1(s4[["Risk Level 1: % of all"]]),
    LevTwoN = cm(num(s4[["Risk Level 2: n"]])), LevTwoPct = f1(s4[["Risk Level 2: % of all"]]),
    LevThreeN = cm(num(s4[["Risk Level 3: n"]])), LevThreePct = f1(s4[["Risk Level 3: % of all"]]))
s2 <- kv("fig02_inspections_per_neighborhood_summary.csv")
topk <- names(s2)[grepl("^Top [0-9]+ neighborhoods: inspections", names(s2))]
add(TopNbhdName = s2[["Most inspections: neighborhood"]], TopNbhdN = cm(num(s2[["Most inspections (n)"]])), TopNbhdRest = cm(num(s2[["Most inspections: distinct restaurants (n)"]])),
    TopK = num(sub("^Top ([0-9]+).*", "\\1", topk)), TopKN = cm(num(s2[[topk]])),
    TopKPct = f1(s2[[sub("inspections \\(n\\)", "% of all", topk)]]),
    SmallGroups = cm(num(s2[["Neighborhoods with fewer than 30 inspections (n)"]])),
    NbhdGroups = cm(num(s2[["Neighborhoods drawn (incl. no neighborhood)"]])),
    NoNbhdN = cm(num(s2[["Inspections with no neighborhood"]])),
    NoNbhdPct = f1(100 * num(s2[["Inspections with no neighborhood"]]) / nrow(proc)))
# The threshold for a "small" neighborhood, read from the figure tables' own labels.
f6 <- tab("fig06_priority1_share_by_neighborhood.csv")
min_n <- num(sub("^([0-9]+) or more.*", "\\1", grep("or more", f6$panel, value = TRUE)[1]))
big  <- f6[grepl("or more", f6$panel), ]
add(MinN = min_n, BigNbhd = num(sub(" /.*", "", kv("fig06_priority1_share_by_neighborhood_summary.csv")[["Neighborhoods: 30 or more inspections / fewer than 30"]])))
s5 <- kv("fig05_score_by_neighborhood_summary.csv")
hi <- regmatches(s5[["Highest median: neighborhood (n)"]], regexec("^(.*) \\(([0-9]+)\\)$", s5[["Highest median: neighborhood (n)"]]))[[1]]
lo <- regmatches(s5[["Lowest median: neighborhood (n)"]], regexec("^(.*) \\(([0-9]+)\\)$", s5[["Lowest median: neighborhood (n)"]]))[[1]]
add(HighMedName = hi[2], HighMedN = hi[3], HighMed = s5[["Highest median"]],
    LowMedName = lo[2], LowMedN = lo[3], LowMed = s5[["Lowest median"]],
    CityMedian = s5[["Median score, all inspections"]])
s6 <- kv("fig06_priority1_share_by_neighborhood_summary.csv")
hs <- of(s6[["Highest share among neighborhoods with 30 or more"]]); ls <- of(s6[["Lowest share among neighborhoods with 30 or more"]])
add(HighShareName = hs$name, HighShareA = hs$a, HighShareB = hs$b, HighShare = f1(hs$pct),
    LowShareName = ls$name, LowShareA = ls$a, LowShareB = ls$b, LowShare = f1(ls$pct),
    ShareGap = round(hs$pct - ls$pct), AllPoneMaxN = max(f6$inspections[f6$share_pct == 100]))
f7 <- tab("fig07_risk_level_by_neighborhood.csv"); b7 <- f7[grepl("or more", f7$panel), ]
r_hi <- b7[which.max(b7$level23_pct), ]; r_lo <- b7[which.min(b7$level23_pct), ]
add(MixHighName = r_hi$neighborhood, MixHighPct = f1(r_hi$level23_pct), MixHighA = r_hi$level23, MixHighB = r_hi$inspections,
    MixLowName = r_lo$neighborhood, MixLowPct = pc0(r_lo$level23_pct), MixLowA = r_lo$level23, MixLowB = r_lo$inspections)
s8 <- kv("fig08_score_by_priority1_result_summary.csv")
med8 <- trimws(strsplit(s8[["Median score: no / at least one"]], "/")[[1]])
ov <- regmatches(s8[[grep("^No-violation inspections scoring within", names(s8), value = TRUE)]],
                 regexec("^([0-9,]+) \\(([0-9.]+)%\\)", s8[[grep("^No-violation inspections scoring within", names(s8), value = TRUE)]]))[[1]]
add(MedNoPone = med8[1], MedPone = med8[2], OverlapN = cm(num(ov[2])), OverlapPct = f1(ov[3]))
s9 <- kv("fig09_neighborhood_by_year_summary.csv")
yr_row <- function(y) { v <- strsplit(s9[[paste0("City ", y, ": inspections, median score, with a Priority 1 violation")]], ", ")[[1]]
  m <- regmatches(v[3], regexec("^([0-9,]+) \\(([0-9.]+)%\\)", v[3]))[[1]]
  list(n = num(v[1]), med = v[2], with = num(m[2]), pct = num(m[3])) }
ya <- yr_row(yrs[1]); yb <- yr_row(yrs[2]); yc <- yr_row(yrs[3]); yd <- yr_row(yrs[4])
n_above <- num(sub(":.*", "", s9[["Above the city's share in all 4 years"]]))
n_below <- num(sub(":.*", "", s9[["Below the city's share in all 4 years"]]))
add(ShareA = f1(ya$pct), WithA = cm(ya$with), NA_ = cm(ya$n), ShareB = f1(yb$pct), ShareC = f1(yc$pct),
    ShareD = f1(yd$pct), WithD = cm(yd$with), ND = cm(yd$n), MedC = yc$med, MedD = yd$med,
    AboveAllWord = words[n_above], BelowAllWord = words[n_below])
M[["NA_"]] <- NULL; add(NYearA = cm(ya$n))
s10 <- kv("fig10_priority1_by_previous_result_summary.csv")
ap <- of(paste("x:", s10[["After a Priority 1 violation: with one again (%)"]]))
an <- of(paste("x:", s10[["After no Priority 1 violation: with one (%)"]]))
same30 <- num(strsplit(s10[["Same, 30 or more only"]], "/")[[1]])
add(AfterPonePct = f1(ap$pct), AfterPoneA = cm(ap$a), AfterPoneB = cm(ap$b),
    AfterNonePct = f1(an$pct), AfterNoneA = cm(an$a), AfterNoneB = cm(an$b),
    PatternHolds = same30[1], PatternOf = sum(same30))
n_sub <- length(list.files(file.path("output", "tables"), pattern = "^q[0-9]{2}.*\\.csv$"))
add(SubQWord = words[length(unique(substr(list.files(file.path("output", "tables"), pattern = "^q[0-9]{2}"), 1, 3)))])

# ---- Correlations (Section 4.6, Table 2) ------------------------------------------------------
cmx <- tab("corr_matrix.csv"); cru <- tab("corr_rows_used.csv")
cvars <- c("year", "month", "score", "pass_no_p1", "prev_score", "prev_pass_no_p1", "n_violations",
           "n_priority1", "n_priority2", "n_priority3", "same_day_pair", "score_mismatch", "low_inspection_id")
if (nrow(cmx) != length(cvars)) stop("corr_matrix.csv does not have ", length(cvars), " variables.", call. = FALSE)
R <- as.matrix(cmx[, -1]); dimnames(R) <- list(cvars, cvars)
U <- as.matrix(cru[, -1])
yrmo <- abs(R[c("year", "month"), ]); yrmo[cbind(1:2, 1:2)] <- NA
add(CorrRowsMin = cm(min(U)), CorrRowsMax = cm(max(U)),
    rScorePone = f2(R["score", "n_priority1"]), rScoreViol = f2(R["score", "n_violations"]),
    rScorePass = f2(R["score", "pass_no_p1"]), rPrevScore = f2(R["prev_score", "score"]),
    rPrevPass = f2(R["prev_score", "pass_no_p1"]), rPrevPassScore = f2(R["prev_pass_no_p1", "score"]),
    rPrevPassPass = f2(R["prev_pass_no_p1", "pass_no_p1"]), rYearMonthMax = f2(max(yrmo, na.rm = TRUE)))
cell <- function(v) ifelse(is.na(v), "NA", ifelse(v == 1, "1", neg(sprintf("%.2f", v))))
t2 <- c("\\begin{tabular}{@{}l*{13}{r}@{}}", "\\toprule",
        paste0("Variable & ", paste(seq_along(cvars), collapse = " & "), " \\\\"), "\\midrule",
        vapply(seq_along(cvars), function(i) paste0(i, ". ", breakable(esc(cvars[i])), " & ",
               paste(cell(R[i, ]), collapse = " & "), " \\\\"), character(1)),
        "\\bottomrule", "\\end{tabular}")
writeLines(c("% Written by scripts/16_report_static.R from output/tables/corr_matrix.csv. Do not edit.", t2),
           file.path(out_dir, "tables", "correlation_matrix.tex"))

# ---- Model file and predictors (Section 5) ---------------------------------------------------
pairs <- tab("predictor_candidates_pairs.csv")
cv <- pairs$value[(pairs$candidate_1 == "neighborhood" & pairs$candidate_2 == "ward") |
                  (pairs$candidate_1 == "ward" & pairs$candidate_2 == "neighborhood")]
est_s <- tab("model_score_estimates.csv"); est_p <- tab("model_pass_estimates.csv")
fit_s <- kv("model_score_fit.csv"); fit_p <- kv("model_pass_fit.csv")
e <- function(d, t, col = "estimate") d[[col]][d$term == t]
mon_terms <- grep("^month", est_s$term, value = TRUE); ward_terms <- grep("^ward", est_s$term, value = TRUE)
add(NModel = cm(fit_s[["Rows used"]]), NTrainYear = cm(sum(proc$year == max(yrs))),
    NNoPrev = cm(sum(proc$year == max(yrs)) - nrow(model)),
    NoPrevPct = f1(100 * (sum(proc$year == max(yrs)) - nrow(model)) / sum(proc$year == max(yrs))),
    MonthMax = max(as.integer(sub("month", "", mon_terms))), NoWardRows = e(est_s, "ward(no ward)", "rows_in_group"),
    CramerV = sprintf("%.3f", cv), RiskTwoRows = e(est_s, "risk_level2", "rows_in_group"),
    RiskThreeRows = e(est_s, "risk_level3", "rows_in_group"), WardFourRows = e(est_s, "ward4", "rows_in_group"))
mname <- function(t) month.name[as.integer(sub("month", "", t))]
wname <- function(t) paste("Ward", sub("ward", "", t))
# Score model, Section 5.1
ms <- est_s[est_s$term %in% mon_terms, ]; ws <- est_s[est_s$term %in% setdiff(ward_terms, "ward(no ward)"), ]
# Checks on sentences in the draft (Section 5): stop if the estimates no longer support them.
if (any(ms$estimate >= 0)) stop("Draft says every month averages below January; not so.", call. = FALSE)
if (any(est_s$estimate[est_s$term %in% ward_terms] >= 0)) stop("Draft says every ward averages below Ward 1; not so.", call. = FALSE)
nt <- function(d) d$term[d$term != "(Intercept)"][which.max(abs(d$t_value[d$term != "(Intercept)"]))]
if (nt(est_s) != "prev_score" || nt(est_p) != "prev_score") stop("Draft says prev_score has the largest t; not so.", call. = FALSE)
prange <- strsplit(tab("model_case_predictions.csv")$prev_score_range_in_data[1], " to ")[[1]]
add(SIntercept = f1(e(est_s, "(Intercept)")), SPrev = f2(e(est_s, "prev_score")), SPrevT = f2(e(est_s, "prev_score", "t_value")),
    SPrevPass = f2(e(est_s, "prev_pass_no_p1")), SPrevPassP = f2(e(est_s, "prev_pass_no_p1", "p_value")),
    SRiskTwo = f1(e(est_s, "risk_level2")), SRiskThree = f1(e(est_s, "risk_level3")),
    SMonLowName = mname(ms$term[which.min(abs(ms$estimate))]), SMonLow = f1(min(abs(ms$estimate))),
    SMonHighName = mname(ms$term[which.max(abs(ms$estimate))]), SMonHigh = f1(max(abs(ms$estimate))),
    SWardLowName = wname(ws$term[which.min(abs(ws$estimate))]), SWardLow = f1(min(abs(ws$estimate))),
    SWardHighName = wname(ws$term[which.max(abs(ws$estimate))]), SWardHigh = f1(max(abs(ws$estimate))),
    PrevMin = prange[1], PrevMax = prange[2],
    SRsq = sprintf("%.3f", num(fit_s[["R-squared"]])), SAdjRsq = sprintf("%.3f", num(fit_s[["Adjusted R-squared"]])),
    SRsqTwo = sprintf("%.2f", num(fit_s[["R-squared"]])), SRsqPct = round(100 * num(fit_s[["R-squared"]])),
    SRmse = sprintf("%.2f", num(fit_s[["Root mean squared error (points)"]])),
    SRmseOne = sprintf("%.1f", num(fit_s[["Root mean squared error (points)"]])))
# Pass model, Section 5.2 (slopes as percentage points)
sig_level <- 0.05   # conventional significance level, used only to check the draft's sentence on months
mp <- est_p[est_p$term %in% mon_terms, ]; if (any(est_p$p_value[est_p$term %in% mon_terms] < sig_level)) stop("A month term has p below ", sig_level, "; the draft says none does.", call. = FALSE); wp <- est_p[est_p$term %in% ward_terms & est_p$term != "ward(no ward)", ]
conf <- tab("model_pass_confusion.csv")
TP <- conf$actual_yes[1]; FP <- conf$actual_no[1]; FN <- conf$actual_yes[2]; TN <- conf$actual_no[2]
n_all <- TP + FP + FN + TN
low <- of(paste("x:", fit_p[["Predictions below 0"]]))
corr <- of(paste("x:", fit_p[["Classified correctly (cutoff 0.5)"]])); base <- of(paste("x:", fit_p[["Correct by always guessing the more common category"]]))
add(PIntercept = f2(e(est_p, "(Intercept)")), PPrevPP = f1(100 * e(est_p, "prev_score")), PPrevT = f2(e(est_p, "prev_score", "t_value")),
    PPrevPassPP = f1(100 * e(est_p, "prev_pass_no_p1")), PRiskTwoPP = f1(100 * e(est_p, "risk_level2")),
    PRiskThreePP = f1(100 * e(est_p, "risk_level3")), PRiskThreeP = f2(e(est_p, "risk_level3", "p_value")),
    PMonLowName = mname(mp$term[which.min(mp$estimate)]), PMonLow = sg(100 * min(mp$estimate)),
    PMonHighName = mname(mp$term[which.max(mp$estimate)]), PMonHigh = sg(100 * max(mp$estimate)),
    SigLevel = sig_level,
    PWardHighName = wname(wp$term[which.max(wp$estimate)]), PWardHigh = sg(100 * max(wp$estimate)),
    PWardLowName = wname(wp$term[which.min(wp$estimate)]), PWardLow = sg(100 * min(wp$estimate)),
    PWardFourPP = round(abs(100 * e(est_p, "ward4"))), SWardFour = f1(abs(e(est_s, "ward4"))),
    PRsq = sprintf("%.3f", num(fit_p[["R-squared"]])), PRsqTwo = sprintf("%.2f", num(fit_p[["R-squared"]])),
    Cutoff = fit_p[["Cutoff for a predicted yes"]],
    CorrectN = cm(corr$a), CorrectPct = f1(corr$pct), BaseN = cm(base$a), BasePct = f1(base$pct),
    BeatPP = round(corr$pct - base$pct),
    TPn = cm(TP), PassN = cm(TP + FN), TPpct = f1(100 * TP / (TP + FN)),
    TNn = cm(TN), FailN = cm(TN + FP), TNpct = f1(100 * TN / (TN + FP)),
    PMin = f2(num(fit_p[["Smallest predicted probability"]])), PMax = f2(num(fit_p[["Largest predicted probability"]])),
    PMean = f2(num(fit_p[["Average predicted probability"]])), OutN = cm(low$a), OutPct = f1(low$pct))

# ---- Fitted equations (Sections 5.1, 5.2) ---------------------------------------------------------
eq_term <- function(t) {
  if (t == "prev_score") return("\\,\\text{prev\\_score}")
  if (t == "prev_pass_no_p1") return("\\,\\text{prev\\_pass\\_no\\_p1}")
  if (grepl("^risk_level", t)) return(paste0("\\,[\\text{risk ", sub("risk_level", "", t), "}]"))
  if (grepl("^month", t)) return(paste0("\\,[\\text{", month.abb[as.integer(sub("month", "", t))], "}]"))
  if (t == "ward(no ward)") return("\\,[\\text{no ward}]")
  paste0("\\,[\\text{w", sub("ward", "", t), "}]")
}
equation <- function(d, lhs, digits, per_line = c(4, 7, 7, 7, 2)) {   # line breaks as in the draft
  b0 <- e(d, "(Intercept)")
  d <- d[d$term != "(Intercept)", ]
  if (sum(per_line) != nrow(d)) stop("Equation layout does not cover all ", nrow(d), " terms.", call. = FALSE)
  fmt <- function(t, v) sprintf(paste0("%.", if (t %in% names(digits)) digits[[t]] else digits[["other"]], "f"), abs(v))
  terms <- vapply(seq_len(nrow(d)), function(i) paste0(if (d$estimate[i] < 0) "- " else "+ ", fmt(d$term[i], d$estimate[i]), eq_term(d$term[i])), character(1))
  first <- paste0(lhs, " &= ", (sprintf(paste0("%.", digits[["(Intercept)"]], "f"), b0)), " ")
  idx <- cumsum(per_line); starts <- c(1, head(idx, -1) + 1)
  lines <- vapply(seq_along(per_line), function(k) paste(terms[starts[k]:idx[k]], collapse = " "), character(1))
  c("\\begin{align*}", paste0(first, lines[1], " \\\\"),
    paste0("&\\quad ", lines[-c(1, length(lines))], " \\\\"), paste0("&\\quad ", lines[length(lines)]), "\\end{align*}")
}
writeLines(c("% Written by scripts/16_report_static.R from output/tables/model_score_estimates.csv. Do not edit.",
             equation(est_s, "\\widehat{\\text{score}}", list("(Intercept)" = 2, prev_score = 3, prev_pass_no_p1 = 3, other = 2))),
           file.path(out_dir, "tables", "score_equation.tex"))
writeLines(c("% Written by scripts/16_report_static.R from output/tables/model_pass_estimates.csv. Do not edit.",
             equation(est_p, "\\widehat{P}(\\text{pass})", list("(Intercept)" = 3, prev_score = 4, other = 3))),
           file.path(out_dir, "tables", "pass_equation.tex"))

# ---- Table 3: classification table ------------------------------------------------------------------
t3 <- c("\\begin{tabular}{@{}lrrr@{}}", "\\toprule",
        "Predicted & Actual pass (no P1) & Actual fail (P1 found) & Total \\\\", "\\midrule",
        sprintf("Pass: probability %s or more & %s & %s & %s \\\\", M$Cutoff, cm(TP), cm(FP), cm(TP + FP)),
        sprintf("Fail: probability below %s & %s & %s & %s \\\\", M$Cutoff, cm(FN), cm(TN), cm(FN + TN)),
        "\\midrule", sprintf("Total & %s & %s & %s \\\\", cm(TP + FN), cm(FP + TN), cm(n_all)),
        "\\bottomrule", "\\end{tabular}")
writeLines(c("% Written by scripts/16_report_static.R from output/tables/model_pass_confusion.csv. Do not edit.", t3),
           file.path(out_dir, "tables", "pass_confusion.tex"))

# ---- Table 4: the decision-maker's cases ------------------------------------------------------------
cs <- tab("model_case_predictions.csv")
if (nrow(cs) != 3) stop("model_case_predictions.csv should have 3 cases.", call. = FALSE)
yn <- function(x) ifelse(x == 1, "yes", "no")
pf <- function(p, y) paste0(f2(p), " (", ifelse(y == "Yes", "pass", "fail"), ")")
row <- function(label, v) paste0(label, " & ", paste(v, collapse = " & "), " \\\\")
t4 <- c("\\begin{tabular}{@{}p{0.27\\linewidth}>{\\raggedright\\arraybackslash}p{0.2\\linewidth}>{\\raggedright\\arraybackslash}p{0.2\\linewidth}>{\\raggedright\\arraybackslash}p{0.2\\linewidth}@{}}",
        "\\toprule",
        "% NOTE FOR NYLA: the three column headings are your wording from the draft; the case descriptions in output/tables/model_case_predictions.csv are worded slightly differently.",
        paste0(" & Case ", cs$case[1], ": typical full-service & Case ", cs$case[2], ": problems last time & Case ", cs$case[3], ": low-risk, perfect last time \\\\"),
        "\\midrule",
        row("Previous score / passed last time", paste0(cs$prev_score, " / ", yn(cs$prev_pass_no_p1))),
        row("Risk level, month, ward", paste0(cs$risk_level, ", ", month.name[cs$month], ", ", cs$ward)),
        row("Predicted score", f1(cs$predicted_score_points)),
        row("Predicted probability of passing", pf(cs$predicted_probability_no_p1, cs$`predicted_yes_at_0.5`)),
        row("Model rows with same ward / risk / month", paste(cs$rows_same_ward, cs$rows_same_risk_level, cs$rows_same_month, sep = " / ")),
        row("Rows with all three together", cs$rows_same_risk_month_ward),
        "\\bottomrule", "\\end{tabular}")
writeLines(c("% Written by scripts/16_report_static.R from output/tables/model_case_predictions.csv. Do not edit.", t4),
           file.path(out_dir, "tables", "cases.tex"))
add(CaseTwoProb = f2(cs$predicted_probability_no_p1[2]))

# ---- Cleaning steps (Section 3, Appendix B) -----------------------------------------------------------
wl <- readLines(need(file.path("documentation", "wrangling_log.md")), warn = FALSE)
cells <- function(r) trimws(strsplit(sub("^\\|", "", sub("\\|\\s*$", "", r)), " \\| ")[[1]])
log_rows <- grep("^\\| [0-9]+ \\|", wl, value = TRUE)
steps <- do.call(rbind, lapply(log_rows, function(r) { c <- cells(r); k <- length(c)
  data.frame(step = as.integer(c[1]), script = gsub("`|scripts/", "", c[2]), what = paste(c[3:(k - 3)], collapse = " | "),
             why = c[k - 2], before = num(c[k - 1]), after = num(c[k]), stringsAsFactors = FALSE) }))
steps <- steps[order(steps$step), ]
st <- function(i, col) steps[[col]][steps$step == i]
removed4 <- num(regmatches(st(4, "what"), gregexpr("[0-9][0-9,]+", st(4, "what")))[[1]])
add(StepTwoBefore = cm(st(2, "before")), StepTwoAfter = cm(st(2, "after")),
    NonRestRows = cm(removed4[1]), FollowRows = cm(removed4[length(removed4)]),
    StepFourAfter = cm(st(4, "after")), StepFiveAfter = cm(st(5, "after")), StepThirteenAfter = cm(st(13, "after")),
    StepTwentyTwoAfter = cm(st(22, "after")), StepTwentyThreeAfter = cm(st(23, "after")),
    MismatchN = cm(num(sub(".* the ([0-9,]+) inspections.*", "\\1", st(9, "what")))),
    SameDayN = cm(num(sub(".* the ([0-9,]+) inspections.*", "\\1", st(8, "what")))))
by_script <- split(steps$step, steps$script)
rng <- function(s) { v <- range(by_script[[s]]); if (v[1] == v[2]) v[1] else paste0(v[1], "--", v[2]) }
add(StepsClean = rng("03_clean_data.R"), StepsModel = rng("11_model_data.R"), StepsShare = rng("01_download_data.R"))
apx_b <- c("% Written by scripts/16_report_static.R from documentation/wrangling_log.md. Do not edit.",
  "\\small",
  "\\begin{longtable}{@{}r>{\\raggedright\\arraybackslash}p{0.13\\linewidth}>{\\raggedright\\arraybackslash}p{0.38\\linewidth}>{\\raggedright\\arraybackslash}p{0.24\\linewidth}rr@{}}",
  "\\caption{Wrangling log: one row per step, from \\texttt{documentation/wrangling\\_log.md}.}\\label{tab:wrangling}\\\\",
  "\\toprule", "Step & Script & What changed & Why & Rows before & Rows after \\\\", "\\midrule", "\\endfirsthead",
  "\\toprule", "Step & Script & What changed & Why & Rows before & Rows after \\\\", "\\midrule", "\\endhead",
  "\\bottomrule", "\\endlastfoot",
  sprintf("%d & %s & %s & %s & %s & %s \\\\", steps$step, breakable(esc(steps$script)), breakable(esc(steps$what)),
          esc(steps$why), cm(steps$before), cm(steps$after)),
  "\\end{longtable}", "\\normalsize")
writeLines(apx_b, file.path(out_dir, "appendix", "wrangling_log.tex"))

# ---- Codebook (Table 1, Appendix A) ----------------------------------------------------------------------
cb <- readLines(need(file.path("documentation", "codebook.md")), warn = FALSE)
h <- which(grepl("^\\| Name \\| Label \\|", cb))[1]
cb_rows <- cb[(h + 2):length(cb)]; cb_rows <- cb_rows[seq_len(which(!grepl("^\\|", cb_rows))[1] - 1)]
cbd <- do.call(rbind, lapply(cb_rows, function(r) { c <- cells(r); c[c == ""] <- NA
  as.data.frame(t(c), stringsAsFactors = FALSE) }))
names(cbd) <- cells(cb[h])
cbd$Name <- gsub("`", "", cbd$Name)
miss <- function(v) { n <- sum(is.na(proc[[v]])); if (n == 0) "0" else sprintf("%s (%s\\%%)", cm(n), f1(100 * n / nrow(proc))) }
add(PrevMissN = cm(sum(is.na(proc$prev_score))), PrevMissPct = f1(100 * mean(is.na(proc$prev_score))))
apx_a <- c("% Written by scripts/16_report_static.R from documentation/codebook.md. Do not edit.",
  "\\begin{landscape}", "\\scriptsize",
  "\\begin{longtable}{@{}>{\\raggedright\\arraybackslash}p{0.12\\linewidth}>{\\raggedright\\arraybackslash}p{0.13\\linewidth}>{\\raggedright\\arraybackslash}p{0.2\\linewidth}>{\\raggedright\\arraybackslash}p{0.2\\linewidth}>{\\raggedright\\arraybackslash}p{0.3\\linewidth}@{}}",
  "\\caption{Codebook of the processed file, from \\texttt{documentation/codebook.md}.}\\label{tab:codebook}\\\\",
  "\\toprule", "Name & Label; type; units & Allowed values; missing & Source and transformation & Definition and notes \\\\", "\\midrule", "\\endfirsthead",
  "\\toprule", "Name & Label; type; units & Allowed values; missing & Source and transformation & Definition and notes \\\\", "\\midrule", "\\endhead",
  "\\bottomrule", "\\endlastfoot",
  sprintf("%s & %s; %s; units: %s & %s. Missing: %s & From %s. %s & %s \\\\",
          breakable(esc(paste0("`", cbd$Name, "`"))), esc(ifelse(is.na(cbd$Label), "(no label)", cbd$Label)), esc(cbd$Type), esc(cbd$Units),
          breakable(esc(cbd$`Allowed values`)), esc(cbd$Missing), breakable(esc(cbd$From)), breakable(esc(cbd$Transformation)), breakable(esc(cbd$Notes))),
  "\\end{longtable}", "\\normalsize", "\\end{landscape}")
writeLines(apx_a, file.path(out_dir, "appendix", "codebook.tex"))
add(AllowedNbhd = length(unique(na.omit(proc$neighborhood))))

# Table 1: the analyst's descriptions (her wording, in the draft) with the missing counts computed here.
key <- list(
  c("score", "Inspection score: 100 minus the violation points", "Whole number (points)", miss("score")),
  c("pass_no_p1", "1 = no Priority 1 violation, 0 = at least one (UNDOCUMENTED; built by the project)", "0/1", miss("pass_no_p1")),
  c("n_priority1", "Number of Priority 1 violations found (UNDOCUMENTED)", "Whole number", miss("n_priority1")),
  c("risk_level", "Facility risk level (1 = full-service, 3 = very limited food handling)", "Ordered category", miss("risk_level")),
  c("neighborhood, ward", "Neighborhood and city ward where the restaurant is located", "Category", miss("neighborhood")),
  c("year, month", "Year and month of the inspection (month UNDOCUMENTED; built from the date)", "Whole number", miss("month")),
  c("prev_score", "Score at the restaurant's previous routine inspection (UNDOCUMENTED)", "Whole number (points)", miss("prev_score")),
  c("prev_pass_no_p1", "pass_no_p1 at that previous inspection (UNDOCUMENTED)", "0/1", miss("prev_pass_no_p1")))
if (sum(is.na(proc$neighborhood)) != sum(is.na(proc$ward)) || sum(is.na(proc$year)) != sum(is.na(proc$month)))
  stop("Table 1 combines two variables whose missing counts differ.", call. = FALSE)
t1 <- c("\\begin{tabular}{@{}>{\\raggedright\\arraybackslash}p{0.2\\linewidth}>{\\raggedright\\arraybackslash}p{0.42\\linewidth}>{\\raggedright\\arraybackslash}p{0.17\\linewidth}r@{}}",
        "\\toprule", "Name & Meaning & Type & Missing \\\\", "\\midrule",
        vapply(key, function(k) paste0(breakable(esc(paste0("`", gsub(", ", "`, `", k[1]), "`"))), " & ", breakable(esc(k[2])), " & ", esc(k[3]), " & ", k[4], " \\\\"), character(1)),
        "\\bottomrule", "\\end{tabular}")
writeLines(c("% Written by scripts/16_report_static.R: descriptions are the analyst's (draft Table 1);",
             "% missing counts are computed from data/processed/restaurant_inspections.rds. Do not edit.", t1),
           file.path(out_dir, "tables", "key_variables.tex"))
# The same table as plain text, for the interactive report (read by 17_interactive_data.R).
write.csv(data.frame(name = vapply(key, `[`, "", 1), meaning = vapply(key, `[`, "", 2), type = vapply(key, `[`, "", 3),
                     missing = gsub("\\\\%", "%", vapply(key, `[`, "", 4)), stringsAsFactors = FALSE),
          file.path("output", "tables", "report_key_variables.csv"), row.names = FALSE)

# ---- References --------------------------------------------------------------------------------------
url_data <- sub(".*(https://opendata[^ )]+food-inspections).*", "\\1", pv("https://opendata[^ )]+food-inspections"))
url_dict <- sub(".*(https://www[^ )|]+Bulk-data-field-descriptions\\.pdf).*", "\\1", pv("https://www[^ )|]+Bulk-data-field-descriptions\\.pdf"))
url_page <- sub(".*(https://www[^ )|]+health-inspection-reports/)(\\s|$).*", "\\1", pv("https://www[^ )|]+health-inspection-reports/(\\s|$)"))
bib <- c("% Written by scripts/16_report_static.R from documentation/data_provenance.md. Do not edit.",
  "@misc{mpls_food_inspections,",
  "  author = {{Minneapolis Health Department, Environmental Health}},",
  "  title = {Food Inspections (bulk health inspection data) [Data set]},",
  sprintf("  year = {%s},", format(upd_date, "%Y")),
  sprintf("  howpublished = {City of Minneapolis open data portal. \\url{%s}},", url_data),
  sprintf("  note = {Last updated %s; downloaded %s. License: CC0 1.0}", date_long(upd_date), date_long(dl_date)), "}",
  "@misc{mpls_data_dictionary,",
  "  author = {{Minneapolis Health Department, Environmental Health}},",
  sprintf("  title = {Bulk data field descriptions [Data dictionary, last updated %s]},", dict_ver),
  sprintf("  year = {%s},", sub(".* ", "", dict_ver)),
  sprintf("  howpublished = {\\url{%s}}", url_dict), "}",
  "@misc{mpls_inspection_reports,",
  "  author = {{City of Minneapolis}},",
  "  title = {Health inspection reports},",
  sprintf("  year = {%s},", format(dl_date, "%Y")),
  sprintf("  howpublished = {\\url{%s}},", url_page),
  sprintf("  note = {Retrieved %s}", date_long(dl_date)), "}")
writeLines(bib, file.path(out_dir, "references.bib"))

# ---- Figures the draft uses (copied) ----------------------------------------------------------------
figs <- c("fig01_score_distribution", "fig05_score_by_neighborhood", "fig06_priority1_share_by_neighborhood",
          "model_score_predicted_vs_actual", "model_pass_predicted_by_actual")
for (f in figs) file.copy(need(file.path("output", "figures", paste0(f, ".pdf"))), file.path(out_dir, "figures", paste0(f, ".pdf")), overwrite = TRUE)
# The other finished figures, shown in Appendix D ("Additional figures").
extra <- c(paste0(c("fig02_inspections_per_neighborhood", "fig03_priority1_count", "fig04_risk_level",
                    "fig07_risk_level_by_neighborhood", "fig08_score_by_priority1_result", "fig09_neighborhood_by_year",
                    "fig10_priority1_by_previous_result", "model_score_errors_vs_predicted"), ".pdf"), "corr_heatmap.png")
for (f in extra) file.copy(need(file.path("output", "figures", f)), file.path(out_dir, "figures", f), overwrite = TRUE)
figs <- c(figs, extra)

# ---- numbers.tex ---------------------------------------------------------------------------------------
bad <- names(M)[!grepl("^[A-Za-z]+$", names(M))]
if (length(bad)) stop("Macro names must be letters only: ", paste(bad, collapse = ", "), call. = FALSE)
empty <- names(M)[vapply(M, function(v) length(v) != 1 || is.na(v) || v == "" || grepl("NA", v, fixed = TRUE) || grepl("Inf", v, fixed = TRUE), logical(1))]
if (length(empty)) stop("Empty values for: ", paste(empty, collapse = ", "), call. = FALSE)
writeLines(c("% Written by scripts/16_report_static.R from output/tables, data/processed and documentation.",
             "% Every number quoted in the report text is one of these commands. Do not edit by hand: rerun the script.",
             sprintf("\\newcommand{\\%s}{%s}", names(M), unlist(M))),
           file.path(out_dir, "numbers.tex"))
cat("Wrote report/static: numbers.tex (", length(M), " numbers), 6 tables, 2 appendices, references.bib, ",
    length(figs), " figures.\n", sep = "")
