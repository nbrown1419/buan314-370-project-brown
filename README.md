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
| Static report (PDF, compiled from the LaTeX source in `report/static/`) | [report/BUAN_314_F26_NYLA_BROWN.pdf](report/BUAN_314_F26_NYLA_BROWN.pdf) |
| Interactive report (`docs/index.html`, served by GitHub Pages) | [https://nbrown1419.github.io/buan314-370-project-brown/](https://nbrown1419.github.io/buan314-370-project-brown/) |
| Video recording | No Longer Required |
| Postmortem (`documentation/postmortem.md`) | [documentation/postmortem.md](documentation/postmortem.md) |

## Data

- **Source:** Minneapolis Health Department, Environmental Health, *Food Inspections* (bulk health inspection data), City of Minneapolis open data portal: <https://opendata.minneapolismn.gov/datasets/food-inspections>. The bulk-data page is <https://www.minneapolismn.gov/business-services/business-assistance/run/food-safety/health-inspection-reports/bulk/>.
- **License:** Creative Commons CC0 1.0 (public domain dedication). Reuse is allowed.
- **Files the project uses** (in `data/raw/`):
  - `Food_Inspections.csv`, downloaded 2 December 2026: 50,122 rows, 38 columns, 29,634,986 bytes, SHA-256 `12dad09203ffafe9bb472b23c40a561b214ec880dc420e1bba512081490a8200`.
  - The publisher's data dictionary, `Bulk-data-field-descriptions.pdf`.

  The full record of both files is in [documentation/data_provenance.md](documentation/data_provenance.md).
- **How to obtain it: it is included.** The raw file cannot go on GitHub, because its `InspectorComments` column holds staff first names and contact details. The repository instead holds a **shareable copy** of the 2 December 2026 file, `data/processed/Food_Inspections_no_comments.csv.gz` (2.7 MB compressed). It has every row and every other column, in the same order, with only `InspectorComments` left out, and the scripts never use that column (the cleaning drops it at step 1). Its record, `data/processed/Food_Inspections_no_comments_record.csv`, holds its checksum, the checksum of the file it was made from, and the count of comment values left out. The data dictionary is in the repository too.

> **How the scripts use it:** when `data/raw/Food_Inspections.csv` is not on the computer (as in a fresh download of this repository), the scripts read the shareable copy, check its checksum against the record, and download nothing. The results are the same as from the raw file: a fresh copy of this repository was run this way and its processed data, tables and figures matched the author's. Only two documentation files read differently: `data_audit.md` notes that it profiled the shareable copy and has no `InspectorComments` row, and `data_provenance.md` records which file was read.
>
> **Why not download the file again?** The city updates it. It covers "the current year and 3 previous years", and its record count was 46,296 on 6 December 2026 and 48,271 on 14 December 2026. A new download therefore does not match the 2 December file, and `scripts/03_clean_data.R` checks every cleaning step against the counts in the approved cleaning plan, so with a different file it **stops by design** and writes nothing. The download in `01_download_data.R` runs only when neither the raw file nor the shareable copy is present.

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
4. **Run the master script.** In the Console, run `source("scripts/00_run_all.R")`. It runs every numbered script in order, each in a fresh R session, and prints each step's time and the number of files it wrote. If something is missing, it stops with a message saying what (for example, a package to install). The data are included, so no download is needed.
5. **Check the results.** The figures are in `output/figures/` and the tables in `output/tables/`. `output/run_summary.csv` lists each step with its time and status, and `output/run_files.csv` lists every file each step wrote.

**Expected run time:** about 25 seconds on a 2026 Mac laptop when the raw files are already in `data/raw/` (25.8 seconds for the 16 scripts on 17 December 2026). If the 30 MB data file has to be downloaded, add the download time.

## Folder map

| Folder or file | What it holds |
|---|---|
| `README.md` | This file |
| `BUAN-314 Final Project.Rproj` | RStudio project file; open it to start |
| `renv.lock` | R and package versions, in the form `renv::restore()` reads (plain-text copy: `documentation/package_versions.txt`) |
| `CLAUDE.md` | Standing rules the AI assistant (Claude Code) read at the start of every session |
| `data/raw/` | Files exactly as downloaded; read-only, never edited. The data CSV is kept off GitHub |
| `data/processed/` | The shareable copy of the raw data without `InspectorComments` (`Food_Inspections_no_comments.csv.gz` and its record), and analysis-ready files written by the scripts: `restaurant_inspections` (4,663 routine restaurant inspections) and `model_training_2026` (the 1,087 rows the models use), each as `.rds` and `.csv` |
| `scripts/` | The numbered R scripts, run in order by `00_run_all.R`, plus `figure_style.R` (the shared figure style) and `data_input.R` (chooses the raw file or the shareable copy) |
| `documentation/` | Proposal, data provenance, data audit, cleaning plan, wrangling log, codebook, exploration plan, interactive-report plan, model plan, prompt log, postmortem |
| `output/tables/` | Every summary table, model estimate and prediction (CSV, plus a few `.txt` and `.md`) |
| `output/figures/` | Every figure (PNG and PDF), used in the static report and the slides |
| `output/run_summary.csv`, `run_files.csv`, `session_info.txt` | The record of the last full run |
| `docs/` | The interactive report (`index.html`, one hand-written file that carries its own styling, scripts and data, and opens offline by double-clicking), the shared colors (`figure_colors.css`) and a separate copy of the page data (`report_data.json`); `09_report_data.R` and `17_interactive_data.R` write the page's colors and data blocks |
| `report/BUAN_314_F26_NYLA_BROWN.pdf` | The static report, compiled in Overleaf from `report/static/` |
| `report/static/` | LaTeX source of the static report, compiled in Overleaf: `main.tex` and `sections/` (the author's text), plus `numbers.tex`, `tables/`, `appendix/`, `figures/` and `references.bib`, written by `16_report_static.R` |
| `presentation/` | Slides and the link to the recording |
| `scratch/` | Quick trials; ignored by Git and not part of the project |

## Scripts

Built from each script's own header and checked against the files each step wrote in the last full run (`output/run_files.csv`).

| Script | What it does | Reads | Writes |
|---|---|---|---|
| `00_run_all.R` | Runs scripts 01 to 17 in order, each in a fresh R session. Reports each step's time and files, stops at the first failure, and checks that `data/raw/` is unchanged | the scripts | `output/run_summary.csv`, `output/run_files.csv`, `output/session_info.txt` |
| `01_download_data.R` | Makes the shareable copy without `InspectorComments` from the raw file (once; never overwritten), or uses that copy when the raw file is missing. Downloads a file only when neither is present. Records addresses, times, sizes, checksums and the file's shape. Never overwrites a raw file | `data/raw/`, or the shareable copy; the public addresses only if needed | `data/processed/Food_Inspections_no_comments.csv.gz` and its record (only if missing), `data/raw/` (only missing files), `documentation/data_provenance.md` |
| `02_audit_raw_data.R` | Profiles every raw column and lists data problems with counts. Report only; prints none of the comment text | `data/raw/Food_Inspections.csv`, or the shareable copy | `documentation/data_audit.md` |
| `03_clean_data.R` | Applies the approved cleaning plan step by step and checks each step's count against the plan. Writes nothing if any count differs | `data/raw/Food_Inspections.csv`, or the shareable copy | `data/processed/restaurant_inspections.rds` / `.csv`, `documentation/wrangling_log.md` |
| `04_write_codebook.R` | Writes one codebook row per variable, with definitions from the data dictionary or UNDOCUMENTED, and checks allowed values | `data/processed/restaurant_inspections.rds` | `documentation/codebook.md` |
| `05_validate_data.R` | Tests the processed data against the codebook and the wrangling log, and stops if any test fails | processed data, codebook, wrangling log, raw CSV or shareable copy (row count) | nothing |
| `06_explore.R` | One summary table per exploration sub-question, plus the correlation matrix of every numeric variable and its heat map | processed data, codebook | `output/tables/q01`–`q10*.csv`, `corr_*.csv`, `exploration_tables.md`; `output/figures/corr_heatmap.png` |
| `07_figure_style.R` | Checks the project colors for color-vision deficiency and exports them for the HTML report | `scripts/figure_style.R` | `output/tables/figure_palette*.csv`, `docs/figure_colors.css`, `output/figures/style_sample.png` |
| `08_figures.R` | Figures 1 to 10, one per sub-question, with the table behind each | processed data, codebook | `output/figures/fig01`–`fig10` (PNG and PDF), `output/tables/fig01`–`fig10*.csv` |
| `09_report_data.R` | Writes the project colors into the colors block of the hand-written HTML report | `docs/figure_colors.css` | `docs/index.html` (between its COLORS START/END markers only) |
| `10_predictor_candidates.R` | Evidence for candidate predictors of both targets on the 2026 rows, including the training-row correlation matrix. Fits nothing | processed data | `output/tables/predictor_candidates_*.csv`, `corr_matrix_training_2026.csv`, `corr_rows_used_training_2026.csv` |
| `11_model_data.R` | Builds the model rows: keeps 2026 (step 22) and drops inspections with no previous inspection (step 23), giving 1,087 rows | processed data | `data/processed/model_training_2026.rds` / `.csv`, its own section of `documentation/wrangling_log.md` |
| `12_model_score.R` | Ordinary linear regression of `score` on the chosen predictors, with fit, equation, worked examples and two check figures | `model_training_2026.rds` | `output/tables/model_score_*` (the estimates at full precision; the reports round each number once, when they show it), `output/figures/model_score_*`, `model_score_predictions.csv` (actual, predicted and error per inspection, for the interactive report) |
| `13_model_pass.R` | Linear probability model of `pass_no_p1` on the same predictors: range of predictions, the 0.5-cutoff two-by-two table and a figure | `model_training_2026.rds` | `output/tables/model_pass_*` (the estimates at full precision; the reports round each number once, when they show it), `output/figures/model_pass_*`, `model_pass_predictions.csv` (actual result and predicted probability per inspection, for the interactive report) |
| `14_case_predictions.R` | Predictions from both models for the three decision-maker cases, with checks against the data range | `model_training_2026.rds`, the saved estimates | `output/tables/model_case_predictions.csv`, `model_case_worked_example.csv` |
| `15_record_versions.R` | Finds every package the scripts load by reading them, and records the R version and the version of each package and of the packages they need. Stops if a loaded package is missing from the record | `scripts/*.R`, the installed packages | `renv.lock`, `documentation/package_versions.txt` |
| `16_report_static.R` | Builds the generated parts of the LaTeX report: every number quoted in the author's text as a LaTeX command (so none is typed by hand), Tables 1-4 and both fitted equations from `output/tables`, the codebook and wrangling log as appendices, the bibliography (data, data dictionary, city inspection page), and copies of the figures the report uses (five in the text, nine more in Appendix D). Stops if the estimates no longer support a sentence it checks | `output/tables/`, `output/figures/`, `data/processed/`, `documentation/codebook.md`, `wrangling_log.md`, `data_provenance.md` | `report/static/numbers.tex`, `tables/`, `appendix/`, `figures/`, `references.bib`, `output/tables/report_key_variables.csv` (Table 1 as plain text, for the interactive report) |
| `17_interactive_data.R` | Builds, from the processed data, exactly the data each view of the interactive report needs (figures 1-10, the heat map, the model figures, Tables 1-6 copied from the files behind the static report's tables, both fitted equations' coefficients, and the explorer, as listed in `documentation/interactive_plan.md`), with codebook labels and no restaurant or inspection IDs, and checks one number per view against `output/tables`. Stops if any differs | `data/processed/restaurant_inspections.rds`, `documentation/codebook.md`, `output/tables/model_score_predictions.csv` and `model_score_fit.csv` (score model), `model_pass_predictions.csv` and `model_pass_fit.csv` (pass model), `output/tables/` (checks) | `docs/report_data.json`, the PAGE DATA block of `docs/index.html` (the same data plus every number in the page's text), `output/tables/report_data_records.csv`, `report_data_checks.csv`, `documentation/wrangling_log.md` (its own section) |
| `figure_style.R` | Shared figure style and fixed category colors; loaded by the figure and model scripts. Not run on its own | nothing | nothing |
| `data_input.R` | Chooses which data file scripts 01, 02, 03 and 05 read: the raw file if present, otherwise the shareable copy after checking its checksum. Not run on its own | `data/raw/`, the shareable copy and its record | nothing |

## AI-use statement

I used Claude Code (Anthropic's AI coding assistant) throughout this project.
- **What Claude did:** it wrote and ran the R scripts, drafted the documentation files, and built the figures and the HTML report from my instructions.
- **What I did:** I am the analyst and decision-maker. I wrote the problem statements, approved every cleaning step, chose the exploration questions, the chart forms and the model predictors, decided how missing values were handled, and decided the interpretation of the results. Claude drafted some of its wording, which I checked against the estimates and revised.
- **How it is recorded:** the standing rules I gave the assistant are in `CLAUDE.md`, and every prompt I gave, with what came back and the files changed, is in [documentation/prompt_log.md](documentation/prompt_log.md).
- **How it was checked:** each step was checked against printed summary tables, with counts shown beside every average and share. The whole analysis reruns from the raw data with one script.
