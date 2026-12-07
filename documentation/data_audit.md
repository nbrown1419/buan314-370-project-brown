# Data Audit (raw data before cleaning)

_Written by `scripts/02_audit_raw_data.R` on 2026-12-06 18:56:09 CST. Report only: nothing was fixed, dropped or saved. Rerun the script rather than editing by hand._

File: `data/raw/Food_Inspections.csv`, 50,122 rows, 38 columns. Intended unit: one routine inspection of one Minneapolis restaurant (`FacilityCategory` = "RESTAURANT", `InspectionType` = "Routine"), identified by `InspectionIDNumber`: 4,664 such inspections on 30,109 rows.

`file_row` in the examples is the line number when the CSV is opened in a spreadsheet (line 1 is the header). `InspectorComments` is never shown.

## 1. Every column: type, missing values, distinct values

Type is what R guesses when reading the file with default settings. All summaries in sections 1 to 3 count raw rows, so an inspection with many violation rows counts many times.

| Column | Type as read | Missing | Share missing | Distinct values (not counting missing) |
|---|---|---|---|---|
| `X` | number | 0 | 0.0% | 1,776 |
| `Y` | number | 0 | 0.0% | 1,777 |
| `OBJECTID` | number | 0 | 0.0% | 50,122 |
| `HealthFacilityIDNumber` | text | 0 | 0.0% | 2,939 |
| `FacilityCategory` | text | 4 | <0.1% | 15 |
| `BusinessName` | text | 0 | 0.0% | 2,540 |
| `RiskLevel` | number | 0 | 0.0% | 3 |
| `FullAddress` | text | 24 | <0.1% | 2,233 |
| `AddrNum` | number | 24 | <0.1% | 1,213 |
| `AddrNumSuffix` | text | 50,034 | 99.8% | 1 |
| `StreetName` | text | 24 | <0.1% | 196 |
| `StreetType` | text | 1,688 | 3.4% | 10 |
| `PostDir` | text | 13,694 | 27.3% | 6 |
| `Unit` | text | 43,616 | 87.0% | 172 |
| `City` | text | 24 | <0.1% | 1 |
| `State` | text | 24 | <0.1% | 1 |
| `County` | text | 24 | <0.1% | 1 |
| `ZipCode` | number | 73 | 0.1% | 24 |
| `InspectionType` | text | 0 | 0.0% | 3 |
| `InspectionResult` | text | 0 | 0.0% | 1 |
| `DateOfInspection` | text | 0 | 0.0% | 8,977 |
| `InspectionIDNumber` | number | 0 | 0.0% | 10,453 |
| `FoodCodeText` | text | 8,130 | 16.2% | 413 |
| `InspectorComments` | text | 8,690 | 17.3% | 35,564 |
| `ViolationPriority` | text | 8,130 | 16.2% | 3 |
| `FoodCodeItem` | text | 8,130 | 16.2% | 404 |
| `YearOfInspection` | number | 0 | 0.0% | 4 |
| `ViolationStatus` | text | 8,130 | 16.2% | 2 |
| `ViolationPoints` | number | 0 | 0.0% | 3 |
| `InspectionScore` | number | 0 | 0.0% | 28 |
| `ViolationIDNumber` | number | 0 | 0.0% | 39,600 |
| `APN` | text | 377 | 0.8% | 1,783 |
| `Ward` | number | 754 | 1.5% | 13 |
| `Neighborhood` | text | 754 | 1.5% | 87 |
| `Latitude` | number | 0 | 0.0% | 1,510 |
| `Longitude` | number | 0 | 0.0% | 1,468 |
| `X_WebMercator` | number | 0 | 0.0% | 1,777 |
| `Y_WebMercator` | number | 0 | 0.0% | 1,778 |

## 2. Numeric columns

| Column | Minimum | Median | Mean | Maximum | Rows with a value |
|---|---|---|---|---|---|
| `X` | -10389318.18 | -10382616.29 | -10244269.20 | 0 | 50,122 |
| `Y` | 0 | 5616681.687 | 5541408.04 | 5629310.541 | 50,122 |
| `OBJECTID` | 1 | 25061.5 | 25061.50 | 50122 | 50,122 |
| `RiskLevel` | 1 | 1 | 1.30 | 3 | 50,122 |
| `AddrNum` | 1 | 1301 | 1728.67 | 6042 | 50,098 |
| `ZipCode` | 55401 | 55408 | 55410.23 | 55487 | 50,049 |
| `InspectionIDNumber` | 274089 | 3970745 | 3969310.88 | 4095995 | 50,122 |
| `YearOfInspection` | 2023 | 2025 | 2024.53 | 2026 | 50,122 |
| `ViolationPoints` | 0 | 0 | 1.03 | 4 | 50,122 |
| `InspectionScore` | 32 | 94 | 91.27 | 100 | 50,122 |
| `ViolationIDNumber` | -1 | 880928 | 747090.52 | 956693 | 50,122 |
| `Ward` | 1 | 7 | 6.63 | 13 | 49,368 |
| `Latitude` | 0 | 44.96925 | 44.37 | 45.04946 | 50,122 |
| `Longitude` | -93.32883 | -93.26863 | -92.03 | 0 | 50,122 |
| `X_WebMercator` | -10389318.18 | -10382616.29 | -10244269.20 | 0 | 50,122 |
| `Y_WebMercator` | 0 | 5616681.687 | 5541408.04 | 5629310.541 | 50,122 |

## 3. Text (categorical) columns: five most common values

| Column | Most common values (count) |
|---|---|
| `HealthFacilityIDNumber` | LIC396346 (248); LIC34502 (215); LIC47816 (188); LIC386504 (182); LIC392811 (172) |
| `FacilityCategory` | RESTAURANT (37,709); INSTITUTION (5,251); GROCERY (2,483); BOARD AND LODGING (1,403); MEAT MARKET (1,343) |
| `BusinessName` | THE KITCHEN BY BAKED BRAND (248); GOOD DEAL ORIENTAL FOODS (218); NORMANDY KITCHEN (215); BLOOMINGTON MARKET LLC (201); D'AMICO CATERING AT THE ATRIUM (188) |
| `FullAddress` | 2910 PILLSBURY AVE (350); 200 LAKE ST W (275); 1515 LAKE ST E (256); 920 LAKE ST E #151 (248); 1800 LOWRY AVE N (218) |
| `AddrNumSuffix` | (blank) (50,034); 1/2 (88) |
| `StreetName` | LAKE (6,068); NICOLLET (3,201); HENNEPIN (2,693); WASHINGTON (2,218); LYNDALE (1,753) |
| `StreetType` | AVE (30,709); ST (16,314); (blank) (1,688); BLVD (680); PKWY (312) |
| `PostDir` | (blank) (13,694); S (12,021); E (7,626); N (5,848); SE (4,475) |
| `Unit` | (blank) (43,616); 100 (354); 151 (248); 150 (241); 101 (229) |
| `City` | Minneapolis (50,098); (blank) (24) |
| `State` | MN (50,098); (blank) (24) |
| `County` | Hennepin (50,098); (blank) (24) |
| `InspectionType` | Routine (41,557); Follow-Up (8,242); VerRec (323) |
| `InspectionResult` | Complete (50,122) |
| `DateOfInspection` | 2025/02/07 11:30:00+00 (78); 2026/06/24 13:30:00+00 (76); 2025/05/18 13:30:00+00 (72); 2024/02/07 14:00:00+00 (56); 2025/10/28 12:00:00+00 (56) |
| `FoodCodeText` | (blank) (8,130); The business must employ at least one v… (2,238); All equipment and components must be in… (2,011); Keep all cold TCS foods at 41 degrees F… (1,867); Clean all physical facilities (floors, … (1,290) |
| `InspectorComments` | _Not shown: free text containing staff names and contact details._ |
| `ViolationPriority` | Priority3 (23,765); Priority2 (10,669); (blank) (8,130); Priority1 (7,558) |
| `FoodCodeItem` | (blank) (8,130); MN Rule 4626.0033A (2,238); MN Rule 4626.0735AB (2,011); MN Rule 4626.0395A2 (1,867); MN Rule 4626.1520A (1,290) |
| `ViolationStatus` | Observed (37,265); (blank) (8,130); Corrected on-site (4,727) |
| `APN` | 3502924349000 (1,492); 3402924340303 (590); 3402924340304 (400); (blank) (377); 2702924119001 (346) |
| `Neighborhood` | Downtown West (6,450); Whittier (3,172); Midtown Phillips (2,179); Marcy Holmes (2,133); North Loop (1,794) |

## 4. Problems found

### 4.1 Rows that exactly repeat an earlier row (every column except `OBJECTID`)

**Count:** 2,817 rows (5.6% of all rows); 1,939 rows within routine restaurant inspections

Each example repeats the row named in `same_as_OBJECTID` in every column except `OBJECTID`.

Examples:

| file_row | OBJECTID | same_as_OBJECTID | InspectionIDNumber | ViolationIDNumber | FoodCodeItem |
|---|---|---|---|---|---|
| 27344 | 27343 | 15443 | 3911869 | -1 | (blank) |
| 27345 | 27344 | 16946 | 3913798 | 883765 | MCO 188.390 |
| 27346 | 27345 | 16947 | 3913798 | 883766 | MN Rule 4626.1457 |

### 4.2 `InspectionIDNumber` repeated across rows (the unit is one inspection)

**Count:** 4,170 of 4,664 routine restaurant inspections span more than one row (29,615 rows in total; at most 76 rows for one inspection)

The raw file has roughly one row per violation, so one inspection appears on several rows. The approved roll-up by `InspectionIDNumber` handles this.

Examples:

| file_row | OBJECTID | InspectionIDNumber | ViolationIDNumber | ViolationPriority | InspectionScore |
|---|---|---|---|---|---|
| 7606 | 7605 | 274089 | 692310 | Priority3 | 98 |
| 7607 | 7606 | 274089 | 692311 | Priority3 | 98 |
| 7608 | 7607 | 274089 | 857256 | Priority3 | 98 |

### 4.3 `ViolationIDNumber` repeated on rows that are not exact duplicates

**Count:** 19 violation IDs appear on 38 rows after exact duplicates are set aside

The dictionary calls this "Unique identification number for the instance of the individual violation". Examples share one ID; compare the other columns.

Examples:

| file_row | OBJECTID | ViolationIDNumber | InspectionIDNumber | FoodCodeItem | ViolationStatus | ViolationPoints |
|---|---|---|---|---|---|---|
| 50066 | 50065 | 833069 | 3888207 | MN Rule 4626.0915A | Observed | 0 |
| 50067 | 50066 | 833069 | 3888207 | MN Rule 4626.0915A | Observed | 0 |
| 50068 | 50067 | 833070 | 3888207 | MN Rule 4626.0900 | Observed | 4 |

### 4.4 Inspections that have both a `ViolationIDNumber` = -1 row and real violation rows

**Count:** 5,884 inspections (34,093 rows)

The meaning of -1 is not stated in the data dictionary.

Examples:

| file_row | OBJECTID | InspectionIDNumber | ViolationIDNumber | ViolationPriority | InspectionScore |
|---|---|---|---|---|---|
| 15350 | 15349 | 313796 | -1 | (blank) | 96 |
| 15351 | 15350 | 313796 | 878571 | Priority3 | 96 |
| 15352 | 15351 | 313796 | 878573 | Priority3 | 96 |

### 4.5 Same restaurant with more than one routine inspection ID on the same date

**Count:** 8 facility-dates (16 inspection IDs)

Possible double entry of one visit. One example row per inspection ID.

Examples:

| file_row | OBJECTID | HealthFacilityIDNumber | BusinessName | DateOfInspection | InspectionIDNumber | InspectionScore |
|---|---|---|---|---|---|---|
| 29886 | 29885 | LIC28163 | CARIBOU COFFEE #178 | 2025/06/17 14:30:00+00 | 3946556 | 98 |
| 29988 | 29987 | LIC28163 | CARIBOU COFFEE #178 | 2025/06/17 14:30:00+00 | 3946557 | 98 |
| 11793 | 11792 | LIC35622 | CHIPOTLE MEXICAN GRILL #1571 | 2024/02/08 14:45:00+00 | 3938567 | 98 |

### 4.6 Coordinates equal to 0 (not a location in Minneapolis)

**Count:** 667 rows (181 inspections; 92 routine restaurant inspections)

`Latitude`, `Longitude`, `X`, `Y`, `X_WebMercator` and `Y_WebMercator` are all 0 on these rows.

Examples:

| file_row | OBJECTID | BusinessName | FullAddress | Latitude | Longitude | X | Y |
|---|---|---|---|---|---|---|---|
| 56 | 55 | GRAY FOX | 801 MARQUETTE AVE #TCF ATRIUM | 0 | 0 | 0 | 0 |
| 57 | 56 | GRAY FOX | 801 MARQUETTE AVE #TCF ATRIUM | 0 | 0 | 0 | 0 |
| 358 | 357 | MILL CITY MUSEUM | 704 2ND ST S | 0 | 0 | 0 | 0 |

### 4.7 `InspectionScore` differs from 100 minus the sum of `ViolationPoints`

**Count:** 60 of 10,453 inspections

The dictionary defines the score as "100 minus the sum of "Violation Points" for each inspection". Points summed once per distinct violation ID, after exact duplicates are set aside.

Examples:

| file_row | OBJECTID | InspectionIDNumber | InspectionScore | sum_points | expected |
|---|---|---|---|---|---|
| 6312 | 6311 | 3872393 | 96 | 2 | 98 |
| 50066 | 50065 | 3888207 | 84 | 8 | 92 |
| 50094 | 50093 | 3900663 | 96 | 2 | 98 |

### 4.8 `InspectionIDNumber` far below the others (under 1,000,000, while the median is about 3,970,000)

**Count:** 113 rows (36 inspections; 11 routine restaurant inspections)

Not necessarily wrong; the dictionary does not say how inspection IDs are assigned.

Examples:

| file_row | OBJECTID | InspectionIDNumber | DateOfInspection | BusinessName | InspectionScore |
|---|---|---|---|---|---|
| 985 | 984 | 378005 | 2023/02/17 10:50:00+00 | TUTTI FOODS | 96 |
| 1121 | 1120 | 931600 | 2023/02/21 13:50:00+00 | FRANKLIN NICOLLET LIQUOR STORE | 100 |
| 1122 | 1121 | 931600 | 2023/02/21 13:50:00+00 | FRANKLIN NICOLLET LIQUOR STORE | 100 |

### 4.9 Missing `Neighborhood` or `Ward`

**Count:** 754 rows (94 routine restaurant inspections)

S1 and S2 group by neighborhood and ward.

Examples:

| file_row | OBJECTID | BusinessName | FullAddress | Ward | Neighborhood | Latitude |
|---|---|---|---|---|---|---|
| 56 | 55 | GRAY FOX | 801 MARQUETTE AVE #TCF ATRIUM | (blank) | (blank) | 0 |
| 57 | 56 | GRAY FOX | 801 MARQUETTE AVE #TCF ATRIUM | (blank) | (blank) | 0 |
| 358 | 357 | MILL CITY MUSEUM | 704 2ND ST S | (blank) | (blank) | 0 |

### 4.10 Missing address (`FullAddress`, `City`, `State`, `County` blank)

**Count:** 24 rows

Examples:

| file_row | OBJECTID | BusinessName | FacilityCategory | FullAddress | City | ZipCode |
|---|---|---|---|---|---|---|
| 2676 | 2675 | BT ICE CREAM | LIMITED MOBILE | (blank) | (blank) | (blank) |
| 2677 | 2676 | KEBENAS ICE CREAM | LIMITED MOBILE | (blank) | (blank) | (blank) |
| 2849 | 2848 | COOL ICE CREAM | LIMITED MOBILE | (blank) | (blank) | (blank) |

### 4.11 Missing `FacilityCategory`

**Count:** 4 rows (2 inspections)

These rows cannot be assigned to the restaurant unit or excluded from it.

Examples:

| file_row | OBJECTID | BusinessName | FacilityCategory | InspectionType |
|---|---|---|---|---|
| 29436 | 29435 | MINNEAPOLIS PARK & RECREATION BOARD | (blank) | Routine |
| 38125 | 38124 | EL TIGRE RESTAURANT LLC | (blank) | Routine |
| 38126 | 38125 | EL TIGRE RESTAURANT LLC | (blank) | Routine |

### 4.12 Columns stored as the wrong type

**Count:** 7 columns

`DateOfInspection` (read as text): Date and time kept as text (format "2023/01/06 14:30:00+00"); not usable as a date until converted. `ZipCode` (read as number): Postal code read as a number; it is a label, not a quantity. `Ward` (read as number): Ward number read as a number; it is a label for one of 13 wards. `RiskLevel` (read as number): Read as a number; the dictionary describes it as a category (1, 2, 3) based on food preparation. `InspectionIDNumber` (read as number): Identifier read as a number. `ViolationIDNumber` (read as number): Identifier read as a number; uses -1 as a code. `OBJECTID` (read as number): Identifier read as a number. `APN` (read as text): Read as text, which is right: 8,417 rows start with 0 and would lose it as a number.

Examples:

| file_row | OBJECTID | DateOfInspection | ZipCode | Ward | RiskLevel | APN |
|---|---|---|---|---|---|---|
| 2 | 1 | 2023/01/06 14:30:00+00 | 55414 | 2 | 1 | 2502924110010 |
| 3 | 2 | 2023/01/06 14:30:00+00 | 55414 | 2 | 1 | 2502924110010 |
| 4 | 3 | 2023/01/05 16:20:00+00 | 55414 | 2 | 1 | 3002923240059 |

### 4.13 Columns and values the data dictionary does not explain

**Count:** 3 columns not in the dictionary (`X`, `Y`, `DateOfInspection`); plus undefined values below

`DateOfInspection` is spelled `DateofInspection` in the dictionary. `X` and `Y` are not defined (their values match `X_WebMercator` and `Y_WebMercator` on 49,903 of 50,122 rows). `InspectionType` values: Follow-Up, Routine, VerRec; the dictionary defines only "Routine" and "Follow-Up" ("VerRec": 323 rows, UNDOCUMENTED). `FacilityCategory` values: 15 in the file; the dictionary describes only Restaurant, Grocery and Institution. `ViolationStatus` values (Corrected on-site, Observed) are not listed. `ViolationIDNumber` = -1 (8,130 rows) is not explained. `InspectionResult` has one value only (Complete).

Examples:

| file_row | OBJECTID | InspectionType | FacilityCategory | ViolationIDNumber | X | X_WebMercator |
|---|---|---|---|---|---|---|
| 24564 | 24563 | VerRec | RESTAURANT | -1 | -10378842.5496 | -10378842.5496 |
| 24565 | 24564 | VerRec | RESTAURANT | 849901 | -10378842.5496 | -10378842.5496 |
| 24566 | 24565 | VerRec | RESTAURANT | 849902 | -10378842.5496 | -10378842.5496 |

## 5. Checks that found nothing

- `OBJECTID` repeated: 0 rows. `OBJECTID` is unique in every row.
- `ViolationPoints` different from the city's points for that priority (Priority 1 = 4, Priority 2 = 2, Priority 3 = 0): 0 rows. Rule from the Health Inspection Report page; the dictionary says points depend on priority *and* status, so some differences may be by design. Counts by priority, status and points: Priority1 / Corrected on-site / 4 pts: 1,753; Priority1 / Observed / 4 pts: 5,805; Priority2 / Corrected on-site / 2 pts: 1,689; Priority2 / Observed / 2 pts: 8,980; Priority3 / Corrected on-site / 0 pts: 1,285; Priority3 / Observed / 0 pts: 22,480.
- `ZipCode` not starting with 554 (the Minneapolis range): 0 rows; values: none.
- `Ward` outside 1–13: 0 rows. Minneapolis has wards 1 to 13.
- `InspectionScore` outside 0–100: 0 rows.
- `RiskLevel` other than 1, 2 or 3: 0 rows.
- Category values spelled more than one way (same letters and digits once case, spaces and punctuation are ignored): 0 groups; none. Columns checked: `FacilityCategory`, `InspectionType`, `InspectionResult`, `ViolationPriority`, `ViolationStatus`, `StreetType`, `PostDir`, `City`, `State`, `County`, `Neighborhood`, `StreetName` .
- Same restaurant (`HealthFacilityIDNumber`) recorded under more than one `BusinessName`: 0 restaurants. Could be a respelling or a change of business at the same facility; the data do not say which.
- `DateOfInspection` outside the stated period (2023-01-01 to 2026-12-06: "the current year and 3 previous years"): 0 rows; earliest 2023-01-03 04:00, latest 2026-11-20 09:00 (Central time); 0 rows could not be read as a date.
- `YearOfInspection` differs from the year in `DateOfInspection`: 0 rows using the date as stored (UTC); 0 rows after converting to Minneapolis time.
- `DateOfInspection` stored in UTC ("+00"): rows whose calendar date changes when converted to Minneapolis time: 0 rows (0 routine restaurant inspections) fall on the previous day in Minneapolis time. Matters for month and week in S2 and S3.

