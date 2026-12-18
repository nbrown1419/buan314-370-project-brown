# Wrangling Log

_Written by `scripts/03_clean_data.R`. One row per step of the approved cleaning plan (`documentation/cleaning_plan.md`). Rows are raw-file rows up to step 4 and inspections from step 5 on._

| Step | Script | What changed | Why | Rows before | Rows after |
|---|---|---|---|---|---|
| 1 | `scripts/03_clean_data.R` | Left out the `InspectorComments` column (41,432 values); 38 to 37 columns. | Contains staff names and contact details (approved in CLAUDE.md). | 50,122 | 50,122 |
| 2 | `scripts/03_clean_data.R` | Removed rows that exactly repeat an earlier row (ignoring `OBJECTID`), keeping the first copy. | Repeats would double-count violations (approved in CLAUDE.md). | 50,122 | 47,305 |
| 3 | `scripts/03_clean_data.R` | Kept the 4 rows whose `FacilityCategory` is missing, with the category left missing (no change). | No category is given by the publisher; they fall outside the restaurant unit at step 4. | 47,305 | 47,305 |
| 4 | `scripts/03_clean_data.R` | Kept only rows with `FacilityCategory` = RESTAURANT and `InspectionType` = Routine (removed 11,978 non-restaurant rows, including the 4 with no category, and 7,157 restaurant follow-up or VerRec rows). | All three problem statements are about routine restaurant inspections. | 47,305 | 28,170 |
| 5 | `scripts/03_clean_data.R` | Rolled up to one row per `InspectionIDNumber`; added `n_violations`, `n_priority1`, `n_priority2`, `n_priority3`; did not carry over `FoodCodeText`, `FoodCodeItem`, `ViolationPriority`, `ViolationStatus`, `ViolationPoints`, `ViolationIDNumber`. | The unit is one inspection (roll-up approved in CLAUDE.md; counts approved in the plan). | 28,170 | 4,664 |
| 6 | `scripts/03_clean_data.R` | Counted each violation ID once within an inspection (16 repeated rows not counted). | The dictionary says the ID is unique per violation. | 4,664 | 4,664 |
| 7 | `scripts/03_clean_data.R` | Kept the 3,234 rows with `ViolationIDNumber` = -1 through the roll-up without counting them as violations. | Dropping them would lose inspections with no other row; meaning of -1 is undocumented. | 4,664 | 4,664 |
| 8 | `scripts/03_clean_data.R` | Added flag `same_day_pair` = 1 for the 16 inspections that share a restaurant and date with another inspection. | Nothing shows which record is wrong; both are kept. | 4,664 | 4,664 |
| 9 | `scripts/03_clean_data.R` | Added flag `score_mismatch` = 1 for the 39 inspections whose score differs from 100 minus their violation points; kept the publisher's score. | The dictionary says scores were recalculated with the current method. | 4,664 | 4,664 |
| 10 | `scripts/03_clean_data.R` | Set the 6 coordinate columns to missing for the 92 inspections whose coordinates are 0. | 0 is not a location in Minneapolis. | 4,664 | 4,664 |
| 11 | `scripts/03_clean_data.R` | Used the first row's coordinates for the 29 inspections whose rows give different coordinates. | Simple and traceable; coordinates are not a main variable. | 4,664 | 4,664 |
| 12 | `scripts/03_clean_data.R` | Kept the 94 inspections whose `Neighborhood` and `Ward` are missing, left missing (no change). | Their scores still count in citywide figures. | 4,664 | 4,664 |
| 13 | `scripts/03_clean_data.R` | Dropped the inspection whose address (`FullAddress`, `City`, `State`, `County`) is missing. | Analyst's decision. | 4,664 | 4,663 |
| 14 | `scripts/03_clean_data.R` | Added flag `low_inspection_id` = 1 for the 11 inspections with an ID under 1,000,000. | Far below the others; nothing shows they are wrong. | 4,663 | 4,663 |
| 15 | `scripts/03_clean_data.R` | Renamed 31 columns to short lower-case names (old and new names in the codebook). | Clearer names in scripts and tables. | 4,663 | 4,663 |
| 16 | `scripts/03_clean_data.R` | Set types: `inspection_datetime` to a date-time in Minneapolis time (from UTC); IDs, `zip_code`, `ward` and `neighborhood` kept as text; `risk_level` to an ordered category 1 < 2 < 3; `score`, `year` and coordinates to numbers. | Matches what each column means (audit section 4.12). | 4,663 | 4,663 |
| 17 | `scripts/03_clean_data.R` | Added `pass_no_p1` = 1 if no row of the inspection has `ViolationPriority` = Priority1, else 0. | Classification target for S2. | 4,663 | 4,663 |
| 18 | `scripts/03_clean_data.R` | Added `inspection_date`, `month` (1-12) and `week` (the Monday that starts the inspection's week), from Minneapolis time. | Needed for S2 (month) and S3 (week). | 4,663 | 4,663 |
| 19 | `scripts/03_clean_data.R` | Added `prev_score` and `prev_pass_no_p1` from the same restaurant's most recent routine inspection on an earlier date (for 2026 rows, from 2023-2025 only); missing when there is none. | Drivers known before the inspection, for S2. | 4,663 | 4,663 |
| 20 | `scripts/03_clean_data.R` | Kept all years 2023-2026 in one file with the `year` column. | S2 filters to 2026 at the modeling step. | 4,663 | 4,663 |
| 21 | `scripts/03_clean_data.R` | Kept only the 21 columns the statements use; dropped 23: `x`, `y`, `objectid`, `facility_category`, `business_name`, `full_address`, `addr_num`, `addr_num_suffix`, `street_name`, `street_type`, `post_dir`, `unit`, `city`, `state`, `county`, `zip_code`, `inspection_type`, `inspection_result`, `apn`, `latitude`, `longitude`, `x_webmercator`, `y_webmercator`. | Analyst's decision. | 4,663 | 4,663 |

## Shareable copy of the raw file (`scripts/01_download_data.R`)

_Made once from `data/raw/Food_Inspections.csv` and kept on GitHub so the project reproduces without the raw file. The raw file is unchanged. Details: `documentation/data_provenance.md`._

| Step | Script | What changed | Why | Rows before | Rows after |
|---|---|---|---|---|---|
| 24 | `scripts/01_download_data.R` | Wrote `data/processed/Food_Inspections_no_comments.csv.gz`: every row and every column of the raw file except `InspectorComments` (41,432 values left out), same order; 38 to 37 columns. | Lets the repository reproduce the results by itself: the raw file cannot go on GitHub because `InspectorComments` holds staff names and contact details (analyst's decision, 2026-12-14). | 50,122 | 50,122 |

## Model training file (`scripts/11_model_data.R`)

_Written by `scripts/11_model_data.R`. Starts from the processed file (`data/processed/restaurant_inspections.rds`) and writes `data/processed/model_training_2026.rds`; the processed file itself is unchanged._

| Step | Script | What changed | Why | Rows before | Rows after |
|---|---|---|---|---|---|
| 22 | `scripts/11_model_data.R` | Kept the 2026 inspections only (removed 3,421 from 2023-2025). | Statement 2 names 2026 as the training history; earlier years only supply each restaurant's previous result (step 19). | 4,663 | 1,242 |
| 23 | `scripts/11_model_data.R` | Dropped the 155 inspections with no previous routine inspection (`prev_score` and `prev_pass_no_p1` missing). | Analyst's decision, 2026-12-13: both are model predictors (documentation/model_plan.md). | 1,242 | 1,087 |

## Data for the interactive report (`scripts/17_interactive_data.R`)

_Written by `scripts/17_interactive_data.R`. Each row builds one view's data in `docs/report_data.json` from the processed file; the processed file itself is unchanged. Rows before are processed inspections (steps 37-38: model rows); rows after are the view's records. Nothing is sampled or rounded: counts are exact and averages, quartiles and correlations keep full precision._

| Step | Script | What changed | Why | Rows before | Rows after |
|---|---|---|---|---|---|
| 25 | `scripts/17_interactive_data.R` | Figure 1: counted inspections at each score (summary: mean, median, quartiles, lowest and highest score, unrounded). | The view draws one bar per score. | 4,663 | 28 |
| 26 | `scripts/17_interactive_data.R` | Figure 2: counted inspections and distinct restaurants per neighborhood; missing neighborhood kept as "(no neighborhood)". | One row per neighborhood. | 4,663 | 85 |
| 27 | `scripts/17_interactive_data.R` | Figure 3: counted inspections by number of Priority 1 violations. | One bar per count. | 4,663 | 9 |
| 28 | `scripts/17_interactive_data.R` | Figure 4: counted inspections and distinct restaurants per risk level. | One bar per level. | 4,663 | 3 |
| 29 | `scripts/17_interactive_data.R` | Figure 5: per neighborhood, n, median, mean, quartiles, lowest and highest score, whiskers (most extreme scores within 1.5 x the box length) and the number below 70; plus every inspection (score, date, Priority 1 count, risk level) with `facility_id` replaced by a restaurant number 1-1,555 (order of `facility_id`). | Boxes need the statistics; dots and hover need each inspection; the restaurant number links a restaurant's inspections without writing its ID. | 4,663 | 4,748 |
| 30 | `scripts/17_interactive_data.R` | Figure 6: counted inspections and those with a Priority 1 violation per neighborhood. | One point per neighborhood. | 4,663 | 85 |
| 31 | `scripts/17_interactive_data.R` | Figure 7: counted inspections at each risk level per neighborhood. | One stacked bar per neighborhood. | 4,663 | 85 |
| 32 | `scripts/17_interactive_data.R` | Figure 8: counted inspections per score and Priority 1 result, with scores below 70 in one row (as in the static figure); plus each group's n, mean and median. | One bar per score row and group. | 4,663 | 36 |
| 33 | `scripts/17_interactive_data.R` | Figure 9: counted inspections and those with a Priority 1 violation per neighborhood and year, only for the 47 neighborhoods with 30 or more inspections (others and no neighborhood left out); years with none kept as 0; plus the city count per year. | The view draws only neighborhoods with 30 or more inspections (interactive_plan.md). | 4,663 | 192 |
| 34 | `scripts/17_interactive_data.R` | Figure 10: per neighborhood, inspections and Priority 1 results after a violation, after none, and with no earlier inspection; neighborhoods with no previous result left out. | One row per neighborhood with a previous result. | 4,663 | 83 |
| 35 | `scripts/17_interactive_data.R` | Heat map: Pearson correlation (pairwise) and rows used for each pair of the 13 numeric variables, as in 06_explore.R. | One cell per pair. | 4,663 | 169 |
| 36 | `scripts/17_interactive_data.R` | Explorer: kept neighborhood, year, `pass_no_p1` and score for every inspection; all other columns left out. | The page computes counts, shares and medians for any year and minimum size. | 4,663 | 4,663 |
| 37 | `scripts/17_interactive_data.R` | Score model (Figures 4 and 14): copied the actual score, predicted score and error for each of the 1,087 model rows from `output/tables/model_score_predictions.csv` (written by `12_model_score.R`), with no IDs and full precision; plus the model's R-squared and root mean squared error. | One point per inspection in the model file. | 1,087 | 1,087 |
| 38 | `scripts/17_interactive_data.R` | Pass model (Figure 5): copied the actual result (1 = no Priority 1 violation) and the predicted probability for each of the 1,087 model rows from `output/tables/model_pass_predictions.csv` (written by `13_model_pass.R`), with no IDs, full precision and no capping; plus the cutoff and R-squared. The page counts them in bins 0.025 wide, as in the static figure. | One value per inspection; the histogram is built on the page. | 1,087 | 1,087 |
| 39 | `scripts/17_interactive_data.R` | Tables 1-6: copied the same tables the static report shows, without recomputing them: Table 1 from `output/tables/report_key_variables.csv` (written by `16_report_static.R`), Tables 2-4 from `corr_matrix.csv`, `model_pass_confusion.csv` and `model_case_predictions.csv`, Table 5 from `documentation/codebook.md` and Table 6 from `documentation/wrangling_log.md` (steps 1-24, the steps of the processed and model files). | The page shows the same tables as the static report. | 72 | 72 |
| 40 | `scripts/17_interactive_data.R` | Fitted equations: copied every estimated coefficient (term and estimate, full precision) of the score model (28) and the pass model (28) from `output/tables/model_score_estimates.csv` and `model_pass_estimates.csv`; the page rounds them as the static report does. | Sections 5.1 and 5.2 give every coefficient. | 56 | 56 |
