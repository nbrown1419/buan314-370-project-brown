# Codebook

_Written by `scripts/04_write_codebook.R` on 2026-12-19 02:05 CST. Ranges and missing shares are computed from `data/processed/restaurant_inspections.rds` (4,663 rows, 21 columns). Rerun the script rather than editing by hand; labels typed into blank Label cells are kept._

Definitions are quoted from the publisher's data dictionary, `data/raw/Bulk-data-field-descriptions.pdf` ("Bulk data field descriptions", last updated September 2024), with page and field name. Where the dictionary does not define a variable, the Notes say UNDOCUMENTED and the Label is left blank for the analyst. Step numbers refer to `documentation/wrangling_log.md`.

| Name | Label | Type | Units | Allowed values | Missing | From | Transformation | Notes |
|---|---|---|---|---|---|---|---|---|
| `inspection_id` | Inspection ID | Text | none | One unique value per row (dictionary: unique per inspection). Observed: 4,663 distinct values | 0.0% (0 of 4,663) | `InspectionIDNumber` | Renamed; kept as text (wrangling log steps 15, 16) | Dictionary p. 1, `InspectionIDNumber`: "Unique identification number for the inspection" |
| `facility_id` | Restaurant (facility) ID | Text | none | Any facility ID; repeats across a restaurant's inspections (dictionary). Observed: 1,555 distinct values | 0.0% (0 of 4,663) | `HealthFacilityIDNumber` | Renamed (step 15) | Dictionary p. 1, `HealthFacilityIDNumber`: "Unique identification number for the facility" |
| `inspection_datetime` | Date and time the inspection was completed | Date-time | Minneapolis time | 2023-01-01 to 2026-12-19 ("the current year and 3 previous years") (dictionary p. 2). Observed: 2023-01-03 04:00 to 2026-11-18 12:00 | 0.0% (0 of 4,663) | `DateOfInspection` (spelled `DateofInspection` in the dictionary) | Renamed; read as a date-time stored in UTC ("+00") and converted to Minneapolis time (steps 15, 16) | Dictionary p. 1, `DateofInspection`: "Date and approximate time inspection was completed" Period: dictionary p. 2, "Routine and follow-up inspections are included for the current year and 3 previous years." Times of day may already be local (earliest is 04:00 after conversion); dates are unaffected. |
| `inspection_date` |  | Date | none | 2023-01-01 to 2026-12-19 (dictionary p. 2 period). Observed: 2023-01-03 to 2026-11-18 | 0.0% (0 of 4,663) | `DateOfInspection` | Calendar date of `inspection_datetime` in Minneapolis time (step 18) | UNDOCUMENTED: the dictionary does not define this variable. Built from `DateofInspection` (dictionary p. 1). |
| `year` | Year the inspection was completed | Whole number | Calendar year | 2023 to 2026 (dictionary p. 2 period). Observed: 2023 to 2026 | 0.0% (0 of 4,663) | `YearOfInspection` | Renamed; stored as a whole number (steps 15, 16) | Dictionary p. 2, `YearOfInspection`: "Year the inspection was completed" |
| `month` | Month the inspection was completed | Whole number | Month of the year | 1 to 12 (by construction (calendar month)). Observed: 1 to 12 | 0.0% (0 of 4,663) | `DateOfInspection` | Month of `inspection_date` (step 18) | UNDOCUMENTED: the dictionary does not define this variable. Built from `DateofInspection` (dictionary p. 1). |
| `week` |  | Date | Week starting Monday | Mondays only (by construction). Observed: 2023-01-02 to 2026-11-16 | 0.0% (0 of 4,663) | `DateOfInspection` | The Monday that starts the week containing `inspection_date` (step 18) | UNDOCUMENTED: the dictionary does not define this variable. Built from `DateofInspection` (dictionary p. 1). |
| `score` | Inspection score | Whole number | Points | Whole number, at most 100 (100 minus a sum of violation points) (dictionary p. 2). Observed: 32 to 100 | 0.0% (0 of 4,663) | `InspectionScore` | Renamed; stored as a number (steps 15, 16). 39 rows flagged in `score_mismatch` (step 9) | Dictionary p. 2, `InspectionScore`: "100 minus the sum of "Violation Points" for each inspection. Over the date range contained in this data set, the method for calculating "Inspection Score" has changed. The "Inspection Score" in this dataset is calculated using the current method to most accurately compare inspections over time." Regression target (S2); outcome for S1. |
| `pass_no_p1` | No Priority 1 violation (1 = yes, 0 = no) | Category | none | 0 = at least one Priority 1 violation, 1 = none (by construction). Observed: 0 = 2,751; 1 = 1,912 | 0.0% (0 of 4,663) | `ViolationPriority` | 1 if no row of the inspection has `ViolationPriority` = "Priority1", else 0 (step 17) | UNDOCUMENTED: the dictionary does not define this variable. Built from `ViolationPriority`; dictionary p. 1, `ViolationPriority`: "Severity of the violation. "Priority1" violations are the most serious." Yes-or-no target (S2). |
| `risk_level` | Facility risk level | Category (ordered) | none | 1 < 2 < 3 (dictionary p. 1 (Risk 1, 2 and 3 described)). Observed: 1 = 3,848; 2 = 707; 3 = 108 | 0.0% (0 of 4,663) | `RiskLevel` | Renamed; stored as an ordered category (steps 15, 16) | Dictionary p. 1, `RiskLevel`: "Categorization of facilities depending upon food preparation methods. This risk level determines how often the facility is inspected and is not determined through previous performance on inspections. Risk 1 facilities are typically full-service restaurants. Risk 2 facilities are restaurants that do not prepare large amounts of food in advance. Risk 3 facilities are very limited in their handling of food, often serving pre-packaged items." |
| `neighborhood` | Neighborhood where the restaurant is located | Category | none | 84 approved names, listed under "Allowed neighborhood names" below (analyst's approval, 2026-12-06; not stated by the dictionary). Observed: 84 distinct values | 2.0% (93 of 4,663) | `Neighborhood` | Renamed (step 15); missing values kept as missing (step 12) | Dictionary p. 2, `Neighborhood`: "Neighborhood where the facility is located" |
| `ward` | City ward where the restaurant is located | Category | none | Not stated by the dictionary. Observed: 13 values: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13 | 2.0% (93 of 4,663) | `Ward` | Renamed; kept as text, not a number (steps 15, 16); missing values kept as missing (step 12) | Dictionary p. 2, `Ward`: "Ward number where facility is located" |
| `prev_score` | Score at the previous routine inspection | Whole number | Points | Whole number, at most 100 (same rule as `score`) (dictionary p. 2). Observed: 32 to 100 | 33.3% (1,555 of 4,663) | `InspectionScore`, `HealthFacilityIDNumber`, `DateOfInspection` | `score` of the same restaurant's most recent routine inspection on an earlier date; for 2026 rows only 2023-2025 inspections count; missing when there is none (step 19) | UNDOCUMENTED: the dictionary does not define this variable. Built from `InspectionScore` (dictionary p. 2). |
| `prev_pass_no_p1` | No Priority 1 violation at the previous inspection (1 = yes) | Category | none | 0 or 1 (same coding as `pass_no_p1`) (by construction). Observed: 0 = 1,891; 1 = 1,217 | 33.3% (1,555 of 4,663) | `ViolationPriority`, `HealthFacilityIDNumber`, `DateOfInspection` | `pass_no_p1` of that same previous inspection (step 19) | UNDOCUMENTED: the dictionary does not define this variable. Built from `ViolationPriority` (dictionary p. 1). |
| `n_violations` | Number of violations | Whole number | Violations | 0 or more; equals `n_priority1` + `n_priority2` + `n_priority3` (by construction). Observed: 0 to 32 | 0.0% (0 of 4,663) | `ViolationIDNumber`, `ViolationPriority` | Number of distinct violation IDs in the inspection; each ID counted once; rows with ID -1 not counted (steps 5-7) | UNDOCUMENTED: the dictionary does not define this variable. Built from `ViolationIDNumber`; dictionary p. 2: "Unique identification number for the instance of the individual violation". The value -1 is not explained. Measured at the inspection: not a predictor for S2. |
| `n_priority1` | Number of Priority 1 violations | Whole number | Violations | 0 to `n_violations` (by construction). Observed: 0 to 8 | 0.0% (0 of 4,663) | `ViolationPriority` | Of the counted violations, how many are "Priority1" (steps 5-7) | UNDOCUMENTED: the dictionary does not define this variable. Built from `ViolationPriority` (dictionary p. 1). 0 exactly when `pass_no_p1` = 1. |
| `n_priority2` | Number of Priority 2 violations | Whole number | Violations | 0 to `n_violations` (by construction). Observed: 0 to 11 | 0.0% (0 of 4,663) | `ViolationPriority` | Of the counted violations, how many are "Priority2" (steps 5-7) | UNDOCUMENTED: the dictionary does not define this variable. Built from `ViolationPriority` (dictionary p. 1). |
| `n_priority3` | Number of Priority 3 violations | Whole number | Violations | 0 to `n_violations` (by construction). Observed: 0 to 20 | 0.0% (0 of 4,663) | `ViolationPriority` | Of the counted violations, how many are "Priority3" (steps 5-7) | UNDOCUMENTED: the dictionary does not define this variable. Built from `ViolationPriority` (dictionary p. 1). |
| `same_day_pair` | Same-day inspection pair (flag) | Category | none | 0 = no, 1 = another inspection ID for the same restaurant on the same date (by construction). Observed: 0 = 4,647; 1 = 16 | 0.0% (0 of 4,663) | `HealthFacilityIDNumber`, `DateOfInspection` | Flag added in step 8; rows kept | UNDOCUMENTED: the dictionary does not define this variable. Data-quality flag added by this project (audit 4.5). |
| `score_mismatch` | Score differs from 100 minus violation points (flag) | Category | none | 0 = no, 1 = score differs from 100 minus the violation points (by construction). Observed: 0 = 4,624; 1 = 39 | 0.0% (0 of 4,663) | `InspectionScore`, `ViolationPoints` | Flag added in step 9; publisher's score kept | UNDOCUMENTED: the dictionary does not define this variable. Data-quality flag added by this project (audit 4.7). `ViolationPoints` is defined on dictionary p. 2. |
| `low_inspection_id` | Unusually low inspection ID (flag) | Category | none | 0 = no, 1 = inspection ID under 1,000,000 (by construction). Observed: 0 = 4,652; 1 = 11 | 0.0% (0 of 4,663) | `InspectionIDNumber` | Flag added in step 14; rows kept | UNDOCUMENTED: the dictionary does not define this variable. Data-quality flag added by this project (audit 4.8). |

## Checks

- Rows in this codebook: 21. Columns in the processed file: 21. They match.
- Variables whose definition the dictionary gives: 8. UNDOCUMENTED (label left for the analyst): 13.
- Variables with observed values outside their stated allowed values: none.
- `ward` has no stated allowed values, so it is not checked here.

## How the 0 and 1 variables are coded

These variables take only the values 0 and 1. They are created by this project (none is defined in the publisher's dictionary) and are used as numbers in the correlation matrix (`scripts/06_explore.R`). `pass_no_p1` is also the yes-or-no target of the linear probability model (`scripts/13_model_pass.R`): 1 (no Priority 1 violation) is the yes, and the model's fitted value is read as the probability of a 1. `prev_pass_no_p1` enters both models as a 0/1 predictor.

| Variable | 1 means | 0 means | Missing | Step |
|---|---|---|---|---|
| pass_no_p1 | No row of the inspection has `ViolationPriority` = "Priority1" | At least one row of the inspection has `ViolationPriority` = "Priority1" | Never | 17 |
| prev_pass_no_p1 | The restaurant's previous routine inspection had no Priority 1 violation | The restaurant's previous routine inspection had at least one Priority 1 violation | When the restaurant has no earlier routine inspection in the data | 19 |
| same_day_pair | Another inspection ID exists for the same restaurant on the same date | No other inspection ID for the same restaurant on that date | Never | 8 |
| score_mismatch | The score differs from 100 minus the inspection's violation points | The score equals 100 minus the violation points | Never | 9 |
| low_inspection_id | The inspection ID is under 1,000,000 | The inspection ID is 1,000,000 or more | Never | 14 |

## How the models code the predictors

Used only inside the model scripts (`scripts/12_model_score.R`, `scripts/13_model_pass.R`, `scripts/14_case_predictions.R`); the data files are not changed. Analyst's decisions of 2026-12-13 (documentation/model_plan.md).

| Variable | How it enters the models | Comparison group |
|---|---|---|
| `prev_score` | Number (points) | none |
| `prev_pass_no_p1` | Number, 0 or 1 | none |
| `risk_level` | Plain categories 1, 2, 3 (its stored order is not used) | Level 1 |
| `month` | Categories 1 to 11 (the 2026 rows have no December, so month 12 has no estimate) | 1 (January) |
| `ward` | Categories 1 to 13, plus "(no ward)" for rows where `ward` is missing | Ward 1 |

## Allowed neighborhood names

The 84 names below are the allowed values of `neighborhood`, approved by the analyst on 2026-12-06 as the names found in the processed data at that date. The publisher's dictionary does not list neighborhoods.

- Armatage
- Audubon Park
- Bancroft
- Beltrami
- Bottineau
- Bryn - Mawr
- Camden Industrial
- Cedar - Isles - Dean
- Cedar Riverside
- Central
- Cleveland
- Columbia Park
- Como
- Cooper
- Corcoran
- Diamond Lake
- Downtown East
- Downtown West
- East Bde Maka Ska
- East Harriet
- East Isles
- East Phillips
- Elliot Park
- Ericsson
- Field
- Folwell
- Fulton
- Hale
- Harrison
- Hawthorne
- Hiawatha
- Holland
- Howe
- Jordan
- Keewaydin
- Kenny
- Kenwood
- King Field
- Lind - Bohanon
- Linden Hills
- Logan Park
- Longfellow
- Loring Park
- Lowry Hill
- Lowry Hill East
- Lyndale
- Lynnhurst
- Marcy Holmes
- Marshall Terrace
- McKinley
- Mid - City Industrial
- Midtown Phillips
- Minnehaha
- Morris Park
- Near - North
- Nicollet Island - East Bank
- North Loop
- Northeast Park
- Northrop
- Page
- Phillips West
- Powderhorn Park
- Prospect Park - East River Road
- Seward
- Sheridan
- Shingle Creek
- South Uptown
- St. Anthony East
- St. Anthony West
- Standish
- Steven's Square - Loring Heights
- Sumner - Glenwood
- Tangletown
- University of Minnesota
- Ventura Village
- Victory
- Waite Park
- Webber - Camden
- Wenonah
- West Maka Ska
- Whittier
- Willard - Hay
- Windom
- Windom Park

## Columns dropped during cleaning

Renamed at step 15 and then left out at step 21 (publisher's name → name used before dropping): `OBJECTID` → `objectid`, `X` → `x`, `Y` → `y`, `FacilityCategory` → `facility_category`, `BusinessName` → `business_name`, `FullAddress` → `full_address`, `AddrNum` → `addr_num`, `AddrNumSuffix` → `addr_num_suffix`, `StreetName` → `street_name`, `StreetType` → `street_type`, `PostDir` → `post_dir`, `Unit` → `unit`, `City` → `city`, `State` → `state`, `County` → `county`, `ZipCode` → `zip_code`, `InspectionType` → `inspection_type`, `InspectionResult` → `inspection_result`, `APN` → `apn`, `Latitude` → `latitude`, `Longitude` → `longitude`, `X_WebMercator` → `x_webmercator`, `Y_WebMercator` → `y_webmercator`.

Left out before renaming: `InspectorComments` (step 1); `FoodCodeText`, `FoodCodeItem`, `ViolationPriority`, `ViolationStatus`, `ViolationPoints`, `ViolationIDNumber` (summarised into counts at step 5).
