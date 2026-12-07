# Codebook

**Processed file:**
- `data/processed/restaurant_inspections.rds`, which keeps the column types.
- `data/processed/restaurant_inspections.csv`, with the same data.

Both are written by `scripts/03_clean_data.R`. Each row is one routine inspection of one Minneapolis restaurant: **4,663 rows and 21 columns, so this codebook has 21 variable rows.**

**How to read the columns:**
- **Definition:** quoted from the publisher's data dictionary, `data/raw/Bulk-data-field-descriptions.pdf` ("Last updated September 2024"), with its page. Where the dictionary is silent the entry says **UNDOCUMENTED**, and the label is left blank for the analyst.
- **Allowed values or range:** what is stated somewhere, and where it is stated.
- **Observed values and share missing:** computed from the processed file on 2026-12-06, not copied from the dictionary.

## Variables

| # | Name | Label | Type | Units | Allowed values or range (stated, and where) | Observed values (processed file) | Share missing | Raw column(s) | How it was transformed | Definition (data dictionary, page) | Notes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | `inspection_id` | Inspection ID | text | none (identifier) | Not stated | 4,663 distinct values, all digits; one per row | 0.0% (0 of 4,663) | `InspectionIDNumber` | Renamed (step 15); kept as text (step 16); used to roll violation rows up to one row per inspection (step 5) | "Unique identification number for the inspection" (p. 1) | 11 IDs are under 1,000,000; see `low_inspection_id` |
| 2 | `facility_id` | Facility ID | text | none (identifier) | Not stated | 1,555 distinct values, all "LIC" followed by digits | 0.0% (0 of 4,663) | `HealthFacilityIDNumber` | Renamed (step 15) | "Unique identification number for the facility" (p. 1) | Links a restaurant's inspections over time; used to build `prev_score` and `prev_pass_no_p1` |
| 3 | `inspection_datetime` | Date and approximate time of inspection | date-time | Minneapolis time (America/Chicago) | Period: "the current year and 3 previous years" (p. 2), i.e. 2023-01-01 to the download on 2026-12-02 | 2023-01-03 04:00 to 2026-11-18 12:00 | 0.0% (0 of 4,663) | `DateOfInspection` (dictionary spells it `DateofInspection`) | Renamed (step 15); read as a date-time stored with "+00" (UTC) and converted to Minneapolis time (step 16) | "Date and approximate time inspection was completed" (p. 1) | The earliest converted time is 4:00 AM, which suggests the "+00" times may already be local. Only the time of day is affected; no date changes either way (audit section 5). |
| 4 | `inspection_date` | Date of inspection | date | calendar date | As `inspection_datetime` | 2023-01-03 to 2026-11-18 | 0.0% (0 of 4,663) | `DateOfInspection` | Date part of `inspection_datetime` in Minneapolis time (step 18) | "Date and approximate time inspection was completed" (p. 1) | |
| 5 | `year` | Year inspection was completed | integer | calendar year | 2023 to 2026 ("the current year and 3 previous years", p. 2) | 2023 to 2026 (1,015; 1,136; 1,270; 1,242) | 0.0% (0 of 4,663) | `YearOfInspection` | Renamed (step 15); set to integer (step 16) | "Year the inspection was completed" (p. 2) | Matches the year of `inspection_date` on every row |
| 6 | `month` | | number | month of year | 1 to 12 (by construction) | 1 to 12 | 0.0% (0 of 4,663) | `DateOfInspection` | Month of `inspection_date` (step 18) | UNDOCUMENTED (created in cleaning) | Whole numbers only |
| 7 | `week` | | date | the Monday starting the week | Mondays (by construction) | Mondays from 2023-01-02 to 2026-11-16 | 0.0% (0 of 4,663) | `DateOfInspection` | The Monday on or before `inspection_date` (step 18) | UNDOCUMENTED (created in cleaning) | Every value is a Monday within 6 days before its inspection date |
| 8 | `score` | Inspection score | number | points | At most 100: "100 minus the sum of "Violation Points" for each inspection" (p. 2). The problem statements say 0 to 100. | 32 to 100; all even | 0.0% (0 of 4,663) | `InspectionScore` | Renamed (step 15); set to number (step 16); publisher's value kept even where it differs from 100 minus points (step 9) | "100 minus the sum of "Violation Points" for each inspection. Over the date range contained in this data set, the method for calculating "Inspection Score" has changed." (p. 2) | 39 inspections are flagged by `score_mismatch` |
| 9 | `pass_no_p1` | | integer 0/1 | 1 = no Priority 1 violation, 0 = at least one | 0 or 1 (by construction) | 0 (2,751) and 1 (1,912) | 0.0% (0 of 4,663) | `ViolationPriority` | 1 if no row of the inspection has `ViolationPriority` = "Priority1", else 0 (step 17) | UNDOCUMENTED (created in cleaning). The source column is defined: "Severity of the violation. "Priority1" violations are the most serious." (p. 1) | Classification target for S2 |
| 10 | `risk_level` | Facility risk level | ordered category | none | 1, 2, 3: "Risk 1 facilities are typically full-service restaurants. Risk 2 facilities are restaurants that do not prepare large amounts of food in advance. Risk 3 facilities are very limited in their handling of food" (p. 1) | 1 (3,848), 2 (707), 3 (108) | 0.0% (0 of 4,663) | `RiskLevel` | Renamed (step 15); set to ordered category 1 < 2 < 3 (step 16) | "Categorization of facilities depending upon food preparation methods. This risk level determines how often the facility is inspected and is not determined through previous performance on inspections." (p. 1) | |
| 11 | `neighborhood` | Neighborhood | text | none | Not stated | 84 distinct names | 2.0% (93 of 4,663) | `Neighborhood` | Renamed (step 15); missing values kept as missing (step 12) | "Neighborhood where the facility is located" (p. 2) | |
| 12 | `ward` | Ward | text | none (ward number used as a label) | Not stated | 13 distinct values: 1 to 13 | 2.0% (93 of 4,663) | `Ward` | Renamed (step 15); kept as text (step 16); missing values kept as missing (step 12) | "Ward number where facility is located" (p. 2) | Missing on the same 93 rows as `neighborhood` |
| 13 | `prev_score` | | number | points | At most 100, as `score` | 32 to 100 | 33.3% (1,555 of 4,663); 12.5% of 2026 rows (155 of 1,242) | `InspectionScore`, `HealthFacilityIDNumber`, `DateOfInspection` | `score` of the same restaurant's most recent routine inspection on an earlier date; for 2026 rows only 2023–2025 inspections count; missing when there is none (step 19) | UNDOCUMENTED (created in cleaning) | Missing for every restaurant's first inspection in the file |
| 14 | `prev_pass_no_p1` | | integer 0/1 | 1 = previous inspection had no Priority 1 violation | 0 or 1 (by construction) | 0 and 1 | 33.3% (1,555 of 4,663); 12.5% of 2026 rows (155 of 1,242) | `ViolationPriority`, `HealthFacilityIDNumber`, `DateOfInspection` | `pass_no_p1` of the same previous inspection as `prev_score` (step 19) | UNDOCUMENTED (created in cleaning) | Missing on the same rows as `prev_score` |
| 15 | `n_violations` | | integer | count of violations | 0 or more (by construction) | 0 to 32 | 0.0% (0 of 4,663) | `ViolationIDNumber`, `ViolationPriority` | Distinct violation IDs in the inspection; each ID counted once; `-1` rows not counted (steps 5–7) | UNDOCUMENTED (created in cleaning). Source: `ViolationIDNumber` is "Unique identification number for the instance of the individual violation" (p. 2); the -1 code is UNDOCUMENTED | Equals `n_priority1` + `n_priority2` + `n_priority3` on every row. Measured at the inspection, so not a predictor for S2. |
| 16 | `n_priority1` | | integer | count of violations | 0 or more (by construction) | 0 to 8 | 0.0% (0 of 4,663) | `ViolationIDNumber`, `ViolationPriority` | Of those, the number with `ViolationPriority` = "Priority1" (steps 5–7) | UNDOCUMENTED (created in cleaning). Source: "Priority1" violations are the most serious (p. 1) | `pass_no_p1` = 1 exactly when this is 0 |
| 17 | `n_priority2` | | integer | count of violations | 0 or more (by construction) | 0 to 11 | 0.0% (0 of 4,663) | `ViolationIDNumber`, `ViolationPriority` | Of those, the number with "Priority2" (steps 5–7) | UNDOCUMENTED (created in cleaning). The dictionary does not define Priority2 | |
| 18 | `n_priority3` | | integer | count of violations | 0 or more (by construction) | 0 to 20 | 0.0% (0 of 4,663) | `ViolationIDNumber`, `ViolationPriority` | Of those, the number with "Priority3" (steps 5–7) | UNDOCUMENTED (created in cleaning). The dictionary does not define Priority3 | |
| 19 | `same_day_pair` | | integer 0/1 | 1 = flagged | 0 or 1 (by construction) | 0 (4,647), 1 (16) | 0.0% (0 of 4,663) | `HealthFacilityIDNumber`, `DateOfInspection` | 1 if the same restaurant has another routine inspection ID on the same date (step 8) | UNDOCUMENTED (created in cleaning) | |
| 20 | `score_mismatch` | | integer 0/1 | 1 = flagged | 0 or 1 (by construction) | 0 (4,624), 1 (39) | 0.0% (0 of 4,663) | `InspectionScore`, `ViolationPoints`, `ViolationIDNumber` | 1 if `score` differs from 100 minus the sum of the inspection's violation points (step 9) | UNDOCUMENTED (created in cleaning). Source: `ViolationPoints` is "Point value of the individual violation based on "Violation Priority" and "Violation Status"" (p. 2) | |
| 21 | `low_inspection_id` | | integer 0/1 | 1 = flagged | 0 or 1 (by construction) | 0 (4,652), 1 (11) | 0.0% (0 of 4,663) | `InspectionIDNumber` | 1 if the inspection ID is under 1,000,000 (step 14) | UNDOCUMENTED (created in cleaning) | The median ID is about 3,970,000 |

## Renamed columns (step 15)

The table gives the old and new name of every renamed column. Those marked "dropped" were renamed and then left out at step 21.

| Publisher's name | New name | In processed file |
|---|---|---|
| `InspectionIDNumber` | `inspection_id` | yes |
| `HealthFacilityIDNumber` | `facility_id` | yes |
| `DateOfInspection` | `inspection_datetime` | yes |
| `YearOfInspection` | `year` | yes |
| `InspectionScore` | `score` | yes |
| `RiskLevel` | `risk_level` | yes |
| `Neighborhood` | `neighborhood` | yes |
| `Ward` | `ward` | yes |
| `OBJECTID` | `objectid` | dropped |
| `X` | `x` | dropped (UNDOCUMENTED in the dictionary) |
| `Y` | `y` | dropped (UNDOCUMENTED in the dictionary) |
| `FacilityCategory` | `facility_category` | dropped (all "RESTAURANT" after step 4) |
| `BusinessName` | `business_name` | dropped |
| `FullAddress` | `full_address` | dropped |
| `AddrNum` | `addr_num` | dropped |
| `AddrNumSuffix` | `addr_num_suffix` | dropped |
| `StreetName` | `street_name` | dropped |
| `StreetType` | `street_type` | dropped |
| `PostDir` | `post_dir` | dropped |
| `Unit` | `unit` | dropped |
| `City` | `city` | dropped |
| `State` | `state` | dropped |
| `County` | `county` | dropped |
| `ZipCode` | `zip_code` | dropped |
| `InspectionType` | `inspection_type` | dropped (all "Routine" after step 4) |
| `InspectionResult` | `inspection_result` | dropped |
| `APN` | `apn` | dropped |
| `Latitude` | `latitude` | dropped |
| `Longitude` | `longitude` | dropped |
| `X_WebMercator` | `x_webmercator` | dropped |
| `Y_WebMercator` | `y_webmercator` | dropped |

Some columns were never renamed because they were left out earlier:
- `InspectorComments` was left out at step 1.
- `FoodCodeText`, `FoodCodeItem`, `ViolationPriority`, `ViolationStatus`, `ViolationPoints` and `ViolationIDNumber` were summarised into counts at step 5.
