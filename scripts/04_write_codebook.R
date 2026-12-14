# 04_write_codebook.R
# Writes documentation/codebook.md: one row per column of the processed file
# data/processed/restaurant_inspections.rds.
#
# - Ranges and missing shares are computed from the processed file every run.
# - Definitions are quoted from the publisher's data dictionary
#   (data/raw/Bulk-data-field-descriptions.pdf, September 2024), with page and field.
#   Where the dictionary is silent the row says UNDOCUMENTED and the label is left
#   blank for the analyst. A label the analyst has typed into the codebook is kept
#   when this script reruns.
# - Each variable's stated allowed values are checked against the observed values;
#   any variable outside its stated range is listed at the end of the codebook.
#
# Reads only; changes no data. Run from the project root, normally through
# scripts/00_run_all.R.

suppressPackageStartupMessages({
  library(dplyr)
  library(lubridate)
})

data_path     <- file.path("data", "processed", "restaurant_inspections.rds")
codebook_path <- file.path("documentation", "codebook.md")
dat <- readRDS(data_path)
n   <- nrow(dat)
run_date <- as.Date(format(Sys.time(), "%Y-%m-%d", tz = "America/Chicago"))

commas <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)
dict   <- function(page, field, quote) sprintf("Dictionary p. %d, `%s`: \"%s\"", page, field, quote)
undoc  <- function(source_note) paste0("UNDOCUMENTED: the dictionary does not define this variable. ", source_note)

# ---- Observed values, computed from the processed file ----
observed <- function(x) {
  if (inherits(x, "POSIXct")) return(sprintf("%s to %s", format(min(x, na.rm = TRUE), "%Y-%m-%d %H:%M"), format(max(x, na.rm = TRUE), "%Y-%m-%d %H:%M")))
  if (inherits(x, "Date"))    return(sprintf("%s to %s", min(x, na.rm = TRUE), max(x, na.rm = TRUE)))
  if (is.factor(x))           return(paste(sprintf("%s = %s", levels(x), commas(as.integer(table(x)))), collapse = "; "))
  if (is.numeric(x)) {
    u <- sort(unique(na.omit(x)))
    if (length(u) <= 2) return(paste(sprintf("%s = %s", u, commas(as.integer(table(x)[as.character(u)]))), collapse = "; "))
    return(sprintf("%s to %s", format(min(x, na.rm = TRUE)), format(max(x, na.rm = TRUE))))
  }
  u <- unique(na.omit(x))
  if (length(u) <= 15) {
    u <- if (all(grepl("^[0-9]+$", u))) u[order(as.numeric(u))] else sort(u)
    return(paste0(length(u), " values: ", paste(u, collapse = ", ")))
  }
  sprintf("%s distinct values", commas(length(u)))
}
missing_text <- function(x) { k <- sum(is.na(x)); sprintf("%.1f%% (%s of %s)", 100 * k / n, commas(k), commas(n)) }

# Allowed neighborhood names: approved by the analyst on 2026-12-06 as the 84 names
# found in the processed data at that date. Fixed here on purpose, so a new or
# respelled name in a later rebuild shows up as a failure instead of being added.
approved_neighborhoods <- c(
  "Armatage",
  "Audubon Park",
  "Bancroft",
  "Beltrami",
  "Bottineau",
  "Bryn - Mawr",
  "Camden Industrial",
  "Cedar - Isles - Dean",
  "Cedar Riverside",
  "Central",
  "Cleveland",
  "Columbia Park",
  "Como",
  "Cooper",
  "Corcoran",
  "Diamond Lake",
  "Downtown East",
  "Downtown West",
  "East Bde Maka Ska",
  "East Harriet",
  "East Isles",
  "East Phillips",
  "Elliot Park",
  "Ericsson",
  "Field",
  "Folwell",
  "Fulton",
  "Hale",
  "Harrison",
  "Hawthorne",
  "Hiawatha",
  "Holland",
  "Howe",
  "Jordan",
  "Keewaydin",
  "Kenny",
  "Kenwood",
  "King Field",
  "Lind - Bohanon",
  "Linden Hills",
  "Logan Park",
  "Longfellow",
  "Loring Park",
  "Lowry Hill",
  "Lowry Hill East",
  "Lyndale",
  "Lynnhurst",
  "Marcy Holmes",
  "Marshall Terrace",
  "McKinley",
  "Mid - City Industrial",
  "Midtown Phillips",
  "Minnehaha",
  "Morris Park",
  "Near - North",
  "Nicollet Island - East Bank",
  "North Loop",
  "Northeast Park",
  "Northrop",
  "Page",
  "Phillips West",
  "Powderhorn Park",
  "Prospect Park - East River Road",
  "Seward",
  "Sheridan",
  "Shingle Creek",
  "South Uptown",
  "St. Anthony East",
  "St. Anthony West",
  "Standish",
  "Steven's Square - Loring Heights",
  "Sumner - Glenwood",
  "Tangletown",
  "University of Minnesota",
  "Ventura Village",
  "Victory",
  "Waite Park",
  "Webber - Camden",
  "Wenonah",
  "West Maka Ska",
  "Whittier",
  "Willard - Hay",
  "Windom",
  "Windom Park"
)
stopifnot(length(approved_neighborhoods) == 84)

whole   <- function(x) all(is.na(x) | x == round(x))
in_set  <- function(x, s) all(is.na(x) | x %in% s)
between <- function(x, lo, hi) all(is.na(x) | (x >= lo & x <= hi))

# ---- One entry per variable: what is stated, and a check of the observed values ----
# allowed = the stated rule; rule_source = where the rule comes from; ok = check against the data
v <- list(
  inspection_id = list(
    label = "Inspection ID", type = "Text", units = "none",
    allowed = "One unique value per row", rule_source = "dictionary: unique per inspection",
    ok = function(x) !anyDuplicated(x) && !anyNA(x),
    from = "`InspectionIDNumber`", trans = "Renamed; kept as text (wrangling log steps 15, 16)",
    notes = dict(1, "InspectionIDNumber", "Unique identification number for the inspection")),
  facility_id = list(
    label = "Restaurant (facility) ID", type = "Text", units = "none",
    allowed = "Any facility ID; repeats across a restaurant's inspections", rule_source = "dictionary",
    ok = function(x) !anyNA(x),
    from = "`HealthFacilityIDNumber`", trans = "Renamed (step 15)",
    notes = dict(1, "HealthFacilityIDNumber", "Unique identification number for the facility")),
  inspection_datetime = list(
    label = "Date and time the inspection was completed", type = "Date-time", units = "Minneapolis time",
    allowed = sprintf("2023-01-01 to %s (\"the current year and 3 previous years\")", run_date), rule_source = "dictionary p. 2",
    ok = function(x) between(as.Date(x, tz = "America/Chicago"), as.Date("2023-01-01"), run_date),
    from = "`DateOfInspection` (spelled `DateofInspection` in the dictionary)",
    trans = "Renamed; read as a date-time stored in UTC (\"+00\") and converted to Minneapolis time (steps 15, 16)",
    notes = paste(dict(1, "DateofInspection", "Date and approximate time inspection was completed"),
                  "Period: dictionary p. 2, \"Routine and follow-up inspections are included for the current year and 3 previous years.\" Times of day may already be local (earliest is 04:00 after conversion); dates are unaffected.")),
  inspection_date = list(
    label = "", type = "Date", units = "none",
    allowed = sprintf("2023-01-01 to %s", run_date), rule_source = "dictionary p. 2 period",
    ok = function(x) between(x, as.Date("2023-01-01"), run_date),
    from = "`DateOfInspection`", trans = "Calendar date of `inspection_datetime` in Minneapolis time (step 18)",
    notes = undoc("Built from `DateofInspection` (dictionary p. 1).")),
  year = list(
    label = "Year the inspection was completed", type = "Whole number", units = "Calendar year",
    allowed = sprintf("2023 to %s", format(run_date, "%Y")), rule_source = "dictionary p. 2 period",
    ok = function(x) whole(x) && between(x, 2023, as.integer(format(run_date, "%Y"))),
    from = "`YearOfInspection`", trans = "Renamed; stored as a whole number (steps 15, 16)",
    notes = dict(2, "YearOfInspection", "Year the inspection was completed")),
  month = list(
    label = "", type = "Whole number", units = "Month of the year",
    allowed = "1 to 12", rule_source = "by construction (calendar month)",
    ok = function(x) whole(x) && between(x, 1, 12),
    from = "`DateOfInspection`", trans = "Month of `inspection_date` (step 18)",
    notes = undoc("Built from `DateofInspection` (dictionary p. 1).")),
  week = list(
    label = "", type = "Date", units = "Week starting Monday",
    allowed = "Mondays only", rule_source = "by construction",
    ok = function(x) all(is.na(x) | wday(x, week_start = 1) == 1),
    from = "`DateOfInspection`", trans = "The Monday that starts the week containing `inspection_date` (step 18)",
    notes = undoc("Built from `DateofInspection` (dictionary p. 1).")),
  score = list(
    label = "Inspection score", type = "Whole number", units = "Points",
    allowed = "Whole number, at most 100 (100 minus a sum of violation points)", rule_source = "dictionary p. 2",
    ok = function(x) whole(x) && all(is.na(x) | x <= 100),
    from = "`InspectionScore`", trans = "Renamed; stored as a number (steps 15, 16). 39 rows flagged in `score_mismatch` (step 9)",
    notes = paste(dict(2, "InspectionScore", "100 minus the sum of \"Violation Points\" for each inspection. Over the date range contained in this data set, the method for calculating \"Inspection Score\" has changed. The \"Inspection Score\" in this dataset is calculated using the current method to most accurately compare inspections over time."),
                  "Regression target (S2); outcome for S1.")),
  pass_no_p1 = list(
    label = "", type = "Category", units = "none",
    allowed = "0 = at least one Priority 1 violation, 1 = none", rule_source = "by construction",
    ok = function(x) in_set(x, c(0, 1)),
    from = "`ViolationPriority`", trans = "1 if no row of the inspection has `ViolationPriority` = \"Priority1\", else 0 (step 17)",
    notes = paste(undoc("Built from `ViolationPriority`; dictionary p. 1, `ViolationPriority`: \"Severity of the violation. \"Priority1\" violations are the most serious.\""), "Yes-or-no target (S2).")),
  risk_level = list(
    label = "Facility risk level", type = "Category (ordered)", units = "none",
    allowed = "1 < 2 < 3", rule_source = "dictionary p. 1 (Risk 1, 2 and 3 described)",
    ok = function(x) in_set(as.character(x), c("1", "2", "3")),
    from = "`RiskLevel`", trans = "Renamed; stored as an ordered category (steps 15, 16)",
    notes = dict(1, "RiskLevel", "Categorization of facilities depending upon food preparation methods. This risk level determines how often the facility is inspected and is not determined through previous performance on inspections. Risk 1 facilities are typically full-service restaurants. Risk 2 facilities are restaurants that do not prepare large amounts of food in advance. Risk 3 facilities are very limited in their handling of food, often serving pre-packaged items.")),
  neighborhood = list(
    label = "Neighborhood where the restaurant is located", type = "Category", units = "none",
    allowed = "84 approved names, listed under \"Allowed neighborhood names\" below", rule_source = "analyst's approval, 2026-12-06; not stated by the dictionary",
    ok = function(x) in_set(x, approved_neighborhoods),
    from = "`Neighborhood`", trans = "Renamed (step 15); missing values kept as missing (step 12)",
    notes = dict(2, "Neighborhood", "Neighborhood where the facility is located")),
  ward = list(
    label = "City ward where the restaurant is located", type = "Category", units = "none",
    allowed = "Not stated by the dictionary", rule_source = NA,
    ok = NULL,
    from = "`Ward`", trans = "Renamed; kept as text, not a number (steps 15, 16); missing values kept as missing (step 12)",
    notes = dict(2, "Ward", "Ward number where facility is located")),
  prev_score = list(
    label = "", type = "Whole number", units = "Points",
    allowed = "Whole number, at most 100 (same rule as `score`)", rule_source = "dictionary p. 2",
    ok = function(x) whole(x) && all(is.na(x) | x <= 100),
    from = "`InspectionScore`, `HealthFacilityIDNumber`, `DateOfInspection`",
    trans = "`score` of the same restaurant's most recent routine inspection on an earlier date; for 2026 rows only 2023-2025 inspections count; missing when there is none (step 19)",
    notes = undoc("Built from `InspectionScore` (dictionary p. 2).")),
  prev_pass_no_p1 = list(
    label = "", type = "Category", units = "none",
    allowed = "0 or 1 (same coding as `pass_no_p1`)", rule_source = "by construction",
    ok = function(x) in_set(x, c(0, 1)),
    from = "`ViolationPriority`, `HealthFacilityIDNumber`, `DateOfInspection`",
    trans = "`pass_no_p1` of that same previous inspection (step 19)",
    notes = undoc("Built from `ViolationPriority` (dictionary p. 1).")),
  n_violations = list(
    label = "", type = "Whole number", units = "Violations",
    allowed = "0 or more; equals `n_priority1` + `n_priority2` + `n_priority3`", rule_source = "by construction",
    ok = function(x) whole(x) && all(x >= 0) && all(x == dat$n_priority1 + dat$n_priority2 + dat$n_priority3),
    from = "`ViolationIDNumber`, `ViolationPriority`",
    trans = "Number of distinct violation IDs in the inspection; each ID counted once; rows with ID -1 not counted (steps 5-7)",
    notes = paste(undoc("Built from `ViolationIDNumber`; dictionary p. 2: \"Unique identification number for the instance of the individual violation\". The value -1 is not explained."), "Measured at the inspection: not a predictor for S2.")),
  n_priority1 = list(
    label = "", type = "Whole number", units = "Violations",
    allowed = "0 to `n_violations`", rule_source = "by construction",
    ok = function(x) whole(x) && all(x >= 0 & x <= dat$n_violations),
    from = "`ViolationPriority`", trans = "Of the counted violations, how many are \"Priority1\" (steps 5-7)",
    notes = paste(undoc("Built from `ViolationPriority` (dictionary p. 1)."), "0 exactly when `pass_no_p1` = 1.")),
  n_priority2 = list(
    label = "", type = "Whole number", units = "Violations",
    allowed = "0 to `n_violations`", rule_source = "by construction",
    ok = function(x) whole(x) && all(x >= 0 & x <= dat$n_violations),
    from = "`ViolationPriority`", trans = "Of the counted violations, how many are \"Priority2\" (steps 5-7)",
    notes = undoc("Built from `ViolationPriority` (dictionary p. 1).")),
  n_priority3 = list(
    label = "", type = "Whole number", units = "Violations",
    allowed = "0 to `n_violations`", rule_source = "by construction",
    ok = function(x) whole(x) && all(x >= 0 & x <= dat$n_violations),
    from = "`ViolationPriority`", trans = "Of the counted violations, how many are \"Priority3\" (steps 5-7)",
    notes = undoc("Built from `ViolationPriority` (dictionary p. 1).")),
  same_day_pair = list(
    label = "", type = "Category", units = "none",
    allowed = "0 = no, 1 = another inspection ID for the same restaurant on the same date", rule_source = "by construction",
    ok = function(x) in_set(x, c(0, 1)),
    from = "`HealthFacilityIDNumber`, `DateOfInspection`", trans = "Flag added in step 8; rows kept",
    notes = undoc("Data-quality flag added by this project (audit 4.5).")),
  score_mismatch = list(
    label = "", type = "Category", units = "none",
    allowed = "0 = no, 1 = score differs from 100 minus the violation points", rule_source = "by construction",
    ok = function(x) in_set(x, c(0, 1)),
    from = "`InspectionScore`, `ViolationPoints`", trans = "Flag added in step 9; publisher's score kept",
    notes = undoc("Data-quality flag added by this project (audit 4.7). `ViolationPoints` is defined on dictionary p. 2.")),
  low_inspection_id = list(
    label = "", type = "Category", units = "none",
    allowed = "0 = no, 1 = inspection ID under 1,000,000", rule_source = "by construction",
    ok = function(x) in_set(x, c(0, 1)),
    from = "`InspectionIDNumber`", trans = "Flag added in step 14; rows kept",
    notes = undoc("Data-quality flag added by this project (audit 4.8)."))
)

stopifnot(setequal(names(v), names(dat)))   # every column described, nothing extra
v <- v[names(dat)]                          # same order as the file

# ---- Keep labels the analyst has typed in for UNDOCUMENTED rows ----
if (file.exists(codebook_path)) {
  old <- readLines(codebook_path, warn = FALSE)
  if (!any(old == "| Name | Label | Type | Units | Allowed values | Missing | From | Transformation | Notes |")) old <- character(0)  # only this format has a Label column
  main_table <- old[seq_len(min(c(grep("^## ", old), length(old) + 1)) - 1)]  # variable table only, before the first "## " section
  rows <- grep("^\\| `[a-z0-9_]+` \\|", main_table, value = TRUE)
  for (r in rows) {
    cells <- trimws(strsplit(gsub("^\\||\\|$", "", r), "\\|")[[1]])
    nm <- gsub("`", "", cells[1])
    if (nm %in% names(v) && !nzchar(v[[nm]]$label) && length(cells) >= 2 && nzchar(cells[2])) v[[nm]]$label <- cells[2]
  }
}

# ---- Build the table and the range check ----
cell <- function(x) gsub("|", "/", x, fixed = TRUE)
outside <- character(0)
rows <- vapply(names(v), function(nm) {
  e <- v[[nm]]; x <- dat[[nm]]
  allowed <- if (is.na(e$rule_source)) sprintf("%s. Observed: %s", e$allowed, observed(x)) else
    sprintf("%s (%s). Observed: %s", e$allowed, e$rule_source, observed(x))
  if (!is.null(e$ok) && !isTRUE(e$ok(x))) outside <<- c(outside, nm)
  sprintf("| `%s` | %s | %s | %s | %s | %s | %s | %s | %s |", nm, cell(e$label), e$type, e$units, cell(allowed),
          missing_text(x), cell(e$from), cell(e$trans), cell(e$notes))
}, character(1))

n_undoc <- sum(grepl("UNDOCUMENTED", vapply(v, `[[`, "", "notes")))
lines <- c(
  "# Codebook",
  "",
  sprintf("_Written by `scripts/04_write_codebook.R` on %s. Ranges and missing shares are computed from `data/processed/restaurant_inspections.rds` (%s rows, %d columns). Rerun the script rather than editing by hand; labels typed into blank Label cells are kept._",
          format(Sys.time(), "%Y-%m-%d %H:%M %Z", tz = "America/Chicago"), commas(n), ncol(dat)),
  "",
  "Definitions are quoted from the publisher's data dictionary, `data/raw/Bulk-data-field-descriptions.pdf` (\"Bulk data field descriptions\", last updated September 2024), with page and field name. Where the dictionary does not define a variable, the Notes say UNDOCUMENTED and the Label is left blank for the analyst. Step numbers refer to `documentation/wrangling_log.md`.",
  "",
  "| Name | Label | Type | Units | Allowed values | Missing | From | Transformation | Notes |",
  "|---|---|---|---|---|---|---|---|---|",
  rows,
  "",
  "## Checks",
  "",
  sprintf("- Rows in this codebook: %d. Columns in the processed file: %d. %s", length(rows), ncol(dat),
          if (length(rows) == ncol(dat)) "They match." else "THEY DO NOT MATCH."),
  sprintf("- Variables whose definition the dictionary gives: %d. UNDOCUMENTED (label left for the analyst): %d.", length(rows) - n_undoc, n_undoc),
  sprintf("- Variables with observed values outside their stated allowed values: %s.",
          if (length(outside) == 0) "none" else paste0("`", outside, "`", collapse = ", ")),
  "- `ward` has no stated allowed values, so it is not checked here.",
  "",
  "## How the 0 and 1 variables are coded",
  "",
  "These variables take only the values 0 and 1. They are created by this project (none is defined in the publisher's dictionary) and are used as numbers in the correlation matrix (`scripts/06_explore.R`). `pass_no_p1` is also the yes-or-no target of the linear probability model (`scripts/13_model_pass.R`): 1 (no Priority 1 violation) is the yes, and the model's fitted value is read as the probability of a 1. `prev_pass_no_p1` enters both models as a 0/1 predictor.",
  "",
  "| Variable | 1 means | 0 means | Missing | Step |",
  "|---|---|---|---|---|",
  "| pass_no_p1 | No row of the inspection has `ViolationPriority` = \"Priority1\" | At least one row of the inspection has `ViolationPriority` = \"Priority1\" | Never | 17 |",
  "| prev_pass_no_p1 | The restaurant's previous routine inspection had no Priority 1 violation | The restaurant's previous routine inspection had at least one Priority 1 violation | When the restaurant has no earlier routine inspection in the data | 19 |",
  "| same_day_pair | Another inspection ID exists for the same restaurant on the same date | No other inspection ID for the same restaurant on that date | Never | 8 |",
  "| score_mismatch | The score differs from 100 minus the inspection's violation points | The score equals 100 minus the violation points | Never | 9 |",
  "| low_inspection_id | The inspection ID is under 1,000,000 | The inspection ID is 1,000,000 or more | Never | 14 |",
  "",
  "## How the models code the predictors",
  "",
  "Used only inside the model scripts (`scripts/12_model_score.R`, `scripts/13_model_pass.R`, `scripts/14_case_predictions.R`); the data files are not changed. Analyst's decisions of 2026-12-13 (documentation/model_plan.md).",
  "",
  "| Variable | How it enters the models | Comparison group |",
  "|---|---|---|",
  "| `prev_score` | Number (points) | none |",
  "| `prev_pass_no_p1` | Number, 0 or 1 | none |",
  "| `risk_level` | Plain categories 1, 2, 3 (its stored order is not used) | Level 1 |",
  "| `month` | Categories 1 to 11 (the 2026 rows have no December, so month 12 has no estimate) | 1 (January) |",
  "| `ward` | Categories 1 to 13, plus \"(no ward)\" for rows where `ward` is missing | Ward 1 |",
  "",
  "## Allowed neighborhood names",
  "",
  sprintf("The %d names below are the allowed values of `neighborhood`, approved by the analyst on 2026-12-06 as the names found in the processed data at that date. The publisher's dictionary does not list neighborhoods.", length(approved_neighborhoods)),
  "",
  paste0("- ", approved_neighborhoods),
  "",
  "## Columns dropped during cleaning",
  "",
  "Renamed at step 15 and then left out at step 21 (publisher's name → name used before dropping): `OBJECTID` → `objectid`, `X` → `x`, `Y` → `y`, `FacilityCategory` → `facility_category`, `BusinessName` → `business_name`, `FullAddress` → `full_address`, `AddrNum` → `addr_num`, `AddrNumSuffix` → `addr_num_suffix`, `StreetName` → `street_name`, `StreetType` → `street_type`, `PostDir` → `post_dir`, `Unit` → `unit`, `City` → `city`, `State` → `state`, `County` → `county`, `ZipCode` → `zip_code`, `InspectionType` → `inspection_type`, `InspectionResult` → `inspection_result`, `APN` → `apn`, `Latitude` → `latitude`, `Longitude` → `longitude`, `X_WebMercator` → `x_webmercator`, `Y_WebMercator` → `y_webmercator`.",
  "",
  "Left out before renaming: `InspectorComments` (step 1); `FoodCodeText`, `FoodCodeItem`, `ViolationPriority`, `ViolationStatus`, `ViolationPoints`, `ViolationIDNumber` (summarised into counts at step 5)."
)
writeLines(lines, codebook_path)
message("Wrote ", codebook_path, ": ", length(rows), " rows for ", ncol(dat), " columns; outside stated range: ",
        if (length(outside) == 0) "none" else paste(outside, collapse = ", "))
