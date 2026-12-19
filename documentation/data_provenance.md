# Data Provenance

_The sections down to the marker line are written by `scripts/01_download_data.R`; rerun the script rather than editing them. The sections after the marker are written by hand and kept by the script._

## Sources

| Item | Detail | Address | Date accessed |
|---|---|---|---|
| Dataset | Bulk Health Inspections Data (Food Inspections) | | |
| Publisher | Environmental Health division, Minneapolis Health Department | | |
| Landing page | Publisher's page for the bulk data | https://www.minneapolismn.gov/business-services/business-assistance/run/food-safety/health-inspection-reports/bulk/ | 2026-12-02 21:30:16 CST |
| Open data page | Table the landing page links to | https://opendata.minneapolismn.gov/datasets/food-inspections/explore | 2026-12-02 21:30:16 CST |
| Data file | `Food_Inspections.csv` | https://opendata.minneapolismn.gov/api/download/v1/items/4eea8bf452e34f8c9d9ac07c54c0b4ab/csv?layers=0 | 2026-12-02 21:30:16 CST |
| Data dictionary | `Bulk-data-field-descriptions.pdf` ("Bulk data field descriptions") | https://www.minneapolismn.gov/media/-www-content-assets/documents/Bulk-data-field-descriptions.pdf | 2026-12-02 21:30:17 CST |

## Files in `data/raw/`

| File | Downloaded (date and time) | Size (bytes) | SHA-256 checksum | This run |
|---|---|---|---|---|
| `Food_Inspections.csv` | 2026-12-02 21:30:16 CST | 29,634,986 | `12dad09203ffafe9bb472b23c40a561b214ec880dc420e1bba512081490a8200` | kept (checksum matches) |
| `Bulk-data-field-descriptions.pdf` | 2026-12-02 21:30:17 CST | 209,570 | `ba3f34c04082c70be365233bb2a333cd3941ba82cdd0989c7665f1b3075edc01` | kept (checksum matches) |

## Shareable copy of the data file (on GitHub)

`data/raw/Food_Inspections.csv` is kept off GitHub because its `InspectorComments` column holds staff names and contact details. This copy has every other column and every row, in the same order, so the scripts reproduce the results from it when the raw file is not on the computer. It was made by this script and is never overwritten.

| Item | Value |
|---|---|
| File | `data/processed/Food_Inspections_no_comments.csv.gz` |
| Made from | `data/raw/Food_Inspections.csv` (SHA-256 `12dad09203ffafe9bb472b23c40a561b214ec880dc420e1bba512081490a8200`) |
| Made (date and time) | 2026-12-14 22:55:08 CST |
| Rows | 50,122 |
| Columns | 37 (all except `InspectorComments`) |
| `InspectorComments` values left out (counted in the source file) | 41,432 |
| Size (bytes, compressed) | 2,698,350 |
| SHA-256 checksum | `4a2345243bcfd1c5ddcc557141bce6d2599dd13610f3ba4bd9d83f0204f7b3f2` |

File read for the counts below: `data/raw/Food_Inspections.csv`.

## Shape of the data file

| Item | Value | Where it comes from | Checked |
|---|---|---|---|
| Rows in `Food_Inspections.csv` (not counting the header) | 50,122 | `data/raw/Food_Inspections.csv` | 2026-12-19 02:05:49 CST |
| Columns in `Food_Inspections.csv` | 38 | `data/raw/Food_Inspections.csv` | 2026-12-19 02:05:49 CST |
| Record count reported by the publisher's data service | 48,522 | https://services.arcgis.com/afSMGVsC7QlRK1kZ/arcgis/rest/services/Food_Inspections/FeatureServer/0/query?where=1%3D1&returnCountOnly=true&f=json | 2026-12-19 02:05:49 CST |

## Row structure of the data file (checked by this script)

| Check on `data/raw/Food_Inspections.csv` | Count |
|---|---|
| Rows | 50,122 |
| Rows with `ViolationIDNumber` = -1 | 8,130 |
| Rows with any other `ViolationIDNumber` | 41,992 |
| Rows with `ViolationIDNumber` blank | 0 |
| Distinct `ViolationIDNumber` values among those other rows | 39,599 |
| Distinct `InspectionIDNumber` values | 10,453 |
| Distinct inspections that have a -1 row | 7,683 |
| ...of which also have a row with another `ViolationIDNumber` | 5,884 |
| Rows that exactly repeat another row (ignoring `OBJECTID`) | 2,817 |

## Files placed in `data/raw/` by hand

These are not downloaded by the script and are not on GitHub.

| File | Placed (date and time) | Size (bytes) | SHA-256 checksum | Rows | Columns | Origin |
|---|---|---|---|---|---|---|
| `Food_Inspections_2026-12-01_desktop.csv` | 2026-12-02 21:38:51 CST | 29,279,876 | `7dea3dd9d7996c5fcbe99f00252e392487ba6fc4ca762878ebab64b50e4ba0d0` | 50,122 | 38 | Earlier copy of `Food_Inspections.csv` the analyst saved on their computer (file dated 2026-12-01 21:41:24 CST); where and how it was downloaded was not recorded. |

## Manual steps

- The two downloaded files need no manual steps: the site needs no click-through or sign-in.
- `Food_Inspections_2026-12-01_desktop.csv`: Copied unchanged from the analyst's Desktop folder into `data/raw/`, renamed with its date so it does not replace the script's download, then made read-only.

<!-- HAND-WRITTEN BELOW THIS LINE: the script keeps everything from here down unchanged -->

## Course provenance fields

Every entry quotes or points to its support. **UNVERIFIED** means no supporting statement was found on the publisher's pages; it is left for the analyst to settle.

Sources read on 2026-12-02 ([H] and [P] added on the same day in a second pass):

- **[L]** Landing page: https://www.minneapolismn.gov/business-services/business-assistance/run/food-safety/health-inspection-reports/bulk/
- **[D]** Data dictionary: `data/raw/Bulk-data-field-descriptions.pdf` ("Bulk data field descriptions", 2 pages)
- **[H]** Health Inspection Report page, which the dictionary points to: https://www.minneapolismn.gov/business-services/business-assistance/run/food-safety/health-inspection-reports/ (page shows "Last updated on November 3, 2026")
- **[P]** City of Minneapolis Open Data Policy, linked from the open data portal's footer: https://www.minneapolismn.gov/government/charter-and-code-of-ordinances/city-policies/open-data-policy/
- **[O]** Open-data record for the data set, as served to the open data page https://opendata.minneapolismn.gov/datasets/food-inspections (read through https://opendata.minneapolismn.gov/api/v3/datasets/4eea8bf452e34f8c9d9ac07c54c0b4ab_0 and https://www.arcgis.com/sharing/rest/content/items/4eea8bf452e34f8c9d9ac07c54c0b4ab?f=json)

### 1. Source and publisher

| What is recorded | Support |
|---|---|
| Data set name on the landing page: "Bulk health inspection data" | [L] page heading: "Bulk health inspection data" |
| Data set name on the open data portal: "Food Inspections" (service name `Food_Inspections`, summary "Minneapolis Food Inspections") | [O] fields `name`, `title`, `snippet` |
| Collected by the Minneapolis Health Department | [D] p. 2: "inspections at currently active food businesses inspected by the Minneapolis Health Department" |
| Published by Environmental Health, Minneapolis Health Department | [L] "Contact us" block: "Environmental Health / Minneapolis Health Department"; [D] letterhead: "Minneapolis Health Department / Environmental Health" |
| Hosted on the City's open data portal, owner account City of Minneapolis, source listed as "MapIT Minneapolis" | [O] fields `owner`: "City_of_Minneapolis"; `source`: "MapIT Minneapolis" |

### 2. Address and date

See **Sources** and **Files in `data/raw/`** above (written by the script): exact page and file addresses, and the download date and time of each file.

### 3. Version

| What is recorded | Support |
|---|---|
| Data last updated by the publisher: 2026-11-27 08:05 UTC (2026-11-27 02:05 CST), before our download on 2026-12-02 | [O] `modified` = 1795766701675, which the record says comes from `layer.editingInfo.lastEditDate` |
| Refresh schedule: weekly | [O] description: "The data set is refreshed on a weekly basis on Fridays at 2:45 AM." |
| Record count the publisher reported at download: 50,122 | [O] `recordCount`: 50122 (also in **Shape of the data file** above) |
| Data dictionary version: September 2024 | [D] footer, both pages: "Last updated September 2024" |
| Landing page version: February 6, 2025 | [L] "Last updated on February 6, 2025" |

### 4. License and citation

| What is recorded | Support |
|---|---|
| License: Creative Commons CC0 1.0 (public domain dedication) | [O] `structuredLicense`: "Public Domain Dedication", type "CC0-1.0", https://creativecommons.org/publicdomain/zero/1.0 |
| Terms of use, quoted | [O] `licenseInfo`, "Access and Use Constraints": "To the extent possible under law, City of Minneapolis has waived all copyright and related or neighboring rights to Open Data." |
| Disclaimer, quoted | [O] `licenseInfo`: "The City of Minneapolis does not warrant or guarantee that the Geographic Information Systems (GIS) data or maps are complete, current, or accurate." |
| Citation the publisher asks for | **UNVERIFIED**: no requested citation found on [L], [D], [H], [P] or [O]. The portal's footer links only to the CC0 license and [P]; its "Terms of Use" menu item has no address. |

**Suggested citation.** The publisher gives no preferred form (see UNVERIFIED above). The draft below uses only facts recorded in this file. It is not the publisher's wording.

> Minneapolis Health Department, Environmental Health. *Food Inspections* (Bulk health inspection data) [data set]. City of Minneapolis open data portal. Last updated November 27, 2026. https://opendata.minneapolismn.gov/datasets/food-inspections. Downloaded December 2, 2026. License: CC0 1.0.

### 5. How obtained

| What is recorded | Support |
|---|---|
| Scripted download of `Food_Inspections.csv` and `Bulk-data-field-descriptions.pdf` by `scripts/01_download_data.R`; no click-through or sign-in | The script's addresses are the file links reached from [L] ("Download bulk data" and "Bulk data field descriptions") |
| `Food_Inspections_2026-12-01_desktop.csv` placed by hand | See **Manual steps** above. How the analyst originally downloaded it is **UNVERIFIED**. |
| The downloadable file can lag the portal | [O] description: "Sometimes the downloadable file does not reflect the updates to the data in the portal." |

### 6. File facts

See **Files in `data/raw/`**, **Shape of the data file** and **Files placed in `data/raw/` by hand** above: file name, size, SHA-256 checksum, rows (50,122) and columns (38), written by the script.

### 7. What it covers

| What is recorded | Support |
|---|---|
| What one row is | **UNVERIFIED**: the publisher does not state it. The nearest pointer is [D] `ViolationIDNumber`: "Unique identification number for the instance of the individual violation". The script's checks (see **Row structure of the data file** above) do not settle it: 41,992 rows carry a violation ID but only 39,599 distinct IDs; 8,130 rows carry `ViolationIDNumber` = -1, spread over 7,683 inspections, 5,884 of which also have rows with other violation IDs; 2,817 rows exactly repeat another row. The meaning of -1 is UNDOCUMENTED. (CLAUDE.md records the analyst's approved reading: one row per violation.) |
| Period: the current year and the 3 previous years | [D] p. 2: "Routine and follow-up inspections are included for the current year and 3 previous years." |
| Place: Minneapolis | [D] p. 2: "food businesses inspected by the Minneapolis Health Department" |
| Population: currently active food businesses; routine and follow-up inspections | [D] p. 2: "inspections at currently active food businesses"; "Routine and follow-up inspections are included" |
| Facility types included | [D] `FacilityCategory`: "Restaurant" includes bars, coffee shops and prepared-food departments; "Grocery" and "Institution" are also defined |
| Records come from on-site inspections by Health Department inspectors | [H]: "Health inspection reports describe what the health inspector saw at an inspection." |
| Inspections are unannounced | [H]: "Health inspections are unannounced." |
| What inspectors check | [H]: "Health Inspectors check how food is received, stored, prepared and cooked." |
| How violations and scores are assigned | [H]: "Any practices that do not meet Minnesota Food Code or Minneapolis food ordinances are reported as violations." and "Violation points are subtracted from 100 to determine the final score for a business." |
| When routine and follow-up inspections happen | [H]: "Businesses have a routine inspection every 12, 18 or 24 months." and "A follow-up inspection is done if a business scored 91 points or lower on their most recent inspection." |

### 8. Known limits

| What is recorded | Support |
|---|---|
| Businesses that are no longer active are not included | [D] p. 2: "contains data for inspections at currently active food businesses" |
| Only routine and follow-up inspections; other inspection types are not stated as included | [D] p. 2: "Routine and follow-up inspections are included" |
| The scoring method changed over time; scores are recalculated with the current method | [D] `InspectionScore`: "Over the date range contained in this data set, the method for calculating "Inspection Score" has changed." |
| Risk level reflects food preparation, not past inspection results | [D] `RiskLevel`: "is not determined through previous performance on inspections" |
| The download can lag the portal by up to about 30 minutes after a refresh | [O] description: "After a delay (duration has been variable; up to 30 minutes), the file will be updated on the server" |
| No guarantee of completeness, currency or accuracy | [O] `licenseInfo` disclaimer (quoted in section 4) |
| Columns `X` and `Y` are in the file but not in the dictionary | Comparison of the file's 38 column names with [D]'s 36 field names. The meaning of `X` and `Y` is UNDOCUMENTED. |
| The dictionary spells `DateofInspection`; the file's column is `DateOfInspection` (capital O) | Same comparison: [D] p. 1 field list vs. the file's header row |
| The dictionary describes `Latitude` as "X coordinate of the parcel" and `Longitude` as "Y coordinate of the parcel" | [D] p. 2, quoted as written |
| Breweries, nursing homes and care centers, and hospitals are not included | [H]: "These businesses are inspected by state agencies. They are not inspected by the Minneapolis Health Department." |
| The most recent inspections may not appear yet | [H]: "Health inspection reports are posted within seven business days of the inspection." |
| Follow-ups above a score of 91 are at the inspector's discretion | [H]: "health inspectors have the discretion to do a follow-up inspection on significant issues." |
| The City's portal-wide disclaimer also applies | [P] section V: "The City does not warrant or guarantee the completeness, accuracy, content or fitness for any particular purpose" |
| Other gaps or definition changes | None stated beyond the items above on [L], [D], [H], [P] or [O] (all read on 2026-12-02) |
