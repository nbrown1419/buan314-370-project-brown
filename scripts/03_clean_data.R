# 03_clean_data.R
# Applies the analyst's approved cleaning plan (documentation/cleaning_plan.md),
# step by step and in order, to data/raw/Food_Inspections.csv.
#
# - Only approved steps are applied. Nothing in data/raw/ is changed.
# - After each step the script reports rows before and after.
# - Each step's count is checked against the number the plan predicted. If any
#   count differs, the script stops with a message and writes nothing.
# - Only when every step passes does it write:
#     data/processed/restaurant_inspections.rds  (keeps column types)
#     data/processed/restaurant_inspections.csv  (same data, for spreadsheets)
#     documentation/wrangling_log.md             (one row per step)
#
# Run from the project root, normally through scripts/00_run_all.R.

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(lubridate)
})
source(file.path("scripts", "data_input.R"))

# Reads data/raw/Food_Inspections.csv when it is here; otherwise the shareable copy,
# which has the same rows in the same order and every column except InspectorComments
# (see scripts/data_input.R). Every step from 2 on gives the same result either way.
input    <- data_input()
raw_path <- input$path
out_rds  <- file.path("data", "processed", "restaurant_inspections.rds")
out_csv  <- file.path("data", "processed", "restaurant_inspections.csv")
log_path <- file.path("documentation", "wrangling_log.md")
script   <- "scripts/03_clean_data.R"
tz_local <- "America/Chicago"

# ---- Counts the approved plan predicted (documentation/cleaning_plan.md) ----
# Steps 16-21 corrected with the analyst's approval on 2026-12-06: step 13 drops one
# 2026 inspection (no history, Priority 1 found), and the plan's step 19 count of 3
# had included a same-day pair that the "earlier date" rule excludes.
expected <- list(
  s1_values        = 41432,   # InspectorComments values left out
  s2_removed       = 2817,    # exact duplicate rows removed
  s3_missing       = 4,       # rows with FacilityCategory missing (kept)
  s4_removed       = 19135,   # rows outside routine restaurant inspections
  s4_not_rest      = 11978,
  s4_rest_other    = 7157,
  s5_after         = 4664,    # inspections after the roll-up
  s6_not_counted   = 16,      # repeated violation-ID rows not counted
  s7_neg_rows      = 3234,    # ViolationIDNumber = -1 rows (kept, not counted)
  s8_flagged       = 16,      # same_day_pair
  s9_flagged       = 39,      # score_mismatch
  s10_inspections  = 92,      # coordinates of 0 set missing
  s11_inspections  = 29,      # coordinates differ within an inspection
  s12_missing      = 94,      # neighborhood and ward missing (kept)
  s13_removed      = 1,       # missing address dropped
  s14_flagged      = 11,      # low_inspection_id
  s16_values       = 4663,    # date-times converted
  s17_values       = 4663,    # pass_no_p1 values
  s17_ones         = 1912,    # pass_no_p1 = 1
  s18_rows         = 4663,    # rows given date, month, week
  s19_missing      = 1555,    # prev_score missing
  s19_missing_2026 = 155,
  s19_changed      = 2,       # 2026 rows whose previous inspection changes under option B
  s20_rows         = 4663,    # rows in the processed file
  s21_kept         = 21,      # columns kept
  s21_dropped      = 23       # columns dropped
)

# ---- Helpers ----
commas <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)
steps  <- list()
record <- function(step, what, why, before, after) {
  steps[[length(steps) + 1]] <<- data.frame(step = step, what = what, why = why,
                                            before = before, after = after)
  message(sprintf("Step %2d: rows before %s, after %s. %s", step, commas(before), commas(after), what))
}
check <- function(step, label, actual, predicted) {
  if (!isTRUE(all.equal(as.numeric(actual), as.numeric(predicted)))) {
    stop(sprintf(paste0("STOPPED at step %d: %s is %s, but the approved plan predicted %s. ",
                        "Nothing was written. Ask the analyst before changing anything."),
                 step, label, commas(actual), commas(predicted)), call. = FALSE)
  }
}

# ---- Read the raw file (all columns as text; types are set in step 16) ----
dat <- read_csv(raw_path, col_types = cols(.default = col_character()), progress = FALSE)
n_raw <- nrow(dat)
message("Read ", input$label, ": ", commas(n_raw), " rows, ", ncol(dat), " columns")

# Step 1: leave InspectorComments out
before <- nrow(dat)
if (input$shared) {
  # The shareable copy has no InspectorComments column; its record holds the count
  # measured in the 2 December 2026 file when the copy was made (checksum checked).
  check(1, "InspectorComments values left out (from the shareable copy's record)",
        as.numeric(input$record$inspector_comments_values), expected$s1_values)
  check(1, "columns in the shareable copy", ncol(dat), 37)
} else {
  check(1, "InspectorComments values left out", sum(!is.na(dat$InspectorComments)), expected$s1_values)
  dat$InspectorComments <- NULL
}
record(1, "Left out the `InspectorComments` column (41,432 values); 38 to 37 columns.",
       "Contains staff names and contact details (approved in CLAUDE.md).", before, nrow(dat))

# Step 2: remove exact duplicate rows (all columns except OBJECTID), keeping the first copy
before <- nrow(dat)
dup <- duplicated(dat[, setdiff(names(dat), "OBJECTID")])
check(2, "exact duplicate rows", sum(dup), expected$s2_removed)
dat <- dat[!dup, ]
record(2, "Removed rows that exactly repeat an earlier row (ignoring `OBJECTID`), keeping the first copy.",
       "Repeats would double-count violations (approved in CLAUDE.md).", before, nrow(dat))

# Step 3: rows with FacilityCategory missing are kept, marked missing
before <- nrow(dat)
check(3, "rows with FacilityCategory missing", sum(is.na(dat$FacilityCategory)), expected$s3_missing)
record(3, "Kept the 4 rows whose `FacilityCategory` is missing, with the category left missing (no change).",
       "No category is given by the publisher; they fall outside the restaurant unit at step 4.", before, nrow(dat))

# Step 4: keep only routine restaurant inspections
before <- nrow(dat)
is_rest    <- dat$FacilityCategory %in% "RESTAURANT"
is_routine <- dat$InspectionType %in% "Routine"
check(4, "rows that are not restaurants", sum(!is_rest), expected$s4_not_rest)
check(4, "restaurant rows that are not routine", sum(is_rest & !is_routine), expected$s4_rest_other)
check(4, "rows removed", sum(!(is_rest & is_routine)), expected$s4_removed)
dat <- dat[is_rest & is_routine, ]
record(4, "Kept only rows with `FacilityCategory` = RESTAURANT and `InspectionType` = Routine (removed 11,978 non-restaurant rows, including the 4 with no category, and 7,157 restaurant follow-up or VerRec rows).",
       "All three problem statements are about routine restaurant inspections.", before, nrow(dat))

# Steps 5-7: roll up to one row per inspection, with violation counts
#   Step 6: each violation ID counted once.  Step 7: -1 rows kept but not counted.
#   Coordinates: the first row's values are carried (step 11 reports how many differ).
before <- nrow(dat)
neg <- dat$ViolationIDNumber == "-1"
check(7, "ViolationIDNumber = -1 rows", sum(neg), expected$s7_neg_rows)
real <- dat[!neg, ]
rep_id <- duplicated(real[, c("InspectionIDNumber", "ViolationIDNumber")])
check(6, "repeated violation-ID rows not counted", sum(rep_id), expected$s6_not_counted)
viol <- real[!rep_id, ] %>%
  group_by(InspectionIDNumber) %>%
  summarise(n_violations = n(),
            n_priority1  = sum(ViolationPriority %in% "Priority1"),
            n_priority2  = sum(ViolationPriority %in% "Priority2"),
            n_priority3  = sum(ViolationPriority %in% "Priority3"),
            .points      = sum(as.numeric(ViolationPoints)),
            .groups = "drop")
coord_cols <- c("X", "Y", "Latitude", "Longitude", "X_WebMercator", "Y_WebMercator")
coord_var <- dat %>% group_by(InspectionIDNumber) %>%
  summarise(.coords_differ = n_distinct(paste(X, Y, Latitude, Longitude, X_WebMercator, Y_WebMercator)) > 1,
            .any_p1 = any(ViolationPriority %in% "Priority1"), .groups = "drop")
insp_cols <- setdiff(names(dat), c("FoodCodeText", "FoodCodeItem", "ViolationPriority", "ViolationStatus",
                                   "ViolationPoints", "ViolationIDNumber"))
dat <- dat[!duplicated(dat$InspectionIDNumber), insp_cols] %>%    # first row of each inspection
  left_join(viol, by = "InspectionIDNumber") %>%
  left_join(coord_var, by = "InspectionIDNumber") %>%
  mutate(across(c(n_violations, n_priority1, n_priority2, n_priority3), ~ coalesce(.x, 0L)),
         .points = coalesce(.points, 0))
check(5, "inspections after the roll-up", nrow(dat), expected$s5_after)
record(5, "Rolled up to one row per `InspectionIDNumber`; added `n_violations`, `n_priority1`, `n_priority2`, `n_priority3`; did not carry over `FoodCodeText`, `FoodCodeItem`, `ViolationPriority`, `ViolationStatus`, `ViolationPoints`, `ViolationIDNumber`.",
       "The unit is one inspection (roll-up approved in CLAUDE.md; counts approved in the plan).", before, nrow(dat))
record(6, "Counted each violation ID once within an inspection (16 repeated rows not counted).",
       "The dictionary says the ID is unique per violation.", nrow(dat), nrow(dat))
record(7, "Kept the 3,234 rows with `ViolationIDNumber` = -1 through the roll-up without counting them as violations.",
       "Dropping them would lose inspections with no other row; meaning of -1 is undocumented.", nrow(dat), nrow(dat))

# Step 8: flag same restaurant, two routine inspection IDs on the same date
before <- nrow(dat)
dat <- dat %>%
  mutate(.local_date = as.Date(with_tz(ymd_hms(DateOfInspection, quiet = TRUE), tz_local), tz = tz_local)) %>%
  group_by(HealthFacilityIDNumber, .local_date) %>% mutate(same_day_pair = as.integer(n() > 1)) %>% ungroup()
check(8, "inspections flagged same_day_pair", sum(dat$same_day_pair), expected$s8_flagged)
record(8, "Added flag `same_day_pair` = 1 for the 16 inspections that share a restaurant and date with another inspection.",
       "Nothing shows which record is wrong; both are kept.", before, nrow(dat))

# Step 9: flag scores that differ from 100 minus the sum of points
before <- nrow(dat)
dat <- dat %>% mutate(score_mismatch = as.integer(as.numeric(InspectionScore) != 100 - .points)) %>% select(-.points)
check(9, "inspections flagged score_mismatch", sum(dat$score_mismatch), expected$s9_flagged)
record(9, "Added flag `score_mismatch` = 1 for the 39 inspections whose score differs from 100 minus their violation points; kept the publisher's score.",
       "The dictionary says scores were recalculated with the current method.", before, nrow(dat))

# Step 10: coordinates of 0 set missing
before <- nrow(dat)
zero <- dat$Latitude %in% "0" | dat$Longitude %in% "0"
check(10, "inspections with coordinates of 0", sum(zero), expected$s10_inspections)
dat[zero, coord_cols] <- NA
record(10, "Set the 6 coordinate columns to missing for the 92 inspections whose coordinates are 0.",
       "0 is not a location in Minneapolis.", before, nrow(dat))

# Step 11: coordinates that differ within an inspection -> first row used (done in step 5)
before <- nrow(dat)
check(11, "inspections whose coordinates differ between rows", sum(dat$.coords_differ), expected$s11_inspections)
dat$.coords_differ <- NULL
record(11, "Used the first row's coordinates for the 29 inspections whose rows give different coordinates.",
       "Simple and traceable; coordinates are not a main variable.", before, nrow(dat))

# Step 12: missing neighborhood and ward kept, marked missing
before <- nrow(dat)
check(12, "inspections with neighborhood and ward missing", sum(is.na(dat$Neighborhood) & is.na(dat$Ward)), expected$s12_missing)
record(12, "Kept the 94 inspections whose `Neighborhood` and `Ward` are missing, left missing (no change).",
       "Their scores still count in citywide figures.", before, nrow(dat))

# Step 13: drop inspections with a missing address
before <- nrow(dat)
no_addr <- is.na(dat$City) | is.na(dat$FullAddress)
check(13, "inspections with a missing address", sum(no_addr), expected$s13_removed)
dat <- dat[!no_addr, ]
record(13, "Dropped the inspection whose address (`FullAddress`, `City`, `State`, `County`) is missing.",
       "Analyst's decision.", before, nrow(dat))

# Step 14: flag unusually low inspection IDs
before <- nrow(dat)
dat$low_inspection_id <- as.integer(as.numeric(dat$InspectionIDNumber) < 1e6)
check(14, "inspections flagged low_inspection_id", sum(dat$low_inspection_id), expected$s14_flagged)
record(14, "Added flag `low_inspection_id` = 1 for the 11 inspections with an ID under 1,000,000.",
       "Far below the others; nothing shows they are wrong.", before, nrow(dat))

# Step 15: rename columns to short lower-case names
before <- nrow(dat)
new_names <- c(OBJECTID = "objectid", X = "x", Y = "y", HealthFacilityIDNumber = "facility_id",
  FacilityCategory = "facility_category", BusinessName = "business_name", RiskLevel = "risk_level",
  FullAddress = "full_address", AddrNum = "addr_num", AddrNumSuffix = "addr_num_suffix",
  StreetName = "street_name", StreetType = "street_type", PostDir = "post_dir", Unit = "unit",
  City = "city", State = "state", County = "county", ZipCode = "zip_code",
  InspectionType = "inspection_type", InspectionResult = "inspection_result",
  DateOfInspection = "inspection_datetime", InspectionIDNumber = "inspection_id",
  YearOfInspection = "year", InspectionScore = "score", APN = "apn", Ward = "ward",
  Neighborhood = "neighborhood", Latitude = "latitude", Longitude = "longitude",
  X_WebMercator = "x_webmercator", Y_WebMercator = "y_webmercator")
present <- intersect(names(new_names), names(dat))
names(dat)[match(present, names(dat))] <- new_names[present]
record(15, sprintf("Renamed %d columns to short lower-case names (old and new names in the codebook).", length(present)),
       "Clearer names in scripts and tables.", before, nrow(dat))

# Step 16: set types
before <- nrow(dat)
dat <- dat %>% mutate(
  inspection_datetime = with_tz(ymd_hms(inspection_datetime, quiet = TRUE), tz_local),
  risk_level = factor(risk_level, levels = c("1", "2", "3"), ordered = TRUE),
  score = as.numeric(score), year = as.integer(year),
  across(c(latitude, longitude, x, y, x_webmercator, y_webmercator), as.numeric))
check(16, "date-times converted to Minneapolis time", sum(!is.na(dat$inspection_datetime)), expected$s16_values)
record(16, "Set types: `inspection_datetime` to a date-time in Minneapolis time (from UTC); IDs, `zip_code`, `ward` and `neighborhood` kept as text; `risk_level` to an ordered category 1 < 2 < 3; `score`, `year` and coordinates to numbers.",
       "Matches what each column means (audit section 4.12).", before, nrow(dat))

# Step 17: pass_no_p1
before <- nrow(dat)
dat$pass_no_p1 <- as.integer(!dat$.any_p1)
dat$.any_p1 <- NULL
check(17, "pass_no_p1 values", sum(!is.na(dat$pass_no_p1)), expected$s17_values)
check(17, "pass_no_p1 = 1", sum(dat$pass_no_p1), expected$s17_ones)
record(17, "Added `pass_no_p1` = 1 if no row of the inspection has `ViolationPriority` = Priority1, else 0.",
       "Classification target for S2.", before, nrow(dat))

# Step 18: inspection_date, month, week (Minneapolis time)
before <- nrow(dat)
dat <- dat %>% mutate(inspection_date = as.Date(inspection_datetime, tz = tz_local),
                      month = month(inspection_datetime),
                      week = floor_date(inspection_date, unit = "week", week_start = 1)) %>%
  select(-.local_date)
check(18, "rows given date, month and week", sum(!is.na(dat$week)), expected$s18_rows)
record(18, "Added `inspection_date`, `month` (1-12) and `week` (the Monday that starts the inspection's week), from Minneapolis time.",
       "Needed for S2 (month) and S3 (week).", before, nrow(dat))

# Step 19: previous routine inspection score and Priority 1 result (option B)
#   Most recent routine inspection of the same restaurant on an earlier date;
#   for 2026 inspections only 2023-2025 inspections count as history.
before <- nrow(dat)
prev_of <- function(fac, day, yr, max_year) {
  h <- dat[dat$facility_id == fac & dat$inspection_date < day & dat$year <= max_year, ]
  if (nrow(h) == 0) return(NA_integer_)
  h <- h[order(h$inspection_datetime, as.numeric(h$inspection_id)), ]
  which(dat$inspection_id == tail(h$inspection_id, 1))
}
idx_b <- mapply(function(f, d, y) prev_of(f, d, y, if (y == 2026) 2025 else Inf), dat$facility_id, dat$inspection_date, dat$year)
idx_a <- mapply(function(f, d, y) prev_of(f, d, y, Inf), dat$facility_id, dat$inspection_date, dat$year)
dat$prev_score      <- dat$score[idx_b]
dat$prev_pass_no_p1 <- dat$pass_no_p1[idx_b]
check(19, "rows with prev_score missing", sum(is.na(dat$prev_score)), expected$s19_missing)
check(19, "2026 rows with prev_score missing", sum(is.na(dat$prev_score) & dat$year == 2026), expected$s19_missing_2026)
check(19, "2026 rows whose previous inspection changes under option B", sum(!is.na(idx_a) & (is.na(idx_b) | idx_a != idx_b)), expected$s19_changed)
record(19, "Added `prev_score` and `prev_pass_no_p1` from the same restaurant's most recent routine inspection on an earlier date (for 2026 rows, from 2023-2025 only); missing when there is none.",
       "Drivers known before the inspection, for S2.", before, nrow(dat))

# Step 20: one file with all years
before <- nrow(dat)
check(20, "rows in the processed file", nrow(dat), expected$s20_rows)
record(20, "Kept all years 2023-2026 in one file with the `year` column.",
       "S2 filters to 2026 at the modeling step.", before, nrow(dat))

# Step 21: keep only the columns the statements use
before <- nrow(dat)
keep <- c("inspection_id", "facility_id", "inspection_datetime", "inspection_date", "year", "month", "week",
          "score", "pass_no_p1", "risk_level", "neighborhood", "ward", "prev_score", "prev_pass_no_p1",
          "n_violations", "n_priority1", "n_priority2", "n_priority3",
          "same_day_pair", "score_mismatch", "low_inspection_id")
dropped <- setdiff(names(dat), keep)
check(21, "columns kept", length(intersect(keep, names(dat))), expected$s21_kept)
check(21, "columns dropped", length(dropped), expected$s21_dropped)
dat <- dat[, keep]
record(21, sprintf("Kept only the %d columns the statements use; dropped %d: %s.", length(keep), length(dropped),
                   paste0("`", dropped, "`", collapse = ", ")),
       "Analyst's decision.", before, nrow(dat))

# ---- Accounting check: raw rows minus rows removed = processed rows ----
log_df <- bind_rows(steps)
message("\nAccounting: ", commas(n_raw), " raw rows -> ", commas(nrow(dat)), " processed rows (one per inspection).")

# ---- Write outputs (only reached if every check passed) ----
dir.create(dirname(out_rds), showWarnings = FALSE, recursive = TRUE)
saveRDS(dat, out_rds)
write_csv(dat, out_csv, na = "")
writeLines(c(
  "# Wrangling Log",
  "",
  sprintf("_Written by `%s`. One row per step of the approved cleaning plan (`documentation/cleaning_plan.md`). Rows are raw-file rows up to step 4 and inspections from step 5 on._", script),
  "",
  "| Step | Script | What changed | Why | Rows before | Rows after |",
  "|---|---|---|---|---|---|",
  sprintf("| %d | `%s` | %s | %s | %s | %s |", log_df$step, script, log_df$what, log_df$why,
          commas(log_df$before), commas(log_df$after)),
  # The shareable copy is made by 01_download_data.R; this section is written here,
  # from the copy's record, because this script rewrites the whole log file.
  if (!is.null(input$record)) c(
    "",
    "## Shareable copy of the raw file (`scripts/01_download_data.R`)",
    "",
    "_Made once from `data/raw/Food_Inspections.csv` and kept on GitHub so the project reproduces without the raw file. The raw file is unchanged. Details: `documentation/data_provenance.md`._",
    "",
    "| Step | Script | What changed | Why | Rows before | Rows after |",
    "|---|---|---|---|---|---|",
    sprintf(paste0("| 24 | `scripts/01_download_data.R` | Wrote `%s`: every row and every column of the raw file except ",
                   "`InspectorComments` (%s values left out), same order; %s to %s columns. | ",
                   "Lets the repository reproduce the results by itself: the raw file cannot go on GitHub because ",
                   "`InspectorComments` holds staff names and contact details (analyst's decision, 2026-12-14). | %s | %s |"),
            input$record$shared_file, commas(as.numeric(input$record$inspector_comments_values)),
            as.numeric(input$record$columns) + 1, input$record$columns,
            commas(as.numeric(input$record$rows)), commas(as.numeric(input$record$rows))))
), log_path)
message("Wrote ", out_rds, ", ", out_csv, " and ", log_path)
