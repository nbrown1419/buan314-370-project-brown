# 06_explore.R
# Exploration tables: one summary table for each sub-question in
# documentation/eda_plan.md, saved to output/tables/ as qNN_*.csv
# (sub-question 3 has two parts: q03a and q03b).
#
# Numbers only: no charts and no interpretation. Every mean, median and
# percentage sits next to the count it is based on. Every table has a column
# "Fewer than 30 rows" that says "yes" for any group (table row) based on
# fewer than 30 inspections.
#
# Column headings use the variable labels from documentation/codebook.md.
# Where the codebook label is still blank (an UNDOCUMENTED variable whose
# label the analyst has not written yet), the heading uses the variable name
# with "(no label yet)". Rerun after filling a label and the heading updates.
#
# Choices that change nothing in the data:
#   - The 93 inspections with no neighborhood are shown as their own row,
#     "(no neighborhood)", in every neighborhood table, not dropped.
#   - Flagged rows (same_day_pair, score_mismatch, low_inspection_id) are
#     included as they are.
#   - Quartiles use R's default method (type 7), the same as a spreadsheet's
#     QUARTILE.INC, so the numbers can be rechecked in a spreadsheet.
#
# Reads:  data/processed/restaurant_inspections.rds, documentation/codebook.md
# Writes: output/tables/q01_*.csv ... q12_*.csv, and all of them in one file,
#         output/tables/exploration_tables.md, for reading
# Run from the project root. Nothing random, so no seed is needed.

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(tidyr)
})

dat <- readRDS(file.path("data", "processed", "restaurant_inspections.rds"))
out_dir <- file.path("output", "tables")
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# ---- Labels from the codebook ----
cb_lines <- readLines(file.path("documentation", "codebook.md"), warn = FALSE)
cb_rows  <- grep("^\\| `[a-z0-9_]+` \\|", cb_lines, value = TRUE)
cb_cells <- lapply(cb_rows, function(r) trimws(strsplit(gsub("^\\||\\|$", "", r), "\\|")[[1]]))
labels   <- setNames(vapply(cb_cells, `[`, "", 2),
                     gsub("`", "", vapply(cb_cells, `[`, "", 1)))
lab <- function(v) {
  if (!v %in% names(labels)) stop("Variable not in the codebook: ", v)
  if (nzchar(labels[[v]])) labels[[v]] else paste0(v, " (no label yet)")
}

# ---- Helpers ----
NO_HOOD <- "(no neighborhood)"
dat <- dat %>% mutate(hood = ifelse(is.na(neighborhood), NO_HOOD, neighborhood))
small <- function(n) ifelse(n < 30, "yes", "")
pct   <- function(k, n) round(100 * k / n, 1)
r2    <- function(x) round(x, 2)
q     <- function(x, p) unname(quantile(x, p, type = 7))
p1_text <- c(`0` = "0 = at least one Priority 1 violation", `1` = "1 = no Priority 1 violation")

H <- list(                                     # headings used more than once
  hood  = lab("neighborhood"),
  n     = "Inspections (n)",
  small = "Fewer than 30 rows",
  score = lab("score"),
  p1    = lab("pass_no_p1"),
  np1   = lab("n_priority1"),
  risk  = lab("risk_level"),
  year  = lab("year"),
  prev  = lab("prev_pass_no_p1")
)
withP1 <- paste0(H$p1, " = 0 (at least one Priority 1 violation)")

md <- c("# Exploration tables",
        "",
        "_Written by `scripts/06_explore.R`. Numbers only. The same tables are saved as CSV files in this folder. Rerun the script rather than editing by hand._")
md_table <- function(tab) {
  cells <- as.data.frame(lapply(tab, function(x) ifelse(is.na(x), "", as.character(x))),
                         check.names = FALSE)
  c(paste0("| ", paste(names(tab), collapse = " | "), " |"),
    paste0("|", paste(rep("---", ncol(tab)), collapse = "|"), "|"),
    apply(cells, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |")))
}
save <- function(tab, name, title) {
  path <- file.path(out_dir, paste0(name, ".csv"))
  write_csv(tab, path, na = "")
  n_small <- if (H$small %in% names(tab)) sum(tab[[H$small]] == "yes") else 0
  md <<- c(md, "", paste("##", title), "",
           sprintf("File: `%s`. %d rows; %d flagged as fewer than 30 rows.", path, nrow(tab), n_small),
           "", md_table(tab))
  cat(sprintf("%-46s %4d rows, %3d flagged fewer than 30\n", path, nrow(tab), n_small))
  invisible(path)
}

# ---- Q1: distribution of scores ----
s <- dat$score
t1 <- tibble(
  !!H$n                                 := length(s),
  !!paste(H$score, "- mean")             := r2(mean(s)),
  !!paste(H$score, "- median")           := median(s),
  !!paste(H$score, "- first quartile")   := q(s, .25),
  !!paste(H$score, "- third quartile")   := q(s, .75),
  !!paste(H$score, "- minimum")          := min(s),
  !!paste(H$score, "- maximum")          := max(s),
  !!"Inspections scoring 100 (n)"        := sum(s == 100),
  !!"Inspections scoring 100 (%)"        := pct(sum(s == 100), length(s)),
  !!H$small                              := small(length(s))
)
save(t1, "q01_score_distribution", "Q1  How are routine inspection scores distributed?")

# ---- Q2: inspections and restaurants per neighborhood ----
t2 <- dat %>%
  group_by(hood) %>%
  summarise(n = n(), restaurants = n_distinct(facility_id), .groups = "drop") %>%
  arrange(desc(n), hood) %>%
  mutate(share = pct(n, sum(n)), total = sum(n), flag = small(n)) %>%
  transmute(!!H$hood := hood,
            !!H$n := n,
            !!"All inspections (n)" := total,
            !!"Share of all inspections (%)" := share,
            !!paste0(lab("facility_id"), " - distinct restaurants (n)") := restaurants,
            !!H$small := flag)
save(t2, "q02_inspections_per_neighborhood", "Q2  Inspections and restaurants per neighborhood")

# ---- Q3a: Priority 1 result ----
t3a <- dat %>%
  count(pass_no_p1) %>%
  mutate(total = sum(n), share = pct(n, total)) %>%
  transmute(!!H$p1 := p1_text[as.character(pass_no_p1)],
            !!H$n := n, !!"All inspections (n)" := total,
            !!"Share of all inspections (%)" := share, !!H$small := small(n))
save(t3a, "q03a_priority1_result", "Q3a  Inspections with and without a Priority 1 violation")

# ---- Q3b: number of Priority 1 violations ----
t3b <- dat %>%
  count(n_priority1) %>%
  mutate(total = sum(n), share = pct(n, total)) %>%
  transmute(!!H$np1 := n_priority1,
            !!H$n := n, !!"All inspections (n)" := total,
            !!"Share of all inspections (%)" := share, !!H$small := small(n))
save(t3b, "q03b_priority1_count", "Q3b  Inspections by number of Priority 1 violations")

# ---- Q4: risk levels ----
t4 <- dat %>%
  count(risk_level) %>%
  mutate(total = sum(n), share = pct(n, total)) %>%
  transmute(!!H$risk := as.character(risk_level),
            !!H$n := n, !!"All inspections (n)" := total,
            !!"Share of all inspections (%)" := share, !!H$small := small(n))
save(t4, "q04_risk_level", "Q4  Inspections by facility risk level")

# ---- Q5: scores by neighborhood ----
t5 <- dat %>%
  group_by(hood) %>%
  summarise(n = n(), med = median(score), mn = r2(mean(score)),
            q1 = q(score, .25), q3 = q(score, .75), .groups = "drop") %>%
  arrange(desc(med), desc(mn), hood) %>%
  mutate(rank = row_number()) %>%
  transmute(!!"Rank (by median, then mean)" := rank,
            !!H$hood := hood, !!H$n := n,
            !!paste(H$score, "- median") := med,
            !!paste(H$score, "- mean") := mn,
            !!paste(H$score, "- first quartile") := q1,
            !!paste(H$score, "- third quartile") := q3,
            !!paste(H$score, "- interquartile range") := q3 - q1,
            !!H$small := small(n))
save(t5, "q05_score_by_neighborhood", "Q5  Inspection scores by neighborhood")

# ---- Q6: share with a Priority 1 violation, by neighborhood ----
t6 <- dat %>%
  group_by(hood) %>%
  summarise(n = n(), k = sum(pass_no_p1 == 0), .groups = "drop") %>%
  mutate(share = pct(k, n)) %>%
  arrange(desc(share), desc(n), hood) %>%
  mutate(rank = row_number()) %>%
  transmute(!!"Rank (by share)" := rank, !!H$hood := hood, !!H$n := n,
            !!paste0(withP1, " (n)") := k,
            !!paste0(withP1, " (%)") := share,
            !!H$small := small(n))
save(t6, "q06_priority1_share_by_neighborhood", "Q6  Share of inspections with a Priority 1 violation, by neighborhood")

# ---- Q7: Priority 1 violations per inspection, by neighborhood ----
t7 <- dat %>%
  group_by(hood) %>%
  summarise(n = n(), mn = r2(mean(n_priority1)), med = median(n_priority1),
            tot = sum(n_priority1), .groups = "drop") %>%
  arrange(desc(mn), desc(n), hood) %>%
  mutate(rank = row_number()) %>%
  transmute(!!"Rank (by mean)" := rank, !!H$hood := hood, !!H$n := n,
            !!paste(H$np1, "- total") := tot,
            !!paste(H$np1, "- mean per inspection") := mn,
            !!paste(H$np1, "- median per inspection") := med,
            !!H$small := small(n))
save(t7, "q07_priority1_count_by_neighborhood", "Q7  Priority 1 violations per inspection, by neighborhood")

# ---- Q8: risk-level mix by neighborhood ----
t8 <- dat %>%
  count(hood, risk_level, .drop = FALSE) %>%
  complete(hood, risk_level, fill = list(n = 0)) %>%
  group_by(hood) %>% mutate(total = sum(n)) %>% ungroup() %>%
  mutate(share = pct(n, total)) %>%
  pivot_wider(id_cols = c(hood, total), names_from = risk_level,
              values_from = c(n, share)) %>%
  arrange(desc(total), hood)
t8 <- t8 %>%
  transmute(!!H$hood := hood, !!H$n := total,
            !!paste(H$risk, "1 (n)") := n_1, !!paste(H$risk, "1 (%)") := share_1,
            !!paste(H$risk, "2 (n)") := n_2, !!paste(H$risk, "2 (%)") := share_2,
            !!paste(H$risk, "3 (n)") := n_3, !!paste(H$risk, "3 (%)") := share_3,
            !!H$small := small(total))
save(t8, "q08_risk_level_by_neighborhood", "Q8  Facility risk-level mix by neighborhood")

# ---- Q9: scores with and without a Priority 1 violation ----
rng <- dat %>% group_by(pass_no_p1) %>% summarise(lo = min(score), hi = max(score))
other <- function(g) rng[rng$pass_no_p1 != g, ]
t9 <- dat %>%
  group_by(pass_no_p1) %>%
  summarise(n = n(), mn = r2(mean(score)), med = median(score),
            q1 = q(score, .25), q3 = q(score, .75),
            lo = min(score), hi = max(score),
            inside = sum(score >= other(first(pass_no_p1))$lo &
                         score <= other(first(pass_no_p1))$hi),
            .groups = "drop") %>%
  transmute(!!H$p1 := p1_text[as.character(pass_no_p1)], !!H$n := n,
            !!paste(H$score, "- mean") := mn,
            !!paste(H$score, "- median") := med,
            !!paste(H$score, "- first quartile") := q1,
            !!paste(H$score, "- third quartile") := q3,
            !!paste(H$score, "- minimum") := lo,
            !!paste(H$score, "- maximum") := hi,
            !!"Inspections with a score inside the other group's minimum-maximum range (n)" := inside,
            !!"Inspections with a score inside the other group's minimum-maximum range (%)" := pct(inside, n),
            !!H$small := small(n))
save(t9, "q09_score_by_priority1_result", "Q9  Inspection scores with and without a Priority 1 violation")

# ---- Q10: scores by neighborhood within each risk level ----
t10 <- dat %>%
  group_by(risk_level, hood) %>%
  summarise(n = n(), med = median(score), mn = r2(mean(score)), .groups = "drop") %>%
  arrange(risk_level, desc(med), desc(mn), hood) %>%
  group_by(risk_level) %>% mutate(rank = row_number()) %>% ungroup() %>%
  transmute(!!H$risk := as.character(risk_level),
            !!"Rank within risk level (by median, then mean)" := rank,
            !!H$hood := hood, !!H$n := n,
            !!paste(H$score, "- median") := med,
            !!paste(H$score, "- mean") := mn,
            !!H$small := small(n))
save(t10, "q10_score_by_neighborhood_and_risk_level",
     "Q10  Inspection scores by neighborhood within each risk level (combinations with no inspections are not listed)")

# ---- Q11: scores and Priority 1 share by neighborhood and year ----
last_date <- max(dat$inspection_date)
t11 <- dat %>%
  group_by(hood, year) %>%
  summarise(n = n(), med = median(score), k = sum(pass_no_p1 == 0), .groups = "drop") %>%
  arrange(hood, year) %>%
  transmute(!!H$hood := hood, !!H$year := year,
            !!"Year note" := ifelse(year == max(dat$year),
                                    paste("partial year, to", format(last_date)), ""),
            !!H$n := n,
            !!paste(H$score, "- median") := med,
            !!paste0(withP1, " (n)") := k,
            !!paste0(withP1, " (%)") := pct(k, n),
            !!H$small := small(n))
save(t11, "q11_neighborhood_by_year",
     "Q11  Inspection scores and Priority 1 share by neighborhood and year (combinations with no inspections are not listed)")

# ---- Q12: Priority 1 share by previous result, by neighborhood ----
prev_text <- function(x) ifelse(is.na(x), "None: no earlier routine inspection in the data",
                                paste0("Previous ", p1_text[as.character(x)]))
t12 <- dat %>%
  mutate(prev = prev_text(prev_pass_no_p1),
         prev_order = ifelse(is.na(prev_pass_no_p1), 3, prev_pass_no_p1 + 1)) %>%
  group_by(hood, prev_order, prev) %>%
  summarise(n = n(), k = sum(pass_no_p1 == 0), .groups = "drop") %>%
  arrange(hood, prev_order) %>%
  transmute(!!H$hood := hood, !!H$prev := prev, !!H$n := n,
            !!paste0(withP1, " (n)") := k,
            !!paste0(withP1, " (%)") := pct(k, n),
            !!H$small := small(n))
save(t12, "q12_priority1_by_previous_result",
     "Q12  Share with a Priority 1 violation, by neighborhood and previous result (combinations with no inspections are not listed)")

# ---- Check: every neighborhood table accounts for all 4,663 inspections ----
n_all <- nrow(dat)
sums <- c(q02 = sum(t2[[H$n]]), q05 = sum(t5[[H$n]]), q06 = sum(t6[[H$n]]),
          q07 = sum(t7[[H$n]]), q08 = sum(t8[[H$n]]), q10 = sum(t10[[H$n]]),
          q11 = sum(t11[[H$n]]), q12 = sum(t12[[H$n]]), q03a = sum(t3a[[H$n]]),
          q03b = sum(t3b[[H$n]]), q04 = sum(t4[[H$n]]), q09 = sum(t9[[H$n]]))
if (any(sums != n_all)) stop("A table does not add up to ", n_all, " inspections: ",
                             paste(names(sums)[sums != n_all], collapse = ", "))
writeLines(md, file.path(out_dir, "exploration_tables.md"))
cat("Wrote all tables to output/tables/exploration_tables.md\n")
cat("\nCheck: the counts in every table add up to ", format(n_all, big.mark = ","),
    " inspections.\n", sep = "")
