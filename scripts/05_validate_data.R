# 05_validate_data.R
# Checks the processed data against the codebook and the wrangling log.
# Runs every test, prints PASS or FAIL beside each one, then stops with a clear
# message if any test failed.
#
# Only reads files; changes nothing:
#   data/processed/restaurant_inspections.rds
#   documentation/codebook.md
#   documentation/wrangling_log.md
#   data/raw/Food_Inspections.csv, or the shareable copy when it is missing (to count raw rows)
#
# Allowed values are read from the codebook's "Allowed values" and "Missing"
# columns, so the tests follow the codebook. A missing value (NA) is accepted
# only where the codebook's Missing column reports missing values.
#
# Run from the project root.

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
})
source(file.path("scripts", "data_input.R"))

dat <- readRDS(file.path("data", "processed", "restaurant_inspections.rds"))
cb_lines  <- readLines(file.path("documentation", "codebook.md"), warn = FALSE)
log_lines <- readLines(file.path("documentation", "wrangling_log.md"), warn = FALSE)

expected_rows <- 4663
id_col        <- "inspection_id"

results <- data.frame(test = character(), result = character(), detail = character())
add <- function(test, ok, detail) {
  results[nrow(results) + 1, ] <<- list(test, if (isTRUE(ok)) "PASS" else "FAIL", detail)
}
commas <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)

# ---- Read the codebook table ----
split_row <- function(r) trimws(strsplit(gsub("^\\||\\|$", "", r), "\\|")[[1]])
cb_main <- cb_lines[seq_len(min(c(grep("^## ", cb_lines), length(cb_lines) + 1)) - 1)]  # variable table only
cb_rows <- grep("^\\| `[a-z0-9_]+` \\|", cb_main, value = TRUE)
cb <- do.call(rbind, lapply(cb_rows, function(r) {
  c <- split_row(r)
  data.frame(name = gsub("`", "", c[1]), type = c[3], allowed = c[5], missing = c[6])
}))
allows_na <- function(nm) !grepl("^0\\.0% \\(0 of", cb$missing[cb$name == nm])
allowed_of <- function(nm) cb$allowed[cb$name == nm]

# ---- Test 1: the identifier is unique ----
ids <- dat[[id_col]]
add("1. `inspection_id` is unique (and never missing)",
    !anyDuplicated(ids) && !anyNA(ids),
    sprintf("%s rows, %s distinct IDs, %s missing", commas(length(ids)), commas(length(unique(ids))), commas(sum(is.na(ids)))))

# ---- Test 2: the row count ----
add(sprintf("2. Row count equals %s", commas(expected_rows)), nrow(dat) == expected_rows,
    sprintf("%s rows", commas(nrow(dat))))

# ---- Test 3: every numeric variable lies inside its codebook range ----
# The codebook gives each numeric (Type "Whole number") variable's rule in words;
# each rule below is applied only if the codebook still states it in those words.
numeric_vars <- cb$name[cb$type == "Whole number"]
num_rule <- function(nm) {
  a <- allowed_of(nm); x <- dat[[nm]]; ok_na <- allows_na(nm)
  na_ok <- ok_na || !anyNA(x)
  y <- x[!is.na(x)]
  whole <- all(y == round(y))
  if (grepl("^[0-9]+ to [0-9]+", a)) {                       # e.g. "2023 to 2026", "1 to 12"
    lim <- as.numeric(regmatches(a, regexpr("^[0-9]+ to [0-9]+", a)) |> strsplit(" to ") |> unlist())
    ok <- whole && all(y >= lim[1] & y <= lim[2]) && na_ok
    return(list(ok = ok, detail = sprintf("codebook %s to %s; observed %s to %s", lim[1], lim[2], min(y), max(y))))
  }
  if (grepl("at most 100", a, fixed = TRUE)) {               # score, prev_score
    ok <- whole && all(y <= 100) && na_ok
    return(list(ok = ok, detail = sprintf("codebook whole number at most 100; observed %s to %s", min(y), max(y))))
  }
  if (grepl("^0 or more; equals `n_priority1` \\+ `n_priority2` \\+ `n_priority3`", a)) {   # n_violations
    ok <- whole && all(y >= 0) && all(dat$n_violations == dat$n_priority1 + dat$n_priority2 + dat$n_priority3) && na_ok
    return(list(ok = ok, detail = sprintf("codebook 0 or more and equal to the three priority counts; observed %s to %s", min(y), max(y))))
  }
  if (grepl("^0 to `n_violations`", a)) {                    # n_priority1-3
    ok <- whole && all(x >= 0 & x <= dat$n_violations) && na_ok
    return(list(ok = ok, detail = sprintf("codebook 0 to n_violations; observed %s to %s", min(y), max(y))))
  }
  list(ok = FALSE, detail = paste0("no range this script can read in the codebook text: \"", a, "\""))
}
for (nm in numeric_vars) {
  r <- num_rule(nm)
  add(sprintf("3. `%s` inside its codebook range", nm), r$ok, r$detail)
}

# ---- Test 4: every categorical variable takes only its codebook values ----
cat_vars <- cb$name[grepl("^Category", cb$type)]
cat_codes <- function(nm) {
  a <- allowed_of(nm)
  if (grepl("^0 = ", a) || grepl("^0 or 1", a)) return(c("0", "1"))
  if (grepl("^1 < 2 < 3", a)) return(c("1", "2", "3"))
  sec <- regmatches(a, regexpr('listed under "[^"]+"', a))  # e.g. neighborhood: a list in its own codebook section
  if (length(sec)) {
    header <- paste("##", sub('^listed under "([^"]+)"$', "\\1", sec))
    at <- match(header, cb_lines)
    if (is.na(at)) return(character(0))
    body <- cb_lines[(at + 1):length(cb_lines)]
    body <- body[seq_len(min(c(which(grepl("^## ", body)), length(body) + 1)) - 1)]
    return(sub("^- ", "", grep("^- ", body, value = TRUE)))
  }
  m <- regmatches(a, regexpr("[0-9]+ values: [^.]+", a))     # e.g. "13 values: 1, 2, ..., 13"
  if (length(m)) return(trimws(strsplit(sub("^[0-9]+ values: ", "", m), ",")[[1]]))
  character(0)                                               # the codebook lists no values
}
for (nm in cat_vars) {
  codes <- cat_codes(nm); x <- as.character(dat[[nm]])
  if (length(codes) == 0) {
    add(sprintf("4. `%s` takes only its codebook values", nm), FALSE,
        sprintf("the codebook lists no allowed values (\"%s\"), so none of the %s observed values can be confirmed",
                allowed_of(nm), commas(length(unique(na.omit(x))))))
    next
  }
  bad <- setdiff(unique(na.omit(x)), codes)
  na_bad <- anyNA(x) && !allows_na(nm)
  add(sprintf("4. `%s` takes only its codebook values", nm), length(bad) == 0 && !na_bad,
      sprintf("codebook values: %s; values not in the codebook: %s%s",
              if (length(codes) > 15) sprintf("%d names (codebook section)", length(codes)) else paste(codes, collapse = ", "),
              if (length(bad)) paste(bad, collapse = ", ") else "none",
              if (na_bad) "; missing values present but the codebook reports none" else ""))
}

# ---- Test 5: the row accounting in the wrangling log adds up ----
# Only the cleaning table at the top (03_clean_data.R) is checked here; the
# model-file section below it (11_model_data.R) starts from the processed file.
log_main <- log_lines[seq_len(min(c(grep("^## ", log_lines), length(log_lines) + 1)) - 1)]
log_rows <- grep("^\\| [0-9]+ \\|", log_main, value = TRUE)
wl <- do.call(rbind, lapply(log_rows, function(r) {
  c <- split_row(r); k <- length(c)
  data.frame(step = as.integer(c[1]), before = as.numeric(gsub(",", "", c[k - 1])), after = as.numeric(gsub(",", "", c[k])))
}))
raw_rows <- nrow(read_csv(data_input()$path,   # raw file, or the shareable copy (same rows)
                          col_types = cols(.default = col_character()), progress = FALSE))
chain_ok  <- all(wl$step == seq_len(nrow(wl))) && all(head(wl$after, -1) == tail(wl$before, -1))
start_ok  <- wl$before[1] == raw_rows
end_ok    <- tail(wl$after, 1) == nrow(dat)
removed   <- sum(wl$before - wl$after)
add("5a. Wrangling log: each step starts where the previous one ended", chain_ok,
    sprintf("%d steps, numbered 1 to %d", nrow(wl), max(wl$step)))
add("5b. Wrangling log: step 1 starts at the raw file's row count", start_ok,
    sprintf("log %s; raw file %s", commas(wl$before[1]), commas(raw_rows)))
add("5c. Wrangling log: last step ends at the processed file's row count", end_ok,
    sprintf("log %s; processed file %s", commas(tail(wl$after, 1)), commas(nrow(dat))))
add("5d. Raw rows minus rows removed or merged equals processed rows", raw_rows - removed == nrow(dat),
    sprintf("%s - %s = %s; processed file %s", commas(raw_rows), commas(removed), commas(raw_rows - removed), commas(nrow(dat))))

# ---- Report ----
w <- max(nchar(results$test))
cat("\nValidation of data/processed/restaurant_inspections.rds\n\n")
for (i in seq_len(nrow(results))) cat(sprintf("  %-4s  %-*s  %s\n", results$result[i], w, results$test[i], results$detail[i]))
n_fail <- sum(results$result == "FAIL")
cat(sprintf("\n%d tests: %d passed, %d failed.\n", nrow(results), nrow(results) - n_fail, n_fail))
if (n_fail > 0) {
  stop(sprintf("Validation failed: %s", paste(results$test[results$result == "FAIL"], collapse = "; ")), call. = FALSE)
}
cat("All tests passed.\n")
