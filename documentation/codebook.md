# Codebook

Processed file: `data/processed/restaurant_inspections.rds` (keeps types) and `data/processed/restaurant_inspections.csv` (same data). Written by `scripts/03_clean_data.R`. One row per routine inspection of one Minneapolis restaurant: 4,663 rows, 21 columns, inspections from 2023-01-03 to 2026-11-18.

Quotes are from the publisher's data dictionary, `data/raw/Bulk-data-field-descriptions.pdf` (September 2024). Variables the script creates are described by how the script builds them.

## Variables in the processed file

| Variable | Type | Units or allowed values | Definition (data dictionary quote, or "undocumented") | Source column | Created by script |
|---|---|---|---|---|---|
| `inspection_id` | text | 4,663 unique values | "Unique identification number for the inspection" | `InspectionIDNumber` (renamed) | `03_clean_data.R` (step 15) |
| `facility_id` | text | 1,555 restaurants | "Unique identification number for the facility" | `HealthFacilityIDNumber` (renamed) | `03_clean_data.R` (step 15) |
| `inspection_datetime` | date-time, Minneapolis time | 2023-01-03 04:00 to 2026-11-18 12:00 | "Date and approximate time inspection was completed". Stored by the publisher with "+00" (UTC) and converted to Minneapolis time. | `DateOfInspection` (renamed; type set) | `03_clean_data.R` (steps 15, 16) |
| `inspection_date` | date | 2023-01-03 to 2026-11-18 | Calendar date of `inspection_datetime` in Minneapolis time | `DateOfInspection` | `03_clean_data.R` (step 18) |
| `year` | integer | 2023 to 2026 | "Year the inspection was completed" | `YearOfInspection` (renamed) | `03_clean_data.R` (step 15) |
| `month` | number | 1 to 12 | Month of `inspection_date` | `DateOfInspection` | `03_clean_data.R` (step 18) |
| `week` | date | Mondays, 2023-01-02 to 2026-11-16 | The Monday that starts the week containing `inspection_date` | `DateOfInspection` | `03_clean_data.R` (step 18) |
| `score` | number | points, 32 to 100 | "100 minus the sum of "Violation Points" for each inspection." The dictionary adds that the scoring method changed over the period and that scores are "calculated using the current method". | `InspectionScore` (renamed) | `03_clean_data.R` (step 15) |
| `pass_no_p1` | integer 0/1 | 1 = no Priority 1 violation, 0 = at least one; 1,912 of 4,663 are 1 | 1 if no row of the inspection has `ViolationPriority` = "Priority1", else 0. Dictionary on `ViolationPriority`: "Severity of the violation. "Priority1" violations are the most serious." | `ViolationPriority` | `03_clean_data.R` (step 17) |
| `risk_level` | ordered category | 1 < 2 < 3 (3,848 / 707 / 108 inspections) | "Categorization of facilities depending upon food preparation methods. This risk level determines how often the facility is inspected and is not determined through previous performance on inspections." | `RiskLevel` (renamed; type set) | `03_clean_data.R` (steps 15, 16) |
| `neighborhood` | text | 84 neighborhoods; 93 missing | "Neighborhood where the facility is located" | `Neighborhood` (renamed) | `03_clean_data.R` (step 15) |
| `ward` | text | wards 1 to 13; 93 missing | "Ward number where facility is located" | `Ward` (renamed; kept as text) | `03_clean_data.R` (steps 15, 16) |
| `prev_score` | number | points, 32 to 100; 1,555 missing (155 in 2026) | `score` of the same restaurant's most recent routine inspection on an earlier date; for 2026 inspections only 2023–2025 inspections count. Missing when there is none. | `InspectionScore`, `HealthFacilityIDNumber`, `DateOfInspection` | `03_clean_data.R` (step 19) |
| `prev_pass_no_p1` | integer 0/1 | 1,555 missing (155 in 2026) | `pass_no_p1` of that same previous inspection | `ViolationPriority`, `HealthFacilityIDNumber`, `DateOfInspection` | `03_clean_data.R` (step 19) |
| `n_violations` | integer | 0 to 32 | Number of distinct violation IDs in the inspection (each ID counted once; rows with `ViolationIDNumber` = -1 not counted). Measured at the inspection: not a predictor for S2. | `ViolationIDNumber` | `03_clean_data.R` (steps 5–7) |
| `n_priority1` | integer | 0 to 8 | Of those, how many have `ViolationPriority` = "Priority1" | `ViolationPriority` | `03_clean_data.R` (steps 5–7) |
| `n_priority2` | integer | 0 to 11 | Of those, how many have `ViolationPriority` = "Priority2" | `ViolationPriority` | `03_clean_data.R` (steps 5–7) |
| `n_priority3` | integer | 0 to 20 | Of those, how many have `ViolationPriority` = "Priority3" | `ViolationPriority` | `03_clean_data.R` (steps 5–7) |
| `same_day_pair` | integer 0/1 | 16 inspections = 1 | 1 if the same restaurant has another routine inspection ID on the same date | `HealthFacilityIDNumber`, `DateOfInspection` | `03_clean_data.R` (step 8) |
| `score_mismatch` | integer 0/1 | 39 inspections = 1 | 1 if `score` differs from 100 minus the sum of the inspection's violation points | `InspectionScore`, `ViolationPoints` | `03_clean_data.R` (step 9) |
| `low_inspection_id` | integer 0/1 | 11 inspections = 1 | 1 if `inspection_id` is under 1,000,000 (the median is about 3,970,000) | `InspectionIDNumber` | `03_clean_data.R` (step 14) |

## Renamed columns (step 15)

Old and new names of every column renamed. Columns marked "dropped" were renamed and then left out at step 21.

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

Not renamed because they were left out earlier: `InspectorComments` (step 1); `FoodCodeText`, `FoodCodeItem`, `ViolationPriority`, `ViolationStatus`, `ViolationPoints`, `ViolationIDNumber` (summarised into counts at step 5).
