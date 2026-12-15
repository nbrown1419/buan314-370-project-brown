# BUAN-314-370-Minneapolis

**Author:** Nyla Brown
**Course:** BUAN 314-370
**Language:** R

This is an exploratory data analysis of City of Minneapolis food inspection records from 2023 to 2026. It asks three things:
- how routine restaurant inspection scores vary across neighborhoods;
- how to predict each inspection's score, and whether it finds a Priority 1 violation;
- how to set up a weekly inspection-scheduling problem.

## Problem statements

| # | Type | Statement |
|---|---|---|
| 1 | Descriptive | A City of Minneapolis Health Department environmental health operations manager needs to see how routine restaurant inspection scores vary across Minneapolis neighborhoods, to understand whether certain neighborhoods pose a higher health risk than others. |
| 2 | Predictive | At the moment a routine inspection of a Minneapolis restaurant is scheduled, the manager needs two estimates per inspection. That information is neighborhood, ward, risk level, month, and the facility's previous routine inspection score and Priority 1 result. Each row is one inspection, and 2026 inspections are the training history, with 2023–2025 used only to supply each facility's prior result. The regression target is the inspection score (0 to 100), and the classification target is whether the inspection finds no Priority 1 violation (1 = yes, 0 = no). |
| 3 | Prescriptive | Each week of next year, the county environmental health operations manager decides how many routine Minneapolis restaurant inspections to schedule in each neighborhood, using the predicted failure probabilities (1 minus the predicted pass probability) from Statement 2. The objective is to maximize the expected number of routine inspections per week that find a Priority 1 violation (the sum of predicted failure probabilities over scheduled inspections). This is subject to a weekly inspection cap, a minimum inspection frequency for each risk level, and a revisit-lag limit for follow-ups, so that limited inspector time goes to the neighborhoods where violations are most likely. |

The proposal and its viability scorecard are in [documentation/proposal.md](documentation/proposal.md).

## Reports and recording

| Deliverable | Link |
|---|---|
| Static report (PDF, compiled from the LaTeX source in `report/static/`) | [LINK TO STATIC REPORT PDF] |
| Interactive report (`docs/index.html`, served by GitHub Pages) | [LINK TO INTERACTIVE REPORT] |
| Video recording | [LINK TO VIDEO RECORDING] |

## Data

- **Source:** Minneapolis Health Department, Environmental Health, *Food Inspections* (bulk health inspection data), City of Minneapolis open data portal: <https://opendata.minneapolismn.gov/datasets/food-inspections>. The bulk-data page is <https://www.minneapolismn.gov/business-services/business-assistance/run/food-safety/health-inspection-reports/bulk/>.
- **License:** Creative Commons CC0 1.0 (public domain dedication). Reuse is allowed.
- **Files the project uses** (in `data/raw/`):
  - `Food_Inspections.csv`, downloaded 2 December 2026: 50,122 rows, 38 columns, 29,634,986 bytes, SHA-256 `12dad09203ffafe9bb472b23c40a561b214ec880dc420e1bba512081490a8200`.
  - The publisher's data dictionary, `Bulk-data-field-descriptions.pdf`.

  The full record of both files is in [documentation/data_provenance.md](documentation/data_provenance.md).
- **How to obtain it:** `scripts/01_download_data.R` downloads both files from the public addresses. No sign-in or key is needed.
  - **The data CSV is not on GitHub.** Its `InspectorComments` column contains staff first names and contact details. The data dictionary *is* in the repository.

> **Important for exact reproduction:** the city updates this file. It covers "the current year and 3 previous years", and its record count was 46,296 on 6 December 2026 and 48,271 on 14 December 2026. A fresh download will therefore not match the 2 December file. `scripts/03_clean_data.R` checks every cleaning step against the counts in the approved cleaning plan, so with a different file it **stops by design** and writes nothing. To reproduce these results exactly, place the 2 December 2026 copy of `Food_Inspections.csv` (checksum above) in `data/raw/` before running. The master script then uses that copy and downloads nothing.
>
> **Getting the 2 December 2026 file.**
> - **It is not publicly available.** It is not in this repository, because its `InspectorComments` column holds staff names and contact details. The city's portal serves only the current version.
> - **The author keeps the copy used for this project.** A reader who needs it to reproduce the results exactly should ask the author.
> - **Check the copy you receive.** Its SHA-256 checksum must be `12dad09203ffafe9bb472b23c40a561b214ec880dc420e1bba512081490a8200`. You can check it in R with `digest::digest(file = "data/raw/Food_Inspections.csv", algo = "sha256")`.
> - **Without it, the scripts still run up to the cleaning step.** With a newer download, `01_download_data.R` and `02_audit_raw_data.R` run and record and profile the new file, and `03_clean_data.R` then stops with a message naming the first count that differs.

## Software needed

| Software | Version used |
|---|---|
| R | 4.6.1 (2026-06-24) |
| RStudio | any recent version |
| R packages | curl 8.0.0, digest 0.6.39, jsonlite 2.0.0, readr 2.2.0, dplyr 1.2.1, lubridate 1.9.5, ggplot2 4.0.3, tidyr 1.3.2, tibble 3.3.1 |

An internet connection is needed only if `data/raw/` is missing a file, and for one optional record-count check in step 1. The complete session information from the last full run is in [output/session_info.txt](output/session_info.txt).

**Exact package versions:** the version of R and of every package the scripts load, plus the packages those need (44 in all), are recorded in [renv.lock](renv.lock), with a plain-text copy in [documentation/package_versions.txt](documentation/package_versions.txt). To reinstall those exact versions, run `install.packages("renv")` in R from the project folder, then `renv::restore(lockfile = "renv.lock", library = .libPaths()[1])`. renv then installs each listed version, fetching older ones from the CRAN archive. With a newer R than 4.6.1, it may need build tools to compile them (Xcode command-line tools on a Mac, Rtools on Windows).

## How to run everything

You need only R and RStudio installed.

1. **Download the project.** On the GitHub page, click **Code → Download ZIP**, then unzip the folder.
2. **Open the project.** Double-click `BUAN-314 Final Project.Rproj`. It opens in RStudio with the right working folder.
3. **Install the packages (once).** In the RStudio Console, run:
   `install.packages(c("curl", "digest", "jsonlite", "readr", "dplyr", "lubridate", "ggplot2", "tidyr", "tibble"))`
4. **Run the master script.** In the Console, run `source("scripts/00_run_all.R")`. It runs every numbered script in order, each in a fresh R session, and prints each step's time and the number of files it wrote. If something is missing, it stops with a message saying what (for example, a package to install). For exact results, see the data note above.
5. **Check the results.** The figures are in `output/figures/` and the tables in `output/tables/`. `output/run_summary.csv` lists each step with its time and status, and `output/run_files.csv` lists every file each step wrote.

**Expected run time:** about 25 seconds on a 2026 Mac laptop when the raw files are already in `data/raw/` (24.6 seconds for the 15 scripts on 14 December 2026). If the 30 MB data file has to be downloaded, add the download time.

## Folder map

| Folder or file | What it holds |
|---|---|
| `README.md` | This file |
| `BUAN-314 Final Project.Rproj` | RStudio project file; open it to start |
| `renv.lock` | R and package versions, in the form `renv::restore()` reads (plain-text copy: `documentation/package_versions.txt`) |
| `CLAUDE.md` | Standing rules the AI assistant (Claude Code) read at the start of every session |
| `data/raw/` | Files exactly as downloaded; read-only, never edited. The data CSV is kept off GitHub |
| `data/processed/` | Analysis-ready files written by the scripts: `restaurant_inspections` (4,663 routine restaurant inspections) and `model_training_2026` (the 1,087 rows the models use), each as `.rds` and `.csv` |
| `scripts/` | The numbered R scripts, run in order by `00_run_all.R`, plus `figure_style.R` (the shared figure style) |
| `documentation/` | Proposal, data provenance, data audit, cleaning plan, wrangling log, codebook, exploration plan, interactive-report plan, model plan, prompt log, postmortem |
| `output/tables/` | Every summary table, model estimate and prediction (CSV, plus a few `.txt` and `.md`) |
| `output/figures/` | Every figure (PNG and PDF), used in the static report and the slides |
| `output/run_summary.csv`, `run_files.csv`, `session_info.txt` | The record of the last full run |
| `docs/` | The interactive report (`index.html`, one hand-written file) and the shared colors (`figure_colors.css`) |
| `report/static/` | LaTeX source of the static report, compiled in Overleaf |
| `presentation/` | Slides and the link to the recording |
| `scratch/` | Quick trials; ignored by Git and not part of the project |

## Scripts

Built from each script's own header and checked against the files each step wrote in the last full run (`output/run_files.csv`).

| Script | What it does | Reads | Writes |
|---|---|---|---|
| `00_run_all.R` | Runs scripts 01 to 15 in order, each in a fresh R session. Reports each step's time and files, stops at the first failure, and checks that `data/raw/` is unchanged | the scripts | `output/run_summary.csv`, `output/run_files.csv`, `output/session_info.txt` |
| `01_download_data.R` | Downloads the data file and the data dictionary if they are not already in `data/raw/`, and records addresses, times, sizes, checksums and the file's shape. Never overwrites a raw file | the public addresses; `data/raw/` | `data/raw/` (only missing files), `documentation/data_provenance.md` |
| `02_audit_raw_data.R` | Profiles every raw column and lists data problems with counts. Report only; prints none of the comment text | `data/raw/Food_Inspections.csv` | `documentation/data_audit.md` |
| `03_clean_data.R` | Applies the approved cleaning plan step by step and checks each step's count against the plan. Writes nothing if any count differs | `data/raw/Food_Inspections.csv` | `data/processed/restaurant_inspections.rds` / `.csv`, `documentation/wrangling_log.md` |
| `04_write_codebook.R` | Writes one codebook row per variable, with definitions from the data dictionary or UNDOCUMENTED, and checks allowed values | `data/processed/restaurant_inspections.rds` | `documentation/codebook.md` |
| `05_validate_data.R` | Tests the processed data against the codebook and the wrangling log, and stops if any test fails | processed data, codebook, wrangling log, raw CSV (row count) | nothing |
| `06_explore.R` | One summary table per exploration sub-question, plus the correlation matrix of every numeric variable and its heat map | processed data, codebook | `output/tables/q01`–`q10*.csv`, `corr_*.csv`, `exploration_tables.md`; `output/figures/corr_heatmap.png` |
| `07_figure_style.R` | Checks the project colors for color-vision deficiency and exports them for the HTML report | `scripts/figure_style.R` | `output/tables/figure_palette*.csv`, `docs/figure_colors.css`, `output/figures/style_sample.png` |
| `08_figures.R` | Figures 1 to 10, one per sub-question, with the table behind each | processed data, codebook | `output/figures/fig01`–`fig10` (PNG and PDF), `output/tables/fig01`–`fig10*.csv` |
| `09_report_data.R` | Writes the colors and figure 5's data into the generated blocks of the hand-written HTML report | processed data, `fig05` table, `docs/figure_colors.css` | `docs/index.html` (between its START/END markers only) |
| `10_predictor_candidates.R` | Evidence for candidate predictors of both targets on the 2026 rows, including the training-row correlation matrix. Fits nothing | processed data | `output/tables/predictor_candidates_*.csv`, `corr_matrix_training_2026.csv`, `corr_rows_used_training_2026.csv` |
| `11_model_data.R` | Builds the model rows: keeps 2026 (step 22) and drops inspections with no previous inspection (step 23), giving 1,087 rows | processed data | `data/processed/model_training_2026.rds` / `.csv`, its own section of `documentation/wrangling_log.md` |
| `12_model_score.R` | Ordinary linear regression of `score` on the chosen predictors, with fit, equation, worked examples and two check figures | `model_training_2026.rds` | `output/tables/model_score_*`, `output/figures/model_score_*` |
| `13_model_pass.R` | Linear probability model of `pass_no_p1` on the same predictors: range of predictions, the 0.5-cutoff two-by-two table and a figure | `model_training_2026.rds` | `output/tables/model_pass_*`, `output/figures/model_pass_*` |
| `14_case_predictions.R` | Predictions from both models for the three decision-maker cases, with checks against the data range | `model_training_2026.rds`, the saved estimates | `output/tables/model_case_predictions.csv`, `model_case_worked_example.csv` |
| `15_record_versions.R` | Finds every package the scripts load by reading them, and records the R version and the version of each package and of the packages they need. Stops if a loaded package is missing from the record | `scripts/*.R`, the installed packages | `renv.lock`, `documentation/package_versions.txt` |
| `figure_style.R` | Shared figure style and fixed category colors; loaded by the figure and model scripts. Not run on its own | nothing | nothing |

## AI-use statement

**[DRAFT: Nyla to review and confirm or rewrite.]** I used Claude Code (Anthropic's AI coding assistant) throughout this project.
- **What Claude did:** it wrote and ran the R scripts, drafted the documentation files, and built the figures and the HTML report from my instructions.
- **What I did:** I am the analyst and decision-maker. I wrote the problem statements, approved every cleaning step, chose the exploration questions, the chart forms and the model predictors, decided how missing values were handled, and decided the interpretation of the results. Claude drafted some of its wording, which I checked against the estimates and revised.
- **How it is recorded:** the standing rules I gave the assistant are in `CLAUDE.md`, and every prompt I gave, with what came back and the files changed, is in [documentation/prompt_log.md](documentation/prompt_log.md).
- **How it was checked:** each step was checked against printed summary tables, with counts shown beside every average and share. The whole analysis reruns from the raw data with one script.
