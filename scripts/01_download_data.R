# 01_download_data.R
# Downloads the Minneapolis food inspection data and its data dictionary into
# data/raw/ under their original names, then writes documentation/data_provenance.md.
#
# Rules followed:
# - Files in data/raw/ are never edited or overwritten.
# - If a file is already in data/raw/ and its SHA-256 checksum matches the one
#   recorded in data_provenance.md, it is not downloaded again.
# - No passwords or keys: both addresses are public.
#
# Run from the project root (the folder holding the .Rproj file).

suppressPackageStartupMessages({
  library(curl)
  library(digest)
  library(readr)
  library(jsonlite)
})

raw_dir         <- file.path("data", "raw")
provenance_path <- file.path("documentation", "data_provenance.md")

landing_page <- "https://www.minneapolismn.gov/business-services/business-assistance/run/food-safety/health-inspection-reports/bulk/"
open_data_page <- "https://opendata.minneapolismn.gov/datasets/food-inspections/explore"
feature_service <- "https://services.arcgis.com/afSMGVsC7QlRK1kZ/arcgis/rest/services/Food_Inspections/FeatureServer/0"

sources <- list(
  list(
    item = "Data file",
    file = "Food_Inspections.csv",
    url  = "https://opendata.minneapolismn.gov/api/download/v1/items/4eea8bf452e34f8c9d9ac07c54c0b4ab/csv?layers=0"
  ),
  list(
    item = "Data dictionary",
    file = "Bulk-data-field-descriptions.pdf",
    url  = "https://www.minneapolismn.gov/media/-www-content-assets/documents/Bulk-data-field-descriptions.pdf"
  )
)

now_text <- function() format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z", tz = "America/Chicago")
sha256   <- function(path) digest(file = path, algo = "sha256")

# ---- Read what was recorded before (so a skipped file keeps its original details) ----
read_previous <- function(path) {
  if (!file.exists(path)) return(list())
  lines <- readLines(path, warn = FALSE)
  rows  <- grep("^\\| `[^`]+` \\|", lines, value = TRUE)
  out <- list()
  for (r in rows) {
    cells <- trimws(strsplit(sub("^\\|", "", sub("\\|$", "", r)), "\\|")[[1]])
    name  <- gsub("`", "", cells[1])
    out[[name]] <- list(downloaded = cells[2], bytes = cells[3],
                        sha256 = gsub("`", "", cells[4]))
  }
  out
}
previous <- read_previous(provenance_path)

# ---- Download one file to a temporary location, retrying while the server prepares it ----
fetch <- function(url, dest) {
  for (attempt in 1:10) {
    res <- curl_fetch_disk(url, dest, handle = new_handle(followlocation = TRUE))
    if (res$status_code == 200) {
      # A JSON reply starting with "{" means the server is still preparing the file
      first <- readBin(dest, "raw", 1)
      if (length(first) == 1 && first != charToRaw("{")) return(invisible(res))
    }
    message("  Server not ready (status ", res$status_code, "), waiting 15 seconds...")
    Sys.sleep(15)
  }
  stop("Download failed after 10 attempts: ", url)
}

dir.create(raw_dir, showWarnings = FALSE, recursive = TRUE)
records <- list()

for (s in sources) {
  dest <- file.path(raw_dir, s$file)
  prev <- previous[[s$file]]

  if (file.exists(dest)) {
    current <- sha256(dest)
    if (!is.null(prev) && identical(current, prev$sha256)) {
      message(s$file, ": already present with the recorded checksum; not downloaded again.")
      records[[s$file]] <- c(s, prev, status = "kept (checksum matches)")
      next
    }
    stop(s$file, " is already in data/raw/ but its checksum does not match the recorded one. ",
         "Raw files are never overwritten, so the script stops here. Ask the analyst what to do.")
  }

  message(s$file, ": downloading...")
  tmp <- tempfile(fileext = paste0(".", tools::file_ext(s$file)))
  fetch(s$url, tmp)
  stamp <- now_text()
  ok <- file.copy(tmp, dest, overwrite = FALSE)
  unlink(tmp)
  if (!ok) stop("Could not save ", dest)
  Sys.chmod(dest, mode = "0444")   # make the raw file read-only
  records[[s$file]] <- c(s, list(downloaded = stamp,
                                 bytes = format(file.size(dest), big.mark = ",", scientific = FALSE),
                                 sha256 = sha256(dest)),
                         status = "downloaded")
  if (!is.null(prev) && !identical(records[[s$file]]$sha256, prev$sha256)) {
    message("  Note: this copy differs from the one recorded before (the publisher has updated it).")
  }
}

# ---- Rows and columns of the data file (read only, nothing changed) ----
data_file <- file.path(raw_dir, "Food_Inspections.csv")
dat <- read_csv(data_file, col_types = cols(.default = col_character()),
                progress = FALSE, show_col_types = FALSE)
n_rows <- nrow(dat)
n_cols <- ncol(dat)

# ---- Record count reported by the publisher's data service, at the time of this run ----
publisher_count <- tryCatch(
  fromJSON(paste0(feature_service, "/query?where=1%3D1&returnCountOnly=true&f=json"))$count,
  error = function(e) NA
)
count_checked <- now_text()

# ---- Write documentation/data_provenance.md ----
fmt <- function(x) format(x, big.mark = ",", scientific = FALSE)
lines <- c(
  "# Data Provenance",
  "",
  "_This file is written by `scripts/01_download_data.R`. Do not edit by hand._",
  "",
  "## Sources",
  "",
  "| Item | Detail | Source (URL) | Date accessed |",
  "|---|---|---|---|",
  sprintf("| Dataset | Bulk Health Inspections Data (Food Inspections) | %s | %s |",
          landing_page, records[["Food_Inspections.csv"]]$downloaded),
  "| Publisher | Environmental Health division, Minneapolis Health Department | | |",
  sprintf("| Open data page | Interactive table the landing page embeds | %s | %s |",
          open_data_page, records[["Food_Inspections.csv"]]$downloaded),
  sprintf("| Data file | `Food_Inspections.csv` | %s | %s |",
          sources[[1]]$url, records[["Food_Inspections.csv"]]$downloaded),
  sprintf("| Data dictionary | `Bulk-data-field-descriptions.pdf` (\"Bulk data field descriptions\") | %s | %s |",
          sources[[2]]$url, records[["Bulk-data-field-descriptions.pdf"]]$downloaded),
  "",
  "## Files in `data/raw/`",
  "",
  "| File | Downloaded (date and time) | Size (bytes) | SHA-256 checksum | Last run |",
  "|---|---|---|---|---|",
  vapply(records, function(r) sprintf("| `%s` | %s | %s | `%s` | %s |",
                                      r$file, r$downloaded, r$bytes, r$sha256, r$status),
         character(1)),
  "",
  "## Shape of the data file",
  "",
  "| Item | Detail | Source (URL) | Date accessed |",
  "|---|---|---|---|",
  sprintf("| Rows in `Food_Inspections.csv` (excluding header) | %s | data/raw/Food_Inspections.csv | %s |",
          fmt(n_rows), count_checked),
  sprintf("| Columns in `Food_Inspections.csv` | %s | data/raw/Food_Inspections.csv | %s |",
          fmt(n_cols), count_checked),
  sprintf("| Record count reported by the publisher's data service | %s | %s/query?where=1%%3D1&returnCountOnly=true&f=json | %s |",
          ifelse(is.na(publisher_count), "not available", fmt(publisher_count)),
          feature_service, count_checked),
  "",
  "## Manual steps",
  "",
  "None. Both files are downloaded by the script; no click-through or sign-in is needed."
)
writeLines(lines, provenance_path)

message("Rows: ", fmt(n_rows), "  Columns: ", n_cols,
        "  Publisher's count: ", ifelse(is.na(publisher_count), "n/a", fmt(publisher_count)))
message("Wrote ", provenance_path)
