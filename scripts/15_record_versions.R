# 15_record_versions.R
# Records the version of R and of every package the project's scripts load,
# so a reader can reinstall the same versions. Reads no data.
#
# Which packages: every package named in a library(), requireNamespace() or
# pkg:: call in scripts/*.R (found by reading the scripts), plus the packages
# those need in order to install and run (their Depends, Imports and
# LinkingTo, all the way down). Packages that come with R itself ("base"
# packages such as grDevices, tools, stats, utils) are covered by the R
# version. Nothing else installed on this computer is recorded.
#
# Writes: renv.lock                            (project root) the record in the
#                                              format renv::restore() reads
#         documentation/package_versions.txt  the same record as plain text
# Stops:  if a package the scripts load is missing from the record.

suppressPackageStartupMessages(library(jsonlite))

# ---- 1. Packages named in the scripts -----------------------------------------------
script_files <- sort(list.files("scripts", pattern = "\\.R$", full.names = TRUE))
code <- unlist(lapply(script_files, readLines, warn = FALSE))
code <- sub("#.*$", "", code)                              # ignore comments
bare <- gsub('"[^"]*"', '""', code)   # text inside quotes is not code (e.g. printed instructions)
found <- unique(c(
  unlist(regmatches(bare, gregexpr("(?<=library\\()[A-Za-z][A-Za-z0-9.]*(?=\\))", bare, perl = TRUE))),
  unlist(regmatches(code, gregexpr("(?<=requireNamespace\\(\")[A-Za-z][A-Za-z0-9.]*", code, perl = TRUE))),
  unlist(regmatches(bare, gregexpr("[A-Za-z][A-Za-z0-9.]*(?=::)", bare, perl = TRUE)))))
# 00_run_all.R checks its package list with requireNamespace(p) in a loop; read that list too.
run_all <- paste(readLines(file.path("scripts", "00_run_all.R"), warn = FALSE), collapse = " ")
listed <- regmatches(run_all, regexpr("packages <- c\\([^)]*\\)", run_all))
found <- unique(c(found, gsub('"', "", unlist(regmatches(listed, gregexpr('"[A-Za-z0-9.]+"', listed))))))

base_pkgs <- rownames(installed.packages(priority = "base"))
used_base <- sort(intersect(found, base_pkgs))
direct <- sort(setdiff(found, base_pkgs))
not_installed <- direct[!vapply(direct, requireNamespace, logical(1), quietly = TRUE)]
if (length(not_installed)) stop("Named in the scripts but not installed: ", paste(not_installed, collapse = ", "))

# ---- 2. What those packages need -------------------------------------------------------
deps <- tools::package_dependencies(direct, db = installed.packages(),
                                    which = c("Depends", "Imports", "LinkingTo"), recursive = TRUE)
needed <- sort(setdiff(unique(unlist(deps)), c(direct, base_pkgs)))
all_pkgs <- c(direct, needed)

info <- do.call(rbind, lapply(all_pkgs, function(p) {
  d <- packageDescription(p)
  data.frame(package = p, version = d$Version,
             repository = if (is.null(d$Repository)) "unknown" else d$Repository,
             role = if (p %in% direct) "loaded by the scripts" else "needed by a loaded package",
             stringsAsFactors = FALSE)
}))

# ---- 3. renv.lock ------------------------------------------------------------------------
r_version <- paste(R.version$major, R.version$minor, sep = ".")
lock <- list(
  R = list(Version = r_version,
           Repositories = list(list(Name = "CRAN", URL = "https://cloud.r-project.org"))),
  Packages = setNames(lapply(seq_len(nrow(info)), function(i)
    list(Package = info$package[i], Version = info$version[i],
         Source = "Repository", Repository = info$repository[i])), info$package))
writeLines(toJSON(lock, auto_unbox = TRUE, pretty = TRUE), "renv.lock")

# ---- 4. Plain-text copy ----------------------------------------------------------------------
fmt_rows <- function(d) sprintf("  %-14s %s", d$package, d$version)
txt <- c(
  "Package versions used by this project",
  paste0("Written by scripts/15_record_versions.R on ", format(Sys.time(), "%Y-%m-%d %H:%M %Z"), "."),
  "Machine-readable copy: renv.lock (project root).",
  "",
  paste0("R ", r_version, " (", R.version$version.string, "), ", R.version$platform),
  paste0("Packages that come with R and are used by the scripts: ", paste(used_base, collapse = ", "),
         " (their version is R's version)."),
  "",
  paste0("Loaded by the scripts (", length(direct), "), all from ", paste(unique(info$repository), collapse = ", "), ":"),
  fmt_rows(info[info$role == "loaded by the scripts", ]),
  "",
  paste0("Needed by those packages to install and run (", length(needed), "):"),
  fmt_rows(info[info$role != "loaded by the scripts", ]),
  "",
  "How to restore these versions:",
  "  In R, from the project folder, run install.packages(\"renv\") and then",
  "  renv::restore(lockfile = \"renv.lock\", library = .libPaths()[1]); renv reads renv.lock and installs",
  "  exactly the versions listed above, downloading older ones from the CRAN archive.",
  paste0("  Use R ", r_version, " for the closest match; restoring older versions on a newer R may need"),
  "  build tools (Xcode command-line tools on a Mac, Rtools on Windows) to compile packages from source.")
writeLines(txt, file.path("documentation", "package_versions.txt"))

# ---- 5. Check: every package the scripts load is in the record ------------------------------
missing <- setdiff(direct, names(lock$Packages))
if (length(missing)) stop("Loaded by the scripts but missing from the record: ", paste(missing, collapse = ", "))
cat("Recorded R", r_version, "and", nrow(info), "packages (", length(direct), "loaded by the scripts,",
    length(needed), "needed by them). Base packages used:", paste(used_base, collapse = ", "), "\n")
cat("Packages named in the scripts but missing from the record: none\n")
