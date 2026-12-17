# 16_report_static.R
# Builds the generated parts of the LaTeX report in report/static/ (compiled in
# Overleaf). The analyst's text is in report/static/main.tex and
# report/static/sections/*.tex, which are written by hand (the analyst's draft
# sentences, with each number replaced by a command from numbers.tex) and are
# never touched by this script. No number in the report is typed by hand.
#
# Reads:  output/tables/*.csv and *.txt     (numbers and tables)
#         output/figures/*.pdf, corr_heatmap.png (figures)
#         documentation/codebook.md, documentation/wrangling_log.md (appendices, key-variable
#                                           and cleaning tables)
#         documentation/eda_plan.md         (sub-question wording, used as headings)
#         documentation/data_provenance.md  (data citation: addresses, access date)
#         README.md                         (title, author, course, problem statements,
#                                           report links, AI-use statement)
# Writes: report/static/numbers.tex         every number quoted in the text, as a command
#         report/static/meta.tex            title page details, sub-question headings and the
#                                           three problem statements, as commands
#         report/static/tables/*.tex        the tables and the two fitted equations
#         report/static/appendix/*.tex      codebook, wrangling log, AI-use statement
#         report/static/references.bib      data citation, data dictionary, R and packages
#         report/static/figures/*           copies of the figures the report uses
# Stops:  if a figure or table the report needs is missing.

out_dir <- file.path("report", "static")
for (d in c("tables", "appendix", "figures")) dir.create(file.path(out_dir, d), showWarnings = FALSE, recursive = TRUE)
tab <- function(f) utils::read.csv(file.path("output", "tables", f), stringsAsFactors = FALSE, check.names = FALSE)
kv  <- function(f) { d <- tab(f); stats::setNames(as.list(d$value), d$measure) }

# ---- LaTeX helpers ------------------------------------------------------------------
uni <- c("≤" = "$\\leq$", "≥" = "$\\geq$", "–" = "--", "—" = "---",
         "−" = "$-$", "²" = "\\textsuperscript{2}", "…" = "\\ldots{}",
         "‘" = "`", "’" = "'", "“" = "``", "”" = "''", "×" = "$\\times$",
         "→" = "$\\rightarrow$", "é" = "\\'{e}", " " = "~")
esc <- function(x) {
  x <- as.character(x); x[is.na(x)] <- ""
  x <- gsub("\\", "\001", x, fixed = TRUE)
  for (ch in c("&", "%", "$", "#", "_", "{", "}")) x <- gsub(ch, paste0("\\", ch), x, fixed = TRUE)
  x <- gsub("~", "\\textasciitilde{}", x, fixed = TRUE)
  x <- gsub("^", "\\textasciicircum{}", x, fixed = TRUE)
  x <- gsub("\001", "\\textbackslash{}", x, fixed = TRUE)
  x <- gsub("<", "\\textless{}", gsub(">", "\\textgreater{}", x, fixed = TRUE), fixed = TRUE)
  for (u in names(uni)) x <- gsub(u, uni[[u]], x, fixed = TRUE)
  x
}
# Markdown inline text -> LaTeX: `code`, **bold**, _italic_ / *italic*, [text](link).
md_inline <- function(x) {
  vapply(x, function(s) {
    if (grepl("^_.+_$", s)) return(paste0("\\emph{", md_inline(sub("^_(.+)_$", "\\1", s)), "}"))  # whole line in italics
    s <- gsub("\\[([^]]+)\\]\\([^)]+\\)", "\\1", s)              # keep link text only
    parts <- strsplit(s, "`", fixed = TRUE)[[1]]
    if (substr(s, nchar(s), nchar(s)) == "`") parts <- c(parts, "")
    out <- vapply(seq_along(parts), function(i) {
      p <- parts[i]
      if (i %% 2 == 0) return(paste0("\\texttt{", esc(p), "}"))
      p <- esc(p)
      p <- gsub("\\*\\*([^*]+)\\*\\*", "\\\\textbf{\\1}", p)
      p <- gsub("(^|[ (])\\\\_([^_]+?)\\\\_($|[ .,;:)])", "\\1\\\\emph{\\2}\\3", p, perl = TRUE)
      p <- gsub("(^|[ (])\\*([^*]+)\\*($|[ .,;:)])", "\\1\\\\emph{\\2}\\3", p)
      p
    }, character(1))
    paste(out, collapse = "")
  }, character(1), USE.NAMES = FALSE)
}
# Column widths for a long table: proportional to typical cell length.
col_spec <- function(cells, total) {
  w <- apply(cells, 2, function(col) sqrt(max(4, stats::quantile(nchar(col), 0.9))))
  w <- w / sum(w) * total
  paste0(">{\\raggedright\\arraybackslash}p{", sprintf("%.2f", w), "\\linewidth}", collapse = "")
}
longtable <- function(header, cells, caption = NULL, label = NULL, size = "\\scriptsize", total = 0.98) {
  ncol <- length(header)
  total <- total - 0.012 * ncol                       # leave room for column gaps
  c(paste0("{", size, "\\setlength{\\tabcolsep}{3pt}"),
    paste0("\\begin{longtable}{", col_spec(rbind(header, cells), total), "}"),
    if (!is.null(caption)) paste0("\\caption{", caption, "}", if (!is.null(label)) paste0("\\label{", label, "}"), "\\\\"),
    "\\toprule", paste0(paste(paste0("\\textbf{", header, "}"), collapse = " & "), " \\\\"), "\\midrule\\endhead",
    "\\bottomrule\\endfoot",
    apply(cells, 1, function(r) paste0(paste(r, collapse = " & "), " \\\\")),
    "\\end{longtable}}")
}
# A whole markdown file -> LaTeX (headings, paragraphs, bullet lists, tables).
md_file <- function(path, drop_title = TRUE, lines = NULL) {
  L <- if (is.null(lines)) readLines(path, warn = FALSE, encoding = "UTF-8") else lines
  out <- character(0); i <- 1
  while (i <= length(L)) {
    l <- L[i]
    if (grepl("^\\|", l)) {                                    # table block
      j <- i; while (j <= length(L) && grepl("^\\|", L[j])) j <- j + 1
      rows <- lapply(L[i:(j - 1)], function(r) trimws(strsplit(gsub("^\\||\\|$", "", r), "|", fixed = TRUE)[[1]]))
      rows <- rows[!vapply(rows, function(r) all(grepl("^:?-+:?$", r)), logical(1))]
      n <- length(rows[[1]])
      cells <- do.call(rbind, lapply(rows[-1], function(r) md_inline(c(r, rep("", n))[1:n])))
      if (is.null(dim(cells))) cells <- matrix(cells, nrow = 1)
      wide <- n >= 7
      tbl <- longtable(md_inline(rows[[1]]), cells, size = if (wide) "\\tiny" else "\\scriptsize")
      out <- c(out, if (wide) "\\begin{landscape}" else NULL, tbl, if (wide) "\\end{landscape}" else NULL, "")
      i <- j; next
    }
    if (grepl("^# ", l)) { if (!drop_title) out <- c(out, paste0("\\section*{", md_inline(sub("^# ", "", l)), "}")); i <- i + 1; next }
    if (grepl("^## ", l)) { out <- c(out, paste0("\\subsection*{", md_inline(sub("^## ", "", l)), "}"), ""); i <- i + 1; next }
    if (grepl("^### ", l)) { out <- c(out, paste0("\\subsubsection*{", md_inline(sub("^### ", "", l)), "}"), ""); i <- i + 1; next }
    if (grepl("^\\s*[-*] ", l)) {                              # bullet list
      j <- i; items <- character(0)
      while (j <= length(L) && grepl("^\\s*[-*] ", L[j])) { items <- c(items, sub("^\\s*[-*] ", "", L[j])); j <- j + 1 }
      out <- c(out, "\\begin{itemize}", paste0("\\item ", md_inline(items)), "\\end{itemize}", "")
      i <- j; next
    }
    if (grepl("^<!--", l) || trimws(l) == "") { out <- c(out, ""); i <- i + 1; next }
    out <- c(out, md_inline(l)); i <- i + 1
  }
  out
}

# ---- Number formats ---------------------------------------------------------------------
n0  <- function(x) format(as.numeric(x), big.mark = ",", scientific = FALSE, trim = TRUE)
d   <- function(x, k) { v <- sprintf(paste0("%.", k, "f"), as.numeric(x)); sub("^-", "$-$", v) }
words <- c("zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten",
           "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen", "twenty")
word <- function(x, cap = FALSE) { w <- words[as.integer(x) + 1]; if (cap) paste0(toupper(substr(w, 1, 1)), substring(w, 2)) else w }
num_of <- function(s) as.numeric(gsub(",", "", regmatches(s, gregexpr("[0-9][0-9,.]*", s))[[1]]))

# ---- 1. Numbers quoted in the text ---------------------------------------------------------
f1 <- kv("fig01_score_distribution_summary.csv")
f2 <- kv("fig02_inspections_per_neighborhood_summary.csv"); f2t <- tab("fig02_inspections_per_neighborhood.csv")
f3 <- kv("fig03_priority1_count_summary.csv")
f4 <- tab("fig04_risk_level.csv")
f5 <- tab("fig05_score_by_neighborhood.csv"); f5s <- kv("fig05_score_by_neighborhood_summary.csv")
f6 <- tab("fig06_priority1_share_by_neighborhood.csv")
f7 <- tab("fig07_risk_level_by_neighborhood.csv")
f8 <- tab("fig08_score_by_priority1_result.csv"); f8s <- kv("fig08_score_by_priority1_result_summary.csv")
f9 <- tab("fig09_neighborhood_by_year.csv")
f10 <- tab("fig10_priority1_by_previous_result.csv")
ms_fit <- kv("model_score_fit.csv"); ms <- tab("model_score_estimates.csv")
mp_fit <- kv("model_pass_fit.csv");  mp <- tab("model_pass_estimates.csv")
conf <- tab("model_pass_confusion.csv"); cases <- tab("model_case_predictions.csv")
est <- function(m, term) m$estimate[m$term == term]

top_k <- num_of(grep("^Top [0-9]+ neighborhoods: inspections", names(f2), value = TRUE)[1])  # "Top 4 ..." in the figure 2 summary
top4 <- sum(f2t$inspections[f2t$rank <= top_k])
f4n  <- function(level, col) f4[[col]][f4$risk_level == level]
nb   <- f6[f6$neighborhood != "(no neighborhood)", ]
big6 <- nb[nb$inspections >= 30, ]; lo6 <- big6[which.min(big6$share_pct), ]; hi6 <- big6[which.max(big6$share_pct), ]
at100 <- nb[nb$share_pct == 100, ]
big7 <- f7[f7$inspections >= 30 & f7$neighborhood != "(no neighborhood)", ]
hi7 <- big7[which.max(big7$level23_pct), ]; lo7 <- big7[which.min(big7$level23_pct), ]
f5n  <- f5[f5$neighborhood != "(no neighborhood)", ]
hi5 <- f5n[which.max(f5n$median), ][1, ]; lo5 <- f5n[which.min(f5n$median), ][1, ]
drawn <- f9[f9$drawn == "yes", ]   # the neighborhoods drawn in figure 9 (30 or more inspections)
yrs <- sort(unique(f9$year))
above_all <- sum(tapply(drawn$diff_from_city_pp > 0, drawn$neighborhood, function(v) length(v) == length(yrs) && all(v)))
below_all <- sum(tapply(drawn$diff_from_city_pp < 0, drawn$neighborhood, function(v) length(v) == length(yrs) && all(v)))
city <- function(y, what) {
  # city figures by year come from the figure 9 summary table
  s <- kv("fig09_neighborhood_by_year_summary.csv")[[paste0("City ", y, ": inspections, median score, with a Priority 1 violation")]]
  v <- num_of(s); switch(what, n = v[1], median = v[2], with = v[3], pct = v[4]) }
p10 <- kv("fig10_priority1_by_previous_result_summary.csv")
after_p1 <- num_of(p10[["After a Priority 1 violation: with one again (%)"]])
after_no <- num_of(p10[["After no Priority 1 violation: with one (%)"]])
big10 <- num_of(p10[["Same, 30 or more only"]]); n10 <- num_of(p10[["Neighborhoods: 30 or more with a previous result / fewer than 30"]])[1]
months <- abs(ms$estimate[grepl("^month", ms$term)])
correct <- num_of(mp_fit[["Classified correctly (cutoff 0.5)"]]); naive <- num_of(mp_fit[["Correct by always guessing the more common category"]])
below0 <- num_of(mp_fit[["Predictions below 0"]])[1]
case <- function(k, col) cases[[col]][cases$case == k]
city_2026 <- city(max(yrs), "n")
prov <- readLines(file.path("documentation", "data_provenance.md"), warn = FALSE)
accessed <- as.Date(sub(".*\\| ([0-9]{4}-[0-9]{2}-[0-9]{2}) [0-9:]+ [A-Z]+ \\|$", "\\1", grep("^\\| Data file \\|", prov, value = TRUE)))
snapshot <- paste(as.integer(format(accessed, "%d")), format(accessed, "%B %Y"))

N <- list(
  # Figure 1
  ScoreMedian = n0(f1[["Median score"]]), ScoreMean = d(f1[["Mean score"]], 2),
  ScoreQone = n0(f1[["First quartile"]]), ScoreQthree = n0(f1[["Third quartile"]]),
  PerfectN = n0(f1[["Scoring 100 (n)"]]), PerfectPct = d(f1[["Scoring 100 (% of n)"]], 1),
  ScoreMin = n0(f1[["Minimum"]]),
  # Figure 2
  TopNbhdN = n0(f2t$inspections[f2t$rank == 1]), TopNbhdRest = n0(f2t$restaurants[f2t$rank == 1]),
  TopFourN = n0(top4), TopFourPct = d(100 * top4 / sum(f2t$inspections), 1),
  SmallNbhdN = n0(sum(f2t$inspections < 30 & f2t$neighborhood != "(no neighborhood)")), NbhdRows = n0(nrow(f2t)),
  # Figure 3
  AnyPoneN = n0(sum(tab("fig03_priority1_count.csv")$inspections[tab("fig03_priority1_count.csv")$n_priority1 >= 1])),
  AnyPonePct = d(num_of(f3[["At least one Priority 1 violation: % of all"]]), 1),
  TwoPoneN = n0(num_of(f3[["2 or more: n"]])), TwoPonePct = d(num_of(f3[["2 or more: % of all"]]), 1),
  # Figure 4
  LevelOneN = n0(f4n(1, "inspections")), LevelOnePct = d(f4n(1, "share_pct"), 1),
  LevelTwoN = n0(f4n(2, "inspections")), LevelTwoPct = d(f4n(2, "share_pct"), 1),
  LevelThreeN = n0(f4n(3, "inspections")), LevelThreePct = d(f4n(3, "share_pct"), 1),
  # Figure 5
  CityMedian = n0(f5s[["Median score, all inspections"]]),
  HighMedian = n0(hi5$median), HighMedianN = n0(hi5$inspections), LowMedian = n0(lo5$median), LowMedianN = n0(lo5$inspections),
  # Figure 6
  BigNbhdN = n0(nrow(big6)), LowShare = d(lo6$share_pct, 1), LowShareWith = n0(lo6$with_p1), LowShareN = n0(lo6$inspections),
  HighShare = d(hi6$share_pct, 1), HighShareWith = n0(hi6$with_p1), HighShareN = n0(hi6$inspections),
  AllPoneMaxN = n0(max(at100$inspections)),
  # Figure 7
  HighMix = d(hi7$level23_pct, 1), HighMixWith = n0(hi7$level23), HighMixN = n0(hi7$inspections),
  LowMix = sub("\\.0$", "", d(lo7$level23_pct, 1)), LowMixWith = n0(lo7$level23), LowMixN = n0(lo7$inspections),
  # Figure 8
  MedianNoPone = n0(f8$median[f8$pass_no_p1 == 1]), MedianPone = n0(f8$median[f8$pass_no_p1 == 0]),
  OverlapN = n0(num_of(f8s[["No-violation inspections scoring within the other group's range (32 to 96): n (%)"]])[1]),
  OverlapPct = d(num_of(f8s[["No-violation inspections scoring within the other group's range (32 to 96): n (%)"]])[2], 1),
  # Figure 9
  ShareYearA = d(city(yrs[1], "pct"), 1), WithYearA = n0(city(yrs[1], "with")), NYearA = n0(city(yrs[1], "n")),
  ShareYearB = d(city(yrs[2], "pct"), 1), ShareYearC = d(city(yrs[3], "pct"), 1),
  ShareYearD = d(city(yrs[4], "pct"), 1), WithYearD = n0(city(yrs[4], "with")), NYearD = n0(city(yrs[4], "n")),
  MedianYearC = n0(city(yrs[3], "median")), MedianYearD = n0(city(yrs[4], "median")),
  AboveAllYears = word(above_all, cap = TRUE), BelowAllYears = word(below_all),
  # Figure 10
  AfterPonePct = d(after_p1[3], 1), AfterPoneWith = n0(after_p1[1]), AfterPoneN = n0(after_p1[2]),
  AfterNonePct = d(after_no[3], 1), AfterNoneWith = n0(after_no[1]), AfterNoneN = n0(after_no[2]),
  PatternNbhd = n0(big10[1]), PatternOf = n0(n10),
  # Score model
  ScoreRsq = d(ms_fit[["R-squared"]], 3), ScoreRsqTwo = d(ms_fit[["R-squared"]], 2), ScoreRMSE = d(ms_fit[["Root mean squared error (points)"]], 1),
  ScorePrev = d(est(ms, "prev_score"), 2), ScoreLevelTwo = d(est(ms, "risk_level2"), 1), ScoreLevelThree = d(est(ms, "risk_level3"), 1),
  ScoreWardFour = d(abs(est(ms, "ward4")), 1), MonthMin = d(min(months), 0), MonthMax = d(max(months), 0),
  # Pass model
  PassRsq = d(mp_fit[["R-squared"]], 3), PassRsqTwo = d(mp_fit[["R-squared"]], 2),
  PassPrev = d(100 * est(mp, "prev_score"), 1), PassPrevPass = d(100 * est(mp, "prev_pass_no_p1"), 1),
  PassLevelTwo = d(100 * est(mp, "risk_level2"), 1),
  CorrectN = n0(correct[1]), ModelRows = n0(correct[2]), CorrectPct = d(correct[3], 1),
  NaiveN = n0(naive[1]), NaivePct = d(naive[3], 1), BeatsNaive = d(correct[3] - naive[3], 0),
  BelowZero = n0(below0),
  # Cases
  CaseAPrev = n0(case(1, "prev_score")), CaseAScore = d(case(1, "predicted_score_points"), 1), CaseAProb = d(case(1, "predicted_probability_no_p1"), 2),
  CaseBPrev = n0(case(2, "prev_score")), CaseBScore = d(case(2, "predicted_score_points"), 1), CaseBProb = d(case(2, "predicted_probability_no_p1"), 2),
  CaseCPrev = n0(case(3, "prev_score")), CaseCScore = d(case(3, "predicted_score_points"), 1), CaseCProb = d(case(3, "predicted_probability_no_p1"), 2),
  # Limitations
  NoPrevDropped = n0(city_2026 - as.numeric(ms_fit[["Rows in the model file"]])),
  NoNbhdN = n0(f2t$inspections[f2t$neighborhood == "(no neighborhood)"]),
  SnapshotDate = snapshot
)

# Numbers added for the full report structure
min_n <- num_of(grep("fewer than [0-9]+ inspections", names(f2), value = TRUE)[1])
corr_n <- as.matrix(tab("corr_rows_used.csv")[, -1])
N <- c(N, list(
  YearA = yrs[1], YearB = yrs[2], YearC = yrs[3], YearD = yrs[4], NextYear = max(yrs) + 1,
  MinInspections = n0(min_n), Cutoff = mp_fit[["Cutoff for a predicted yes"]],
  PerfectScore = n0(f1[["Maximum"]]), Inspections = n0(f1[["Inspections (n)"]]),
  CorrRowsMin = n0(min(corr_n)), CorrRowsMax = n0(max(corr_n)),
  TopCount = n0(top_k),
  AllShare = n0(unique(at100$share_pct)), YearsWord = word(length(yrs)),
  # neighborhood names quoted in the text, so they follow the data
  TopNbhdName = esc(f2t$neighborhood[f2t$rank == 1]),
  HighMedianName = esc(hi5$neighborhood), LowMedianName = esc(lo5$neighborhood),
  LowShareName = esc(lo6$neighborhood), HighShareName = esc(hi6$neighborhood),
  HighMixName = esc(hi7$neighborhood), LowMixName = esc(lo7$neighborhood)
))

nums <- c("% Written by scripts/16_report_static.R from output/tables. Do not edit by hand: rerun the script.",
          "% Every number quoted in the report text is one of these commands.",
          sprintf("\\newcommand{\\%s}{%s}", names(N), unlist(N)))
writeLines(nums, file.path(out_dir, "numbers.tex"))

# ---- 2. Tables from output/tables -----------------------------------------------------------------
p_fmt <- function(p) vapply(p, function(v) {
  if (is.na(v)) return("")
  if (v < 0.001) { e <- floor(log10(v)); m <- v / 10^e; return(sprintf("$%.1f\\times10^{%d}$", m, e)) }
  sprintf("%.3f", v) }, character(1))
kv_table <- function(f, caption, label, file) {
  dd <- tab(f)
  writeLines(c("% Written by scripts/16_report_static.R from output/tables/", paste0("% ", f),
               "\\begin{table}[htbp]\\centering\\small", paste0("\\caption{", caption, "}\\label{", label, "}"),
               "\\begin{tabular}{p{0.55\\linewidth}p{0.35\\linewidth}}", "\\toprule",
               "\\textbf{Measure} & \\textbf{Value} \\\\", "\\midrule",
               paste0(esc(dd$measure), " & ", esc(n0_if(dd$value)), " \\\\"),
               "\\bottomrule", "\\end{tabular}", "\\end{table}"), file.path(out_dir, "tables", file))
}
n0_if <- function(v) { v <- as.character(v); k <- grepl("^[0-9]{4,}$", v); v[k] <- n0(v[k]); v }
est_table <- function(f, caption, label, file, unit) {
  dd <- tab(f)
  cells <- cbind(esc(dd$label), d(dd$estimate, 4), d(dd$std_error, 4), d(dd$t_value, 2), p_fmt(dd$p_value),
                 ifelse(is.na(dd$rows_in_group), "", n0(dd$rows_in_group)))
  writeLines(c("% Written by scripts/16_report_static.R from output/tables/", paste0("% ", f),
               longtable(c("Term", paste0("Estimate (", unit, ")"), "Std. error", "t", "p", "Rows in group"), cells,
                         caption = caption, label = label, size = "\\footnotesize")),
             file.path(out_dir, "tables", file))
}
kv_table("model_score_fit.csv", "Score model: fit and rows used.", "tab:score-fit", "score_fit.tex")
est_table("model_score_estimates.csv", "Score model: estimated coefficients. Each category is compared with the comparison group named in Table~\\ref{tab:score-fit}.",
          "tab:score-est", "score_estimates.tex", "points")
kv_table("model_pass_fit.csv", "Pass model (linear probability model): fit, predicted probabilities and classification.", "tab:pass-fit", "pass_fit.tex")
est_table("model_pass_estimates.csv", "Pass model: estimated coefficients. Each category is compared with the comparison group named in Table~\\ref{tab:pass-fit}.",
          "tab:pass-est", "pass_estimates.tex", "probability")
writeLines(c("% Written by scripts/16_report_static.R from output/tables/model_pass_confusion.csv",
             "\\begin{table}[htbp]\\centering\\small",
             "\\caption{Pass model: predicted against actual result, calling a predicted probability of 0.5 or more a yes.}\\label{tab:pass-confusion}",
             "\\begin{tabular}{lrrr}", "\\toprule",
             "\\textbf{Predicted} & \\textbf{Actual yes} & \\textbf{Actual no} & \\textbf{Total} \\\\", "\\midrule",
             paste0(esc(conf$predicted), " & ", n0(conf$actual_yes), " & ", n0(conf$actual_no), " & ", n0(conf$total), " \\\\"),
             "\\bottomrule", "\\end{tabular}", "\\end{table}"), file.path(out_dir, "tables", "pass_confusion.tex"))
case_rows <- setdiff(names(cases), "case")
case_cells <- t(vapply(case_rows, function(col) sub("^-([0-9])", "$-$\\1", esc(n0_if(as.character(cases[[col]])))), character(nrow(cases))))
writeLines(c("% Written by scripts/16_report_static.R from output/tables/model_case_predictions.csv",
             "\\begin{table}[htbp]\\centering\\footnotesize",
             "\\caption{Predictions from both models for the three cases.}\\label{tab:cases}",
             paste0("\\begin{tabular}{>{\\raggedright\\arraybackslash}p{0.24\\linewidth}",
                    paste(rep(">{\\raggedright\\arraybackslash}p{0.22\\linewidth}", nrow(cases)), collapse = ""), "}"),
             "\\toprule", paste0("\\textbf{Item} & ", paste(paste0("\\textbf{Case ", cases$case, "}"), collapse = " & "), " \\\\"), "\\midrule",
             paste0(esc(gsub("_", " ", case_rows)), " & ", apply(case_cells, 1, paste, collapse = " & "), " \\\\"),
             "\\bottomrule", "\\end{tabular}", "\\end{table}"), file.path(out_dir, "tables", "cases.tex"))


# ---- 3. More tables: key variables, cleaning steps, model predictors, correlations ----------------------
md_table_rows <- function(lines, header_pattern) {
  # rows of the first markdown table whose header line matches header_pattern
  h <- grep(header_pattern, lines)[1]
  j <- h + 2; rows <- list()
  while (j <= length(lines) && grepl("^\\|", lines[j])) {
    rows[[length(rows) + 1]] <- trimws(strsplit(gsub("^\\||\\|$", "", lines[j]), "|", fixed = TRUE)[[1]])
    j <- j + 1
  }
  list(header = trimws(strsplit(gsub("^\\||\\|$", "", lines[h]), "|", fixed = TRUE)[[1]]), rows = rows)
}
cb_lines <- readLines(file.path("documentation", "codebook.md"), warn = FALSE, encoding = "UTF-8")
cb <- md_table_rows(cb_lines, "^\\| Name \\| Label")
cb_df <- as.data.frame(do.call(rbind, lapply(cb$rows, function(r) r[seq_along(cb$header)])), stringsAsFactors = FALSE)
names(cb_df) <- cb$header
cb_df$var <- gsub("`", "", cb_df$Name)

# Key variables: the variables the sub-questions and the models use (documentation/eda_plan.md,
# documentation/model_plan.md), in codebook order.
key_vars <- c("facility_id", "inspection_id", "score", "pass_no_p1", "n_priority1", "risk_level",
              "neighborhood", "ward", "year", "month", "prev_score", "prev_pass_no_p1")
kd <- cb_df[cb_df$var %in% key_vars, ]
kcols <- intersect(c("Name", "Label", "Type", "Units", "Missing"), names(kd))
writeLines(c("% Written by scripts/16_report_static.R from documentation/codebook.md",
             longtable(kcols,
                       matrix(md_inline(as.matrix(kd[, kcols])), ncol = length(kcols)),
                       caption = "Key variables in the processed data (from the codebook, Appendix~\\ref{app:codebook}).",
                       label = "tab:key-vars", size = "\\footnotesize")),
           file.path(out_dir, "tables", "key_variables.tex"))

# Cleaning steps that changed the number of rows, from every table in the wrangling log.
wl_lines <- readLines(file.path("documentation", "wrangling_log.md"), warn = FALSE, encoding = "UTF-8")
wl_rows <- lapply(grep("^\\| [0-9]+ \\|", wl_lines, value = TRUE),
                  function(r) trimws(strsplit(gsub("^\\||\\|$", "", r), "|", fixed = TRUE)[[1]]))
wl <- as.data.frame(do.call(rbind, wl_rows), stringsAsFactors = FALSE)
names(wl) <- c("step", "script", "what", "why", "before", "after")
wl$b <- as.numeric(gsub(",", "", wl$before)); wl$a <- as.numeric(gsub(",", "", wl$after))
wl <- wl[wl$b != wl$a, ]
wl <- wl[order(as.integer(wl$step)), ]
writeLines(c("% Written by scripts/16_report_static.R from documentation/wrangling_log.md (steps whose row count changed)",
             longtable(c("Step", "What changed", "Why", "Rows before", "Rows after"),
                       cbind(wl$step, md_inline(wl$what), md_inline(wl$why), wl$before, wl$after),
                       caption = "Cleaning steps that changed the number of rows (from the wrangling log, Appendix~\\ref{app:wrangling}).",
                       label = "tab:cleaning", size = "\\footnotesize")),
           file.path(out_dir, "tables", "cleaning_steps.tex"))

# How the models code the predictors (codebook section).
pc <- md_table_rows(cb_lines, "^\\| Variable \\| How it enters the models")
pcm <- do.call(rbind, lapply(pc$rows, md_inline))
writeLines(c("% Written by scripts/16_report_static.R from documentation/codebook.md (How the models code the predictors)",
             "\\begin{table}[htbp]\\centering\\small",
             "\\caption{Predictors used in both models and how each enters the models.}\\label{tab:predictors}",
             "\\begin{tabular}{>{\\raggedright\\arraybackslash}p{0.22\\linewidth}>{\\raggedright\\arraybackslash}p{0.5\\linewidth}>{\\raggedright\\arraybackslash}p{0.18\\linewidth}}",
             "\\toprule", paste0(paste(paste0("\\textbf{", md_inline(pc$header), "}"), collapse = " & "), " \\\\"), "\\midrule",
             apply(pcm, 1, function(r) paste0(paste(r, collapse = " & "), " \\\\")),
             "\\bottomrule", "\\end{tabular}", "\\end{table}"), file.path(out_dir, "tables", "predictors.tex"))

# Correlation matrix (all processed rows; pairwise), numbered so it fits the page.
cm <- tab("corr_matrix.csv")
lab_to_var <- stats::setNames(cb_df$var, cb_df$Label)
cm_names <- vapply(cm$Variable, function(l) {
  l2 <- sub(" \\(no label yet\\)$", "", l)
  if (!is.null(lab_to_var[l2]) && !is.na(lab_to_var[l2])) lab_to_var[[l2]] else l2 }, character(1))
vals <- as.matrix(cm[, -1])
cells <- matrix(d(vals, 2), nrow = nrow(vals)); diag(cells) <- "1"
k <- seq_len(nrow(vals))
writeLines(c("% Written by scripts/16_report_static.R from output/tables/corr_matrix.csv and corr_rows_used.csv",
             "\\begin{table}[htbp]\\centering\\scriptsize\\setlength{\\tabcolsep}{2.5pt}",
             "\\caption{Correlation matrix of the numeric variables in the processed data (Pearson; each pair uses the rows where both values are present, from \\CorrRowsMin{} to \\CorrRowsMax{} rows). Columns are numbered as the rows.}\\label{tab:corr}",
             paste0("\\begin{tabular}{l", paste(rep("r", length(k)), collapse = ""), "}"), "\\toprule",
             paste0("\\textbf{Variable} & ", paste(paste0("\\textbf{", k, "}"), collapse = " & "), " \\\\"), "\\midrule",
             paste0(k, ". \\texttt{", esc(cm_names), "} & ", apply(cells, 1, paste, collapse = " & "), " \\\\"),
             "\\bottomrule", "\\end{tabular}", "\\end{table}"), file.path(out_dir, "tables", "correlation_matrix.tex"))

# ---- 4. Fitted equations, built from the estimate tables ---------------------------------------------------
term_tex <- function(term) {
  if (term == "prev_score") return("\\text{prev\\_score}")
  if (term == "prev_pass_no_p1") return("\\text{prev\\_pass\\_no\\_p1}")
  for (v in c("risk_level", "month", "ward")) if (startsWith(term, v)) {
    lvl <- sub(paste0("^", v), "", term)
    return(paste0("[\\text{", esc(v), "} = \\text{", esc(lvl), "}]"))
  }
  stop("Unknown term: ", term)
}
equation <- function(f, lhs, label, per_line = 3) {
  e <- tab(f)
  terms <- vapply(seq_len(nrow(e))[-1], function(i) {
    b <- e$estimate[i]
    paste0(if (b < 0) "- " else "+ ", sprintf("%.4f", abs(b)), "\\,", term_tex(e$term[i]))
  }, character(1))
  lines <- split(terms, ceiling(seq_along(terms) / per_line))
  body <- vapply(seq_along(lines), function(j) paste0(if (j == 1) paste0(lhs, " &= ", sprintf("%.4f", e$estimate[1]), " ") else "&\\quad ",
                                                       paste(lines[[j]], collapse = " ")), character(1))
  c(paste0("% Written by scripts/16_report_static.R from output/tables/", f),
    paste0("\\begin{equation}\\label{", label, "}"), "\\begin{split}",
    paste0(body, c(rep(" \\\\", length(body) - 1), "")),
    "\\end{split}", "\\end{equation}")
}
writeLines(equation("model_score_estimates.csv", "\\widehat{\\text{score}}", "eq:score"),
           file.path(out_dir, "tables", "score_equation.tex"))
writeLines(equation("model_pass_estimates.csv", "\\widehat{P}(\\text{pass\\_no\\_p1} = 1)", "eq:pass"),
           file.path(out_dir, "tables", "pass_equation.tex"))

# ---- 5. Title page details, sub-question headings, problem statements ---------------------------------------
rd <- readLines("README.md", warn = FALSE, encoding = "UTF-8")
field <- function(name) trimws(sub(paste0("^\\*\\*", name, ":\\*\\*"), "", grep(paste0("^\\*\\*", name, ":\\*\\*"), rd, value = TRUE)[1]))
link <- function(pattern) {
  r <- grep(pattern, rd, value = TRUE)[1]
  cell <- trimws(tail(strsplit(gsub("^\\||\\|$", "", r), "|", fixed = TRUE)[[1]], 1))
  u <- regmatches(cell, regexpr("https?://[^ )>]+", cell))
  if (length(u)) paste0("\\url{", u, "}") else esc(cell)      # placeholder text kept as written
}
repo <- sub("\\.git$", "", system2("git", c("remote", "get-url", "origin"), stdout = TRUE))
st <- md_table_rows(rd, "^\\| # \\| Type \\| Statement")
eda <- readLines(file.path("documentation", "eda_plan.md"), warn = FALSE, encoding = "UTF-8")
sq <- md_table_rows(eda, "^\\| # \\| Sub-question")
nm <- c("One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten")
writeLines(c("% Written by scripts/16_report_static.R from README.md and documentation/eda_plan.md. Do not edit by hand.",
  paste0("\\newcommand{\\ProjectTitle}{", md_inline(sub("^# ", "", rd[1])), "}"),
  paste0("\\newcommand{\\AuthorName}{", md_inline(field("Author")), "}"),
  paste0("\\newcommand{\\CourseName}{", md_inline(field("Course")), "}"),
  paste0("\\newcommand{\\RepoURL}{\\url{", repo, "}}"),
  paste0("\\newcommand{\\InteractiveURL}{", link("^\\| Interactive report"), "}"),
  paste0("\\newcommand{\\RecordingURL}{", link("^\\| Video recording"), "}"),
  vapply(seq_along(st$rows), function(i) paste0("\\newcommand{\\Statement", nm[i], "}{", md_inline(st$rows[[i]][3]), "}"), character(1)),
  vapply(seq_along(st$rows), function(i) paste0("\\newcommand{\\Statement", nm[i], "Type}{", md_inline(st$rows[[i]][2]), "}"), character(1)),
  vapply(seq_along(sq$rows), function(i) paste0("\\newcommand{\\SubQ", nm[i], "}{", md_inline(sq$rows[[i]][2]), "}"), character(1))),
  file.path(out_dir, "meta.tex"))

# ---- 6. Appendices -------------------------------------------------------------------------------------------
writeLines(c("% Written by scripts/16_report_static.R from documentation/codebook.md. Do not edit by hand.",
             md_file(file.path("documentation", "codebook.md"))), file.path(out_dir, "appendix", "codebook.tex"))
writeLines(c("% Written by scripts/16_report_static.R from documentation/wrangling_log.md. Do not edit by hand.",
             md_file(file.path("documentation", "wrangling_log.md"))), file.path(out_dir, "appendix", "wrangling_log.tex"))
ai_from <- grep("^## AI-use statement", rd) + 1
ai_to <- c(grep("^## ", rd), length(rd) + 1); ai_to <- min(ai_to[ai_to > ai_from]) - 1
writeLines(c("% Written by scripts/16_report_static.R from the AI-use statement in README.md. Do not edit by hand.",
             md_file(lines = rd[ai_from:ai_to])), file.path(out_dir, "appendix", "ai_use.tex"))

# ---- 7. Bibliography: data, data dictionary, R and the packages the scripts load ----------------------------------
url_of <- function(label) sub("^.*\\| (https?://[^ |]+) \\|.*$", "\\1", grep(paste0("^\\| ", label, " \\|"), prov, value = TRUE)[1])
yr <- format(accessed, "%Y")
cbt <- paste(cb_lines, collapse = " ")
dict_updated <- regmatches(cbt, regexpr("last updated [A-Z][a-z]+ [0-9]{4}", cbt))
dict_year <- sub(".* ", "", dict_updated)
pkgs <- c("curl", "digest", "dplyr", "ggplot2", "jsonlite", "lubridate", "readr", "tibble", "tidyr")
bib_entry <- function(pkg, key) {
  b <- utils::toBibtex(if (is.null(pkg)) utils::citation() else utils::citation(pkg, auto = TRUE)[1])
  b <- as.character(b); b[1] <- sub("\\{,?$", paste0("{", key, ","), b[1]); b
}
writeLines(c("% Written by scripts/16_report_static.R from documentation/data_provenance.md, the codebook and R's citation().",
  "@misc{mpls_food_inspections,",
  "  author       = {{Minneapolis Health Department, Environmental Health}},",
  "  title        = {Food Inspections (Bulk Health Inspections Data)},",
  paste0("  year         = {", yr, "},"),
  "  howpublished = {City of Minneapolis Open Data portal},",
  paste0("  url          = {", url_of("Open data page"), "},"),
  paste0("  note         = {CSV file \\texttt{Food\\_Inspections.csv}, downloaded ", format(accessed, "%Y-%m-%d"), ". License: CC0 1.0}"),
  "}", "",
  "@misc{mpls_data_dictionary,",
  "  author       = {{Minneapolis Health Department, Environmental Health}},",
  "  title        = {Bulk Data Field Descriptions},",
  paste0("  year         = {", dict_year, "},"),
  "  howpublished = {City of Minneapolis},",
  paste0("  url          = {", url_of("Data dictionary"), "},"),
  paste0("  note         = {Data dictionary for the food inspections data, ", dict_updated, ". Accessed ", format(accessed, "%Y-%m-%d"), "}"),
  "}", "",
  bib_entry(NULL, "R"), "",
  unlist(lapply(pkgs, function(p) c(bib_entry(p, paste0("pkg_", p)), "")))),
  file.path(out_dir, "references.bib"))

# ---- 8. Figures -------------------------------------------------------------------------------------------------------
figs <- c(sprintf("fig%02d_%s.pdf", 1:10, c("score_distribution", "inspections_per_neighborhood", "priority1_count", "risk_level",
          "score_by_neighborhood", "priority1_share_by_neighborhood", "risk_level_by_neighborhood",
          "score_by_priority1_result", "neighborhood_by_year", "priority1_by_previous_result")),
          "model_score_predicted_vs_actual.pdf", "model_score_errors_vs_predicted.pdf", "model_pass_predicted_by_actual.pdf",
          "corr_heatmap.png")
src <- file.path("output", "figures", figs)
if (any(!file.exists(src))) stop("Missing figure(s): ", paste(src[!file.exists(src)], collapse = ", "))
dst <- file.path(out_dir, "figures", basename(src))
same <- file.exists(dst) & tools::md5sum(src) == ifelse(file.exists(dst), tools::md5sum(dst), "")
invisible(file.copy(src[!same], dst[!same], overwrite = TRUE))

cat("Wrote", length(N), "numbers, 12 tables and equations, 3 appendices, the bibliography and", length(figs),
    "figures (", sum(!same), "copied) to report/static/\n")
