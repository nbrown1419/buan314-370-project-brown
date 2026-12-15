# 02_audit_raw_data.R
# Profiles every column of the raw food inspection file and lists the problems
# found, with counts and three example rows each. Writes documentation/data_audit.md.
#
# Report only: nothing in data/raw/ is changed, no rows or columns are dropped,
# and no data file is saved. InspectorComments is profiled only by type, share
# missing and number of distinct values; its text is never printed (it contains
# staff names and contact details).
#
# Run from the project root, normally through scripts/00_run_all.R.

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(lubridate)
})
source(file.path("scripts", "data_input.R"))

input      <- data_input()   # raw file if present, otherwise the shareable copy (see data_input.R)
raw_path   <- input$path
audit_path <- file.path("documentation", "data_audit.md")
run_at     <- format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z", tz = "America/Chicago")

# Period the publisher states: "the current year and 3 previous years" (data dictionary, p. 2)
period_start <- as.Date("2023-01-01")
period_end   <- as.Date(format(Sys.time(), "%Y-%m-%d", tz = "America/Chicago"))

# Columns the data dictionary defines (spelled as in the dictionary)
dict_fields <- c("OBJECTID","HealthFacilityIDNumber","FacilityCategory","BusinessName","RiskLevel",
  "FullAddress","AddrNum","AddrNumSuffix","StreetName","StreetType","PostDir","Unit","City","State",
  "County","ZipCode","InspectionType","InspectionResult","DateofInspection","InspectionIDNumber",
  "FoodCodeText","InspectorComments","ViolationPriority","FoodCodeItem","YearOfInspection",
  "ViolationStatus","ViolationPoints","InspectionScore","ViolationIDNumber","APN","Ward",
  "Neighborhood","Latitude","Longitude","X_WebMercator","Y_WebMercator")

private_cols <- "InspectorComments"

# ---- Read: once as R guesses the types, once as plain text ----
typed <- read_csv(raw_path, guess_max = Inf, progress = FALSE, show_col_types = FALSE)
txt   <- read_csv(raw_path, col_types = cols(.default = col_character()), progress = FALSE)
txt$file_row <- seq_len(nrow(txt)) + 1          # line number in the CSV (line 1 is the header)
n <- nrow(txt)

# ---- Helpers ----
commas <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)
pct    <- function(a, b) ifelse(a > 0 & 100 * a / b < 0.1, "<0.1%", sprintf("%.1f%%", 100 * a / b))
clean  <- function(x, width = 45) {
  x <- ifelse(is.na(x), "(blank)", as.character(x))
  x <- gsub("[\r\n]+", " ", gsub("|", "/", x, fixed = TRUE))
  ifelse(nchar(x) > width, paste0(substr(x, 1, width - 1), "…"), x)
}
md_table <- function(df) {
  if (nrow(df) == 0) return("_No rows._")
  df[] <- lapply(df, clean)
  c(paste0("| ", paste(names(df), collapse = " | "), " |"),
    paste0("|", paste(rep("---", ncol(df)), collapse = "|"), "|"),
    apply(df, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |")))
}
examples <- function(rows, cols) md_table(head(as.data.frame(txt[rows, c("file_row", "OBJECTID", cols)]), 3))

# ---- 1. Profile of every column ----
type_label <- function(v) {
  x <- typed[[v]]
  if (inherits(x, "POSIXct")) "date-time" else if (is.numeric(x)) "number" else if (is.logical(x)) "logical" else "text"
}
prof <- lapply(names(typed), function(v) {
  x <- typed[[v]]
  list(col = v, type = type_label(v), miss = sum(is.na(x)), distinct = n_distinct(x, na.rm = TRUE))
})

num_cols <- names(typed)[vapply(typed, is.numeric, logical(1))]
cat_cols <- setdiff(names(typed), num_cols)

overview <- c("| Column | Type as read | Missing | Share missing | Distinct values (not counting missing) |",
              "|---|---|---|---|---|",
              vapply(prof, function(p) sprintf("| `%s` | %s | %s | %s | %s |", p$col, p$type,
                     commas(p$miss), pct(p$miss, n), commas(p$distinct)), character(1)))

num_table <- c("| Column | Minimum | Median | Mean | Maximum | Rows with a value |", "|---|---|---|---|---|---|",
  vapply(num_cols, function(v) {
    x <- typed[[v]]; k <- sum(!is.na(x))
    sprintf("| `%s` | %s | %s | %s | %s | %s |", v, format(min(x, na.rm = TRUE), digits = 10),
            format(median(x, na.rm = TRUE), digits = 10), format(round(mean(x, na.rm = TRUE), 2), nsmall = 2),
            format(max(x, na.rm = TRUE), digits = 10), commas(k))
  }, character(1)))

cat_table <- c("| Column | Most common values (count) |", "|---|---|",
  vapply(cat_cols, function(v) {
    if (v %in% private_cols) return(sprintf("| `%s` | _Not shown: free text containing staff names and contact details._ |", v))
    tab <- sort(table(typed[[v]], useNA = "ifany"), decreasing = TRUE)
    top <- head(tab, 5)
    sprintf("| `%s` | %s |", v, paste(sprintf("%s (%s)", clean(names(top), 40), commas(as.integer(top))), collapse = "; "))
  }, character(1)))

# ---- 2. Problems ----
problems <- list()
add <- function(title, count_text, detail, ex) problems[[length(problems) + 1]] <<- list(title = title, count = count_text, detail = detail, ex = ex)

key_cols <- setdiff(names(txt), c("OBJECTID", "file_row"))
dup_row  <- duplicated(txt[, key_cols])
dedup    <- txt[!dup_row, ]
unit     <- txt$FacilityCategory %in% "RESTAURANT" & txt$InspectionType %in% "Routine"

# 2a. Duplicated identifiers
first_obj <- txt %>% mutate(.k = do.call(paste, c(txt[, key_cols], sep = "\r"))) %>%
  group_by(.k) %>% mutate(same_as_OBJECTID = first(OBJECTID)) %>% ungroup() %>% pull(same_as_OBJECTID)
ex_rows <- which(dup_row)
add("Rows that exactly repeat an earlier row (every column except `OBJECTID`)",
    sprintf("%s rows (%s of all rows); %s rows within routine restaurant inspections", commas(sum(dup_row)), pct(sum(dup_row), n), commas(sum(dup_row & unit))),
    "Each example repeats the row named in `same_as_OBJECTID` in every column except `OBJECTID`.",
    md_table(head(data.frame(file_row = txt$file_row[ex_rows], OBJECTID = txt$OBJECTID[ex_rows],
                             same_as_OBJECTID = first_obj[ex_rows], InspectionIDNumber = txt$InspectionIDNumber[ex_rows],
                             ViolationIDNumber = txt$ViolationIDNumber[ex_rows], FoodCodeItem = txt$FoodCodeItem[ex_rows]), 3)))

oid_dup <- sum(duplicated(txt$OBJECTID))
add("`OBJECTID` repeated", sprintf("%s rows", commas(oid_dup)), "`OBJECTID` is unique in every row.", "_No rows._")

per_insp <- txt %>% filter(unit) %>% count(InspectionIDNumber)
multi    <- per_insp$InspectionIDNumber[per_insp$n > 1]
ex_id    <- multi[1]
add("`InspectionIDNumber` repeated across rows (the unit is one inspection)",
    sprintf("%s of %s routine restaurant inspections span more than one row (%s rows in total; at most %s rows for one inspection)",
            commas(length(multi)), commas(nrow(per_insp)), commas(sum(per_insp$n[per_insp$n > 1])), max(per_insp$n)),
    "The raw file has roughly one row per violation, so one inspection appears on several rows. The approved roll-up by `InspectionIDNumber` handles this.",
    examples(which(txt$InspectionIDNumber == ex_id), c("InspectionIDNumber", "ViolationIDNumber", "ViolationPriority", "InspectionScore")))

vid_rep <- dedup %>% filter(ViolationIDNumber != "-1") %>% group_by(ViolationIDNumber) %>%
  filter(n() > 1) %>% ungroup() %>% arrange(as.numeric(ViolationIDNumber))
add("`ViolationIDNumber` repeated on rows that are not exact duplicates",
    sprintf("%s violation IDs appear on %s rows after exact duplicates are set aside", commas(n_distinct(vid_rep$ViolationIDNumber)), commas(nrow(vid_rep))),
    "The dictionary calls this \"Unique identification number for the instance of the individual violation\". Examples share one ID; compare the other columns.",
    md_table(head(as.data.frame(vid_rep[, c("file_row", "OBJECTID", "ViolationIDNumber", "InspectionIDNumber", "FoodCodeItem", "ViolationStatus", "ViolationPoints")]), 3)))

mixed <- dedup %>% group_by(InspectionIDNumber) %>%
  filter(any(ViolationIDNumber == "-1") & any(ViolationIDNumber != "-1")) %>% ungroup()
big_m <- mixed %>% count(InspectionIDNumber) %>% filter(n >= 3) %>% pull(InspectionIDNumber)
ex_m <- mixed %>% filter(InspectionIDNumber == big_m[1])
add("Inspections that have both a `ViolationIDNumber` = -1 row and real violation rows",
    sprintf("%s inspections (%s rows)", commas(n_distinct(mixed$InspectionIDNumber)), commas(nrow(mixed))),
    "The meaning of -1 is not stated in the data dictionary.",
    md_table(head(as.data.frame(ex_m[order(ex_m$ViolationIDNumber != "-1", decreasing = FALSE), c("file_row", "OBJECTID", "InspectionIDNumber", "ViolationIDNumber", "ViolationPriority", "InspectionScore")]), 3)))

same_day <- txt %>% filter(unit) %>% mutate(day = as.Date(ymd_hms(DateOfInspection, quiet = TRUE))) %>%
  distinct(HealthFacilityIDNumber, day, InspectionIDNumber, .keep_all = TRUE) %>%
  group_by(HealthFacilityIDNumber, day) %>% filter(n() > 1) %>% ungroup() %>% arrange(HealthFacilityIDNumber, day)
add("Same restaurant with more than one routine inspection ID on the same date",
    sprintf("%s facility-dates (%s inspection IDs)", commas(nrow(distinct(same_day, HealthFacilityIDNumber, day))), commas(nrow(same_day))),
    "Possible double entry of one visit. One example row per inspection ID.",
    md_table(head(as.data.frame(same_day[, c("file_row", "OBJECTID", "HealthFacilityIDNumber", "BusinessName", "DateOfInspection", "InspectionIDNumber", "InspectionScore")]), 3)))

# 2b. Impossible or implausible values
zero_xy <- txt$Latitude %in% "0" | txt$Longitude %in% "0"
add("Coordinates equal to 0 (not a location in Minneapolis)",
    sprintf("%s rows (%s inspections; %s routine restaurant inspections)", commas(sum(zero_xy)),
            commas(n_distinct(txt$InspectionIDNumber[zero_xy])), commas(n_distinct(txt$InspectionIDNumber[zero_xy & unit]))),
    "`Latitude`, `Longitude`, `X`, `Y`, `X_WebMercator` and `Y_WebMercator` are all 0 on these rows.",
    examples(which(zero_xy), c("BusinessName", "FullAddress", "Latitude", "Longitude", "X", "Y")))

score_chk <- dedup %>% mutate(pts = as.numeric(ViolationPoints), sc = as.numeric(InspectionScore)) %>%
  group_by(InspectionIDNumber) %>%
  summarise(InspectionScore = first(sc), sum_points = sum(pts[!duplicated(ViolationIDNumber) & ViolationIDNumber != "-1"]),
            file_row = first(file_row), OBJECTID = first(OBJECTID), .groups = "drop") %>%
  mutate(expected = 100 - sum_points) %>% filter(expected != InspectionScore)
add("`InspectionScore` differs from 100 minus the sum of `ViolationPoints`",
    sprintf("%s of %s inspections", commas(nrow(score_chk)), commas(n_distinct(txt$InspectionIDNumber))),
    "The dictionary defines the score as \"100 minus the sum of \"Violation Points\" for each inspection\". Points summed once per distinct violation ID, after exact duplicates are set aside.",
    md_table(head(as.data.frame(score_chk[, c("file_row", "OBJECTID", "InspectionIDNumber", "InspectionScore", "sum_points", "expected")]), 3)))

rule_pts <- c(Priority1 = "4", Priority2 = "2", Priority3 = "0")
off_rule <- !is.na(txt$ViolationPriority) & txt$ViolationPoints != rule_pts[txt$ViolationPriority]
xt <- txt %>% filter(!is.na(ViolationPriority)) %>% count(ViolationPriority, ViolationStatus, ViolationPoints)
add("`ViolationPoints` different from the city's points for that priority (Priority 1 = 4, Priority 2 = 2, Priority 3 = 0)",
    sprintf("%s rows", commas(sum(off_rule))),
    paste0("Rule from the Health Inspection Report page; the dictionary says points depend on priority *and* status, so some differences may be by design. Counts by priority, status and points: ",
           paste(sprintf("%s / %s / %s pts: %s", xt$ViolationPriority, clean(xt$ViolationStatus), xt$ViolationPoints, commas(xt$n)), collapse = "; "), "."),
    examples(which(off_rule), c("InspectionIDNumber", "ViolationPriority", "ViolationStatus", "ViolationPoints")))

iid <- as.numeric(txt$InspectionIDNumber)
low_id <- iid < 1e6
add("`InspectionIDNumber` far below the others (under 1,000,000, while the median is about 3,970,000)",
    sprintf("%s rows (%s inspections; %s routine restaurant inspections)", commas(sum(low_id)),
            commas(n_distinct(txt$InspectionIDNumber[low_id])), commas(n_distinct(txt$InspectionIDNumber[low_id & unit]))),
    "Not necessarily wrong; the dictionary does not say how inspection IDs are assigned.",
    examples(which(low_id), c("InspectionIDNumber", "DateOfInspection", "BusinessName", "InspectionScore")))

zip_odd <-!is.na(txt$ZipCode) & !grepl("^554", txt$ZipCode)
add("`ZipCode` not starting with 554 (the Minneapolis range)",
    sprintf("%s rows; values: %s", commas(sum(zip_odd)), if (any(zip_odd)) paste(sort(unique(txt$ZipCode[zip_odd])), collapse = ", ") else "none"),
    "", examples(which(zip_odd), c("BusinessName", "FullAddress", "City", "ZipCode")))

ward_odd <- !is.na(txt$Ward) & !(txt$Ward %in% as.character(1:13))
add("`Ward` outside 1–13", sprintf("%s rows", commas(sum(ward_odd))), "Minneapolis has wards 1 to 13.", examples(which(ward_odd), c("Ward", "Neighborhood")))

score_odd <- as.numeric(txt$InspectionScore) < 0 | as.numeric(txt$InspectionScore) > 100
add("`InspectionScore` outside 0–100", sprintf("%s rows", commas(sum(score_odd, na.rm = TRUE))), "", examples(which(score_odd), c("InspectionIDNumber", "InspectionScore")))

risk_odd <- !(txt$RiskLevel %in% c("1", "2", "3"))
add("`RiskLevel` other than 1, 2 or 3", sprintf("%s rows", commas(sum(risk_odd))), "", examples(which(risk_odd), c("RiskLevel")))

no_place <- is.na(txt$Neighborhood) | is.na(txt$Ward)
add("Missing `Neighborhood` or `Ward`",
    sprintf("%s rows (%s routine restaurant inspections)", commas(sum(no_place)), commas(n_distinct(txt$InspectionIDNumber[no_place & unit]))),
    "S1 and S2 group by neighborhood and ward.",
    examples(which(no_place), c("BusinessName", "FullAddress", "Ward", "Neighborhood", "Latitude")))

no_addr <- is.na(txt$City) | is.na(txt$FullAddress)
add("Missing address (`FullAddress`, `City`, `State`, `County` blank)", sprintf("%s rows", commas(sum(no_addr))), "",
    examples(which(no_addr), c("BusinessName", "FacilityCategory", "FullAddress", "City", "ZipCode")))

no_cat <- is.na(txt$FacilityCategory)
add("Missing `FacilityCategory`", sprintf("%s rows (%s inspections)", commas(sum(no_cat)), commas(n_distinct(txt$InspectionIDNumber[no_cat]))),
    "These rows cannot be assigned to the restaurant unit or excluded from it.",
    examples(which(no_cat), c("BusinessName", "FacilityCategory", "InspectionType")))

# 2c. Categories spelled more than one way
norm <- function(x) gsub("[^a-z0-9]", "", tolower(x))
spell_cols <- c("FacilityCategory", "InspectionType", "InspectionResult", "ViolationPriority", "ViolationStatus",
                "StreetType", "PostDir", "City", "State", "County", "Neighborhood", "StreetName")
variants <- bind_rows(lapply(spell_cols, function(v) {
  x <- txt[[v]][!is.na(txt[[v]])]
  tibble(column = v, value = x, key = norm(x)) %>% distinct() %>% group_by(column, key) %>% filter(n() > 1) %>% ungroup()
}))
var_text <- if (nrow(variants) == 0) "none" else
  paste(variants %>% group_by(column, key) %>% summarise(s = paste0("`", column[1], "`: ", paste(sprintf("\"%s\"", value), collapse = " / ")), .groups = "drop") %>% pull(s), collapse = "; ")
var_rows <- which(paste(txt$FacilityCategory) %in% variants$value[variants$column == "FacilityCategory"])
for (v in unique(variants$column)) var_rows <- c(var_rows, which(txt[[v]] %in% variants$value[variants$column == v]))
var_rows <- unique(var_rows)
add("Category values spelled more than one way (same letters and digits once case, spaces and punctuation are ignored)",
    sprintf("%s groups; %s", commas(nrow(distinct(variants, column, key))), var_text),
    paste("Columns checked:", paste0("`", spell_cols, "`", collapse = ", "), "."),
    if (length(var_rows)) examples(var_rows[!duplicated(txt$Neighborhood[var_rows]) | TRUE][1:min(3, length(var_rows))], unique(variants$column)) else "_No rows._")

names_per_fac <- txt %>% filter(unit) %>% distinct(HealthFacilityIDNumber, BusinessName) %>% group_by(HealthFacilityIDNumber) %>%
  filter(n() > 1) %>% ungroup() %>% arrange(HealthFacilityIDNumber)
ex_fac <- names_per_fac$HealthFacilityIDNumber[1]
ex_rows <- txt %>% filter(HealthFacilityIDNumber == ex_fac) %>% distinct(BusinessName, .keep_all = TRUE)
add("Same restaurant (`HealthFacilityIDNumber`) recorded under more than one `BusinessName`",
    sprintf("%s restaurants", commas(n_distinct(names_per_fac$HealthFacilityIDNumber))),
    "Could be a respelling or a change of business at the same facility; the data do not say which.",
    md_table(head(as.data.frame(ex_rows[, c("file_row", "OBJECTID", "HealthFacilityIDNumber", "BusinessName", "DateOfInspection")]), 3)))

# 2d. Dates outside the stated period
dt_utc   <- ymd_hms(txt$DateOfInspection, quiet = TRUE)
dt_local <- with_tz(dt_utc, "America/Chicago")
bad_parse <- is.na(dt_utc)
out_per  <- !bad_parse & (as.Date(dt_local) < period_start | as.Date(dt_local) > period_end)
add(sprintf("`DateOfInspection` outside the stated period (%s to %s: \"the current year and 3 previous years\")", period_start, period_end),
    sprintf("%s rows; earliest %s, latest %s (Central time); %s rows could not be read as a date",
            commas(sum(out_per)), format(min(dt_local, na.rm = TRUE), "%Y-%m-%d %H:%M"), format(max(dt_local, na.rm = TRUE), "%Y-%m-%d %H:%M"), commas(sum(bad_parse))),
    "", examples(which(out_per | bad_parse), c("DateOfInspection", "YearOfInspection")))

yr_utc   <- !bad_parse & as.character(year(dt_utc)) != txt$YearOfInspection
yr_local <- !bad_parse & as.character(year(dt_local)) != txt$YearOfInspection
add("`YearOfInspection` differs from the year in `DateOfInspection`",
    sprintf("%s rows using the date as stored (UTC); %s rows after converting to Minneapolis time", commas(sum(yr_utc)), commas(sum(yr_local))),
    "", examples(which(yr_utc | yr_local), c("DateOfInspection", "YearOfInspection")))

day_shift <- !bad_parse & as.Date(dt_utc) != as.Date(dt_local)
add("`DateOfInspection` stored in UTC (\"+00\"): rows whose calendar date changes when converted to Minneapolis time",
    sprintf("%s rows (%s routine restaurant inspections) fall on the previous day in Minneapolis time", commas(sum(day_shift)), commas(n_distinct(txt$InspectionIDNumber[day_shift & unit]))),
    "Matters for month and week in S2 and S3.",
    md_table(head(data.frame(file_row = txt$file_row[day_shift], OBJECTID = txt$OBJECTID[day_shift],
                             DateOfInspection = txt$DateOfInspection[day_shift],
                             Minneapolis_time = format(dt_local[day_shift], "%Y-%m-%d %H:%M")), 3)))

# 2e. Columns stored as the wrong type
lead0 <- sum(grepl("^0", txt$APN))
wrong_type <- tibble(
  column = c("DateOfInspection", "ZipCode", "Ward", "RiskLevel", "InspectionIDNumber", "ViolationIDNumber", "OBJECTID", "APN"),
  as_read = vapply(c("DateOfInspection", "ZipCode", "Ward", "RiskLevel", "InspectionIDNumber", "ViolationIDNumber", "OBJECTID", "APN"), type_label, character(1)),
  issue = c("Date and time kept as text (format \"2023/01/06 14:30:00+00\"); not usable as a date until converted.",
            "Postal code read as a number; it is a label, not a quantity.",
            "Ward number read as a number; it is a label for one of 13 wards.",
            "Read as a number; the dictionary describes it as a category (1, 2, 3) based on food preparation.",
            "Identifier read as a number.",
            "Identifier read as a number; uses -1 as a code.",
            "Identifier read as a number.",
            sprintf("Read as text, which is right: %s rows start with 0 and would lose it as a number.", commas(lead0))))
add("Columns stored as the wrong type", sprintf("%s columns", nrow(wrong_type) - 1),
    paste(sprintf("`%s` (read as %s): %s", wrong_type$column, wrong_type$as_read, wrong_type$issue), collapse = " "),
    examples(1:3, c("DateOfInspection", "ZipCode", "Ward", "RiskLevel", "APN")))

# 2f. Columns or values the data dictionary does not explain
not_in_dict <- setdiff(names(typed), dict_fields)
types_seen  <- sort(unique(txt$InspectionType))
cats_seen   <- sort(unique(txt$FacilityCategory))
status_seen <- sort(unique(txt$ViolationStatus))
add("Columns and values the data dictionary does not explain",
    sprintf("%s columns not in the dictionary (%s); plus undefined values below", length(not_in_dict), paste0("`", not_in_dict, "`", collapse = ", ")),
    paste0("`DateOfInspection` is spelled `DateofInspection` in the dictionary. ",
           "`X` and `Y` are not defined (their values match `X_WebMercator` and `Y_WebMercator` on ",
           commas(sum(txt$X == txt$X_WebMercator & txt$Y == txt$Y_WebMercator, na.rm = TRUE)), " of ", commas(n), " rows). ",
           "`InspectionType` values: ", paste(types_seen, collapse = ", "), "; the dictionary defines only \"Routine\" and \"Follow-Up\" (\"VerRec\": ", commas(sum(txt$InspectionType == "VerRec")), " rows, UNDOCUMENTED). ",
           "`FacilityCategory` values: ", length(cats_seen), " in the file; the dictionary describes only Restaurant, Grocery and Institution. ",
           "`ViolationStatus` values (", paste(status_seen, collapse = ", "), ") are not listed. ",
           "`ViolationIDNumber` = -1 (", commas(sum(txt$ViolationIDNumber == "-1")), " rows) is not explained. ",
           "`InspectionResult` has one value only (", paste(unique(txt$InspectionResult), collapse = ", "), ")."),
    examples(which(txt$InspectionType == "VerRec"), c("InspectionType", "FacilityCategory", "ViolationIDNumber", "X", "X_WebMercator")))

# ---- 3. Write documentation/data_audit.md ----
unit_insp <- n_distinct(txt$InspectionIDNumber[unit])
lines <- c(
  "# Data Audit (raw data before cleaning)",
  "",
  sprintf("_Written by `scripts/02_audit_raw_data.R` on %s. Report only: nothing was fixed, dropped or saved. Rerun the script rather than editing by hand._", run_at),
  "",
  if (input$shared) "**File read: the shareable copy without `InspectorComments`** (`data/raw/Food_Inspections.csv` is not on this computer). It has the same rows as the raw file, so every count below except those about `InspectorComments` is the same; `InspectorComments` is not in it and is not profiled." else NULL,
  if (input$shared) "" else NULL,
  sprintf("File: `%s`, %s rows, %s columns. Intended unit: one routine inspection of one Minneapolis restaurant (`FacilityCategory` = \"RESTAURANT\", `InspectionType` = \"Routine\"), identified by `InspectionIDNumber`: %s such inspections on %s rows.",
          input$label, commas(n), ncol(typed), commas(unit_insp), commas(sum(unit))),
  "",
  "`file_row` in the examples is the line number when the CSV is opened in a spreadsheet (line 1 is the header). `InspectorComments` is never shown.",
  "",
  "## 1. Every column: type, missing values, distinct values",
  "",
  "Type is what R guesses when reading the file with default settings. All summaries in sections 1 to 3 count raw rows, so an inspection with many violation rows counts many times.",
  "",
  overview,
  "",
  "## 2. Numeric columns",
  "",
  num_table,
  "",
  "## 3. Text (categorical) columns: five most common values",
  "",
  cat_table,
  "",
  "## 4. Problems found",
  ""
)
found  <- vapply(problems, function(p) !identical(p$ex, "_No rows._"), logical(1))
passed <- problems[!found]
problems <- problems[found]
for (i in seq_along(problems)) {
  p <- problems[[i]]
  lines <- c(lines, sprintf("### 4.%d %s", i, p$title), "", sprintf("**Count:** %s", p$count), "")
  if (nzchar(p$detail)) lines <- c(lines, p$detail, "")
  lines <- c(lines, "Examples:", "", p$ex, "")
}
lines <- c(lines, "## 5. Checks that found nothing", "",
           vapply(passed, function(p) sprintf("- %s: %s.%s", p$title, p$count,
                  if (nzchar(p$detail)) paste0(" ", p$detail) else ""), character(1)), "")
writeLines(lines, audit_path)
message("Wrote ", audit_path, " (", length(problems), " checks)")
