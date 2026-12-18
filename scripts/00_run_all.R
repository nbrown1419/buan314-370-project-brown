# 00_run_all.R
# Master script: runs every numbered script in order, each in its own clean R
# session, and reports each step as it finishes (time taken and the files it
# wrote). Stops at the first script that fails and says which one.
#
# How to run (from the project folder, the one holding the .Rproj file):
#   In RStudio: open "BUAN-314 Final Project.Rproj", then in the Console run
#     source("scripts/00_run_all.R")
#   In a terminal:
#     Rscript scripts/00_run_all.R
#
# Each numbered script runs in a fresh R process ("Rscript --vanilla"), so no
# object, setting or loaded package carries over from one script to the next
# or from whatever was open before.
#
# Writes: output/run_summary.csv   one row per step: seconds, status, files written
#         output/run_files.csv     every file written or changed, and by which step
#         output/session_info.txt  R version, platform and package versions
# Checks: the files in data/raw/ are byte-for-byte the same after the run
#         (raw files are read-only in this project).

steps <- c(
  "scripts/01_download_data.R",
  "scripts/02_audit_raw_data.R",
  "scripts/03_clean_data.R",
  "scripts/04_write_codebook.R",
  "scripts/05_validate_data.R",
  "scripts/06_explore.R",
  "scripts/07_figure_style.R",
  "scripts/08_figures.R",
  "scripts/09_report_data.R",
  "scripts/10_predictor_candidates.R",
  "scripts/11_model_data.R",
  "scripts/12_model_score.R",
  "scripts/13_model_pass.R",
  "scripts/14_case_predictions.R",
  "scripts/15_record_versions.R",
  "scripts/16_report_static.R",
  "scripts/17_interactive_data.R"
)
packages <- c("curl", "digest", "jsonlite", "readr", "dplyr", "lubridate",
              "ggplot2", "tidyr", "tibble")

# ---- 1. Checks before anything runs --------------------------------------------------
if (!file.exists(file.path("scripts", "00_run_all.R"))) {
  stop("Run this from the project folder (the one holding the .Rproj file). ",
       "In RStudio, open the .Rproj file first.", call. = FALSE)
}
missing_scripts <- steps[!file.exists(steps)]
if (length(missing_scripts)) stop("Scripts not found: ", paste(missing_scripts, collapse = ", "), call. = FALSE)
missing_pkgs <- packages[!vapply(packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing_pkgs)) {
  stop("These R packages are not installed: ", paste(missing_pkgs, collapse = ", "),
       ".\nInstall them once with:\n  install.packages(c(",
       paste0('"', missing_pkgs, '"', collapse = ", "), "))", call. = FALSE)
}

rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
watched <- c("data/processed", "documentation", "output", "docs")   # where scripts write
snapshot <- function() {
  f <- unlist(lapply(watched, list.files, recursive = TRUE, full.names = TRUE, all.files = FALSE))
  f <- f[!grepl("^output/(run_summary|run_files)\\.csv$|^output/session_info\\.txt$", f)]
  data.frame(file = f, mtime = file.mtime(f), md5 = unname(tools::md5sum(f)), stringsAsFactors = FALSE)
}
raw_before <- tools::md5sum(list.files(file.path("data", "raw"), full.names = TRUE))

# ---- 2. Run each step in its own clean R session -----------------------------------------
summary_rows <- list(); file_rows <- list()
t_all <- Sys.time()
message("Running ", length(steps), " scripts, each in a fresh R session. Started ",
        format(t_all, "%Y-%m-%d %H:%M:%S"), ".\n")
for (i in seq_along(steps)) {
  s <- steps[i]
  before <- snapshot()
  message(sprintf("[%2d/%d] %s ...", i, length(steps), s))
  t0 <- Sys.time()
  status <- system2(rscript, c("--vanilla", shQuote(s)))
  secs <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  after <- snapshot()
  m <- merge(after, before, by = "file", all.x = TRUE, suffixes = c("", "_before"))
  written <- m[is.na(m$md5_before) | m$md5 != m$md5_before | m$mtime > m$mtime_before, ]
  written$what <- ifelse(is.na(written$md5_before), "created",
                         ifelse(written$md5 != written$md5_before, "changed", "rewritten, same content"))
  if (nrow(written)) file_rows[[s]] <- data.frame(step = s, file = written$file, what = written$what)
  ok <- identical(status, 0L)
  summary_rows[[s]] <- data.frame(step = i, script = s, seconds = round(secs, 1),
                                  status = if (ok) "finished" else "FAILED",
                                  files_written = nrow(written))
  message(sprintf("        %s in %.1f s; %d file(s) written (%d created, %d changed, %d rewritten unchanged)\n",
                  if (ok) "finished" else "FAILED", secs, nrow(written),
                  sum(written$what == "created"), sum(written$what == "changed"),
                  sum(written$what == "rewritten, same content")))
  if (!ok) {
    write.csv(do.call(rbind, summary_rows), file.path("output", "run_summary.csv"), row.names = FALSE)
    stop("Step ", i, " (", s, ") failed with exit status ", status,
         ". The messages above say why. Later steps were not run.", call. = FALSE)
  }
}
total <- as.numeric(difftime(Sys.time(), t_all, units = "secs"))

# ---- 3. Raw data unchanged, summary files ------------------------------------------------
raw_after <- tools::md5sum(list.files(file.path("data", "raw"), full.names = TRUE))
if (!identical(raw_before, raw_after)) stop("A file in data/raw/ changed during the run.", call. = FALSE)

run_summary <- do.call(rbind, summary_rows)
run_files <- if (length(file_rows)) do.call(rbind, file_rows) else
  data.frame(step = character(), file = character(), what = character())
write.csv(run_summary, file.path("output", "run_summary.csv"), row.names = FALSE)
write.csv(run_files, file.path("output", "run_files.csv"), row.names = FALSE)

si <- c(paste("Run finished:", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
        paste("Total time:", round(total, 1), "seconds"), "",
        capture.output(sessionInfo()), "", "Packages used by the numbered scripts:",
        vapply(packages, function(p) paste0("  ", p, " ", as.character(packageVersion(p))), ""))
writeLines(si, file.path("output", "session_info.txt"))

message(sprintf("All %d scripts finished in %.1f seconds (%.1f minutes).", length(steps), total, total / 60))
message("data/raw/ unchanged (", length(raw_after), " files checked).")
message("Distinct files written: ", length(unique(run_files$file)),
        ". Lists: output/run_summary.csv, output/run_files.csv; versions: output/session_info.txt")
