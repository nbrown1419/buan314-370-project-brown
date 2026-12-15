# 01_download_data.R
# Downloads the Minneapolis food inspection data file and its data dictionary into
# data/raw/ under their original names, then writes documentation/data_provenance.md
# (addresses, date and time, size, SHA-256 checksum, rows and columns).
#
# It also makes the shareable copy of the data file (approved by the analyst on
# 2026-12-14): data/processed/Food_Inspections_no_comments.csv.gz holds every row and
# every column of data/raw/Food_Inspections.csv except InspectorComments, in the same
# order, and its record (..._record.csv) holds the source file's checksum and the
# count of InspectorComments values. The copy is made once and never overwritten;
# the script stops if the raw file no longer matches the one the copy was made from.
# When data/raw/Food_Inspections.csv is missing but the shareable copy is present
# (a fresh copy of the repository), nothing is downloaded and the copy is used.
#
# Rules this script follows:
#   - A file in data/raw/ is never edited or overwritten.
#   - If a file is already in data/raw/ with the checksum recorded in
#     data_provenance.md, it is not downloaded again.
#   - Both addresses are public: no passwords or keys.
#
# Run from the project root (the folder holding the .Rproj file),
# normally through scripts/00_run_all.R.

suppressPackageStartupMessages({
  library(curl)
  library(digest)
  library(jsonlite)
  library(readr)
})
source(file.path("scripts", "data_input.R"))

raw_dir         <- file.path("data", "raw")
provenance_path <- file.path("documentation", "data_provenance.md")

# ---- Addresses ----
landing_page    <- "https://www.minneapolismn.gov/business-services/business-assistance/run/food-safety/health-inspection-reports/bulk/"
open_data_page  <- "https://opendata.minneapolismn.gov/datasets/food-inspections/explore"
feature_service <- "https://services.arcgis.com/afSMGVsC7QlRK1kZ/arcgis/rest/services/Food_Inspections/FeatureServer/0"
count_url       <- paste0(feature_service, "/query?where=1%3D1&returnCountOnly=true&f=json")

sources <- list(
  list(item = "Data file",
       file = "Food_Inspections.csv",
       url  = "https://opendata.minneapolismn.gov/api/download/v1/items/4eea8bf452e34f8c9d9ac07c54c0b4ab/csv?layers=0"),
  list(item = "Data dictionary",
       file = "Bulk-data-field-descriptions.pdf",
       url  = "https://www.minneapolismn.gov/media/-www-content-assets/documents/Bulk-data-field-descriptions.pdf")
)

# ---- Helpers ----
# Files the analyst placed in data/raw/ by hand. The script never downloads,
# changes or deletes these; it only records their size, checksum and shape.
# They are kept off GitHub (see .gitignore) because they contain InspectorComments.
manual_files <- list(
  list(file   = "Food_Inspections_2026-12-01_desktop.csv",
       origin = "Earlier copy of `Food_Inspections.csv` the analyst saved on their computer (file dated 2026-12-01 21:41:24 CST); where and how it was downloaded was not recorded.",
       placed = "2026-12-02 21:38:51 CST",
       steps  = "Copied unchanged from the analyst's Desktop folder into `data/raw/`, renamed with its date so it does not replace the script's download, then made read-only.")
)

now_text <- function() format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z", tz = "America/Chicago")
sha256   <- function(path) digest(file = path, algo = "sha256")
commas   <- function(x) format(x, big.mark = ",", scientific = FALSE)

# Read the file table from an earlier run, so a file that is kept keeps the
# download time and checksum recorded when it was first downloaded.
read_recorded <- function(path) {
  if (!file.exists(path)) return(list())
  rows <- grep("^\\| `[^`]+` \\|", readLines(path, warn = FALSE), value = TRUE)
  out  <- list()
  for (r in rows) {
    cells <- trimws(strsplit(gsub("^\\||\\|$", "", r), "\\|")[[1]])
    if (length(cells) < 4) next
    out[[gsub("`", "", cells[1])]] <- list(downloaded = cells[2],
                                           bytes      = cells[3],
                                           sha256     = gsub("`", "", cells[4]))
  }
  out
}

# Download to a temporary file. The open-data site sometimes answers with a short
# JSON "still preparing" message instead of the CSV; wait and try again if so.
fetch <- function(url, dest) {
  for (attempt in 1:10) {
    res   <- curl_fetch_disk(url, dest, handle = new_handle(followlocation = TRUE))
    first <- readBin(dest, "raw", 1)
    if (res$status_code == 200 && length(first) == 1 && first != charToRaw("{")) return(invisible(TRUE))
    message("  Server not ready (status ", res$status_code, "); waiting 15 seconds...")
    Sys.sleep(15)
  }
  stop("Download failed after 10 attempts: ", url)
}

# ---- Download (or keep) each file ----
dir.create(raw_dir, showWarnings = FALSE, recursive = TRUE)
recorded <- read_recorded(provenance_path)
files    <- list()

for (s in sources) {
  dest <- file.path(raw_dir, s$file)
  rec  <- recorded[[s$file]]

  if (!file.exists(dest) && s$file == "Food_Inspections.csv" && file.exists(shared_data_path)) {
    message(s$file, ": not on this computer; the shareable copy without InspectorComments ",
            "is used instead and nothing is downloaded.")
    if (is.null(rec)) rec <- list(downloaded = "not recorded", bytes = "not recorded", sha256 = "not recorded")
    files[[s$file]] <- c(s, rec, status = "not on this computer; shareable copy used")
    next
  }

  if (file.exists(dest)) {
    if (!is.null(rec) && identical(sha256(dest), rec$sha256)) {
      message(s$file, ": already in data/raw/ with the recorded checksum; not downloaded again.")
      files[[s$file]] <- c(s, rec, status = "kept (checksum matches)")
      next
    }
    stop(s$file, " is already in data/raw/ but its checksum does not match the recorded one ",
         "(or none is recorded). Raw files are never overwritten, so the script stops here.")
  }

  message(s$file, ": downloading...")
  tmp <- tempfile()
  fetch(s$url, tmp)
  stamp <- now_text()
  if (!file.copy(tmp, dest, overwrite = FALSE)) stop("Could not save ", dest)
  unlink(tmp)
  Sys.chmod(dest, mode = "0444")   # read-only, so it cannot be edited by accident
  files[[s$file]] <- c(s, list(downloaded = stamp,
                               bytes      = commas(file.size(dest)),
                               sha256     = sha256(dest)),
                       status = "downloaded")
}

# ---- Shareable copy without InspectorComments (made once, never overwritten) ----
if (file.exists(raw_data_path)) {
  raw_sha <- sha256(raw_data_path)
  rec_sh  <- read_shared_record()
  if (file.exists(shared_data_path) && !is.null(rec_sh)) {
    if (!identical(rec_sh$source_sha256, raw_sha)) {
      stop("data/raw/Food_Inspections.csv is not the file the shareable copy was made from. ",
           "The shareable copy is never overwritten, so the script stops here.", call. = FALSE)
    }
    message("Shareable copy: already made from this file; not written again.")
  } else {
    full <- read_csv(raw_data_path, col_types = cols(.default = col_character()),
                     progress = FALSE, show_col_types = FALSE)
    n_comments <- sum(!is.na(full$InspectorComments))
    full$InspectorComments <- NULL
    write_csv(full, shared_data_path, na = "")
    back <- read_csv(shared_data_path, col_types = cols(.default = col_character()),
                     progress = FALSE, show_col_types = FALSE)
    if (!identical(as.data.frame(back), as.data.frame(full))) {
      unlink(shared_data_path)
      stop("The shareable copy does not read back identical to the raw file without ",
           "InspectorComments; it was deleted.", call. = FALSE)
    }
    write.csv(data.frame(
      item  = c("source_file", "source_sha256", "rows", "columns", "inspector_comments_values",
                "shared_file", "shared_sha256", "shared_bytes", "made"),
      value = c("data/raw/Food_Inspections.csv", raw_sha, nrow(full), ncol(full), n_comments,
                shared_data_path, sha256(shared_data_path), file.size(shared_data_path), now_text())),
      shared_record, row.names = FALSE)
    message("Shareable copy: wrote ", shared_data_path, " (", commas(nrow(full)), " rows, ",
            ncol(full), " columns; reads back identical) and its record.")
  }
}
shared_rec <- read_shared_record()

# ---- Rows and columns of the data file (read only; nothing is changed) ----
input     <- data_input()
data_path <- input$path
dat <- read_csv(data_path, col_types = cols(.default = col_character()),
                progress = FALSE, show_col_types = FALSE)
n_rows <- nrow(dat)
n_cols <- ncol(dat)

# ---- What one row is: checks on ViolationIDNumber and InspectionIDNumber ----
# Read-only counts used as evidence in data_provenance.md. Nothing is changed.
vid          <- dat$ViolationIDNumber
no_viol      <- !is.na(vid) & vid == "-1"
n_no_viol    <- sum(no_viol)
n_viol_rows  <- sum(!no_viol & !is.na(vid))
n_vid_na     <- sum(is.na(vid))
n_viol_ids   <- length(unique(vid[!no_viol & !is.na(vid)]))
n_inspect    <- length(unique(dat$InspectionIDNumber))
insp_no_viol <- unique(dat$InspectionIDNumber[no_viol])
# inspections that have a -1 row AND also a row with a real violation ID
n_mixed      <- length(intersect(insp_no_viol, dat$InspectionIDNumber[!no_viol & !is.na(vid)]))
n_dup_rows   <- sum(duplicated(dat[, setdiff(names(dat), "OBJECTID")]))

# ---- Files placed by hand: size, checksum, rows and columns (read only) ----
manual_rows <- vapply(manual_files, function(m) {
  p <- file.path(raw_dir, m$file)
  if (!file.exists(p)) {
    return(sprintf("| `%s` | %s | not on this computer | | | | %s |", m$file, m$placed, m$origin))
  }
  d <- read_csv(p, col_types = cols(.default = col_character()),
                progress = FALSE, show_col_types = FALSE)
  sprintf("| `%s` | %s | %s | `%s` | %s | %s | %s |", m$file, m$placed,
          commas(file.size(p)), sha256(p), commas(nrow(d)), ncol(d), m$origin)
}, character(1))

# ---- Record count the publisher's data service reports right now ----
publisher_count <- tryCatch(fromJSON(count_url)$count, error = function(e) NA)
checked_at      <- now_text()

# ---- Write documentation/data_provenance.md ----
csv <- files[["Food_Inspections.csv"]]
pdf <- files[["Bulk-data-field-descriptions.pdf"]]

lines <- c(
  "# Data Provenance",
  "",
  "_The sections down to the marker line are written by `scripts/01_download_data.R`; rerun the script rather than editing them. The sections after the marker are written by hand and kept by the script._",
  "",
  "## Sources",
  "",
  "| Item | Detail | Address | Date accessed |",
  "|---|---|---|---|",
  "| Dataset | Bulk Health Inspections Data (Food Inspections) | | |",
  "| Publisher | Environmental Health division, Minneapolis Health Department | | |",
  sprintf("| Landing page | Publisher's page for the bulk data | %s | %s |", landing_page, csv$downloaded),
  sprintf("| Open data page | Table the landing page links to | %s | %s |", open_data_page, csv$downloaded),
  sprintf("| Data file | `%s` | %s | %s |", csv$file, csv$url, csv$downloaded),
  sprintf("| Data dictionary | `%s` (\"Bulk data field descriptions\") | %s | %s |", pdf$file, pdf$url, pdf$downloaded),
  "",
  "## Files in `data/raw/`",
  "",
  "| File | Downloaded (date and time) | Size (bytes) | SHA-256 checksum | This run |",
  "|---|---|---|---|---|",
  vapply(files, function(f) sprintf("| `%s` | %s | %s | `%s` | %s |",
                                    f$file, f$downloaded, f$bytes, f$sha256, f$status),
         character(1)),
  "",
  "## Shareable copy of the data file (on GitHub)",
  "",
  "`data/raw/Food_Inspections.csv` is kept off GitHub because its `InspectorComments` column holds staff names and contact details. This copy has every other column and every row, in the same order, so the scripts reproduce the results from it when the raw file is not on the computer. It was made by this script and is never overwritten.",
  "",
  "| Item | Value |",
  "|---|---|",
  if (is.null(shared_rec)) "| Shareable copy | not made |" else c(
    sprintf("| File | `%s` |", shared_rec$shared_file),
    sprintf("| Made from | `%s` (SHA-256 `%s`) |", shared_rec$source_file, shared_rec$source_sha256),
    sprintf("| Made (date and time) | %s |", shared_rec$made),
    sprintf("| Rows | %s |", commas(as.numeric(shared_rec$rows))),
    sprintf("| Columns | %s (all except `InspectorComments`) |", shared_rec$columns),
    sprintf("| `InspectorComments` values left out (counted in the source file) | %s |",
            commas(as.numeric(shared_rec$inspector_comments_values))),
    sprintf("| Size (bytes, compressed) | %s |", commas(as.numeric(shared_rec$shared_bytes))),
    sprintf("| SHA-256 checksum | `%s` |", shared_rec$shared_sha256)),
  "",
  sprintf("File read for the counts below: `%s`.", input$label),
  "",
  "## Shape of the data file",
  "",
  "| Item | Value | Where it comes from | Checked |",
  "|---|---|---|---|",
  sprintf("| Rows in `Food_Inspections.csv` (not counting the header) | %s | `%s` | %s |",
          commas(n_rows), input$label, checked_at),
  sprintf("| Columns in `Food_Inspections.csv` | %s | `%s` | %s |",
          commas(n_cols), input$label, checked_at),
  sprintf("| Record count reported by the publisher's data service | %s | %s | %s |",
          ifelse(is.na(publisher_count), "not available", commas(publisher_count)), count_url, checked_at),
  "",
  "## Row structure of the data file (checked by this script)",
  "",
  sprintf("| Check on `%s` | Count |", input$label),
  "|---|---|",
  sprintf("| Rows | %s |", commas(n_rows)),
  sprintf("| Rows with `ViolationIDNumber` = -1 | %s |", commas(n_no_viol)),
  sprintf("| Rows with any other `ViolationIDNumber` | %s |", commas(n_viol_rows)),
  sprintf("| Rows with `ViolationIDNumber` blank | %s |", commas(n_vid_na)),
  sprintf("| Distinct `ViolationIDNumber` values among those other rows | %s |", commas(n_viol_ids)),
  sprintf("| Distinct `InspectionIDNumber` values | %s |", commas(n_inspect)),
  sprintf("| Distinct inspections that have a -1 row | %s |", commas(length(insp_no_viol))),
  sprintf("| ...of which also have a row with another `ViolationIDNumber` | %s |", commas(n_mixed)),
  sprintf("| Rows that exactly repeat another row (ignoring `OBJECTID`) | %s |", commas(n_dup_rows)),
  "",
  "## Files placed in `data/raw/` by hand",
  "",
  "These are not downloaded by the script and are not on GitHub.",
  "",
  "| File | Placed (date and time) | Size (bytes) | SHA-256 checksum | Rows | Columns | Origin |",
  "|---|---|---|---|---|---|---|",
  manual_rows,
  "",
  "## Manual steps",
  "",
  "- The two downloaded files need no manual steps: the site needs no click-through or sign-in.",
  vapply(manual_files, function(m) sprintf("- `%s`: %s", m$file, m$steps), character(1))
)
# Keep the hand-written part of the file (everything from the marker line down),
# so rerunning this script never erases it.
marker <- "<!-- HAND-WRITTEN BELOW THIS LINE: the script keeps everything from here down unchanged -->"
kept <- character(0)
if (file.exists(provenance_path)) {
  old <- readLines(provenance_path, warn = FALSE)
  at  <- match(marker, old)
  if (!is.na(at)) kept <- old[at:length(old)]
}
if (length(kept) == 0) kept <- marker
writeLines(c(lines, "", kept), provenance_path)

message("Rows: ", commas(n_rows), " | Columns: ", n_cols,
        " | Publisher's count: ", ifelse(is.na(publisher_count), "not available", commas(publisher_count)))
message("Wrote ", provenance_path)
