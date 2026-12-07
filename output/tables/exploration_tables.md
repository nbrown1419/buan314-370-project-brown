# Exploration tables

_Written by `scripts/06_explore.R`. Numbers only. The same tables are saved as CSV files in this folder. Rerun the script rather than editing by hand._

## Q1  How are routine inspection scores distributed?

File: `output/tables/q01_score_distribution.csv`. 1 rows; 0 flagged as fewer than 30 rows.

| Inspections (n) | Inspection score - mean | Inspection score - median | Inspection score - first quartile | Inspection score - third quartile | Inspection score - minimum | Inspection score - maximum | Inspections scoring 100 (n) | Inspections scoring 100 (%) | Fewer than 30 rows |
|---|---|---|---|---|---|---|---|---|---|
| 4663 | 93.08 | 94 | 90 | 98 | 32 | 100 | 992 | 21.3 |  |

## Q2  Inspections and restaurants per neighborhood

File: `output/tables/q02_inspections_per_neighborhood.csv`. 85 rows; 37 flagged as fewer than 30 rows.

| Neighborhood where the restaurant is located | Inspections (n) | All inspections (n) | Share of all inspections (%) | Restaurant (facility) ID - distinct restaurants (n) | Fewer than 30 rows |
|---|---|---|---|---|---|
| Downtown West | 748 | 4663 | 16 | 239 |  |
| Whittier | 318 | 4663 | 6.8 | 124 |  |
| North Loop | 222 | 4663 | 4.8 | 74 |  |
| Marcy Holmes | 179 | 4663 | 3.8 | 60 |  |
| Prospect Park - East River Road | 136 | 4663 | 2.9 | 49 |  |
| Nicollet Island - East Bank | 132 | 4663 | 2.8 | 42 |  |
| Lowry Hill East | 129 | 4663 | 2.8 | 49 |  |
| Cedar Riverside | 122 | 4663 | 2.6 | 40 |  |
| Powderhorn Park | 106 | 4663 | 2.3 | 31 |  |
| Loring Park | 94 | 4663 | 2 | 28 |  |
| Midtown Phillips | 94 | 4663 | 2 | 33 |  |
| (no neighborhood) | 93 | 4663 | 2 | 30 |  |
| East Isles | 84 | 4663 | 1.8 | 26 |  |
| Lyndale | 83 | 4663 | 1.8 | 26 |  |
| Downtown East | 82 | 4663 | 1.8 | 26 |  |
| Central | 80 | 4663 | 1.7 | 27 |  |
| King Field | 74 | 4663 | 1.6 | 26 |  |
| Linden Hills | 70 | 4663 | 1.5 | 21 |  |
| Ventura Village | 69 | 4663 | 1.5 | 23 |  |
| Longfellow | 68 | 4663 | 1.5 | 21 |  |
| Seward | 66 | 4663 | 1.4 | 24 |  |
| Hawthorne | 60 | 4663 | 1.3 | 21 |  |
| Sheridan | 58 | 4663 | 1.2 | 19 |  |
| Standish | 56 | 4663 | 1.2 | 16 |  |
| Hiawatha | 55 | 4663 | 1.2 | 16 |  |
| Tangletown | 55 | 4663 | 1.2 | 19 |  |
| University of Minnesota | 55 | 4663 | 1.2 | 20 |  |
| Holland | 54 | 4663 | 1.2 | 17 |  |
| Near - North | 47 | 4663 | 1 | 16 |  |
| Fulton | 46 | 4663 | 1 | 15 |  |
| South Uptown | 44 | 4663 | 0.9 | 17 |  |
| East Phillips | 43 | 4663 | 0.9 | 14 |  |
| Phillips West | 42 | 4663 | 0.9 | 14 |  |
| Audubon Park | 41 | 4663 | 0.9 | 13 |  |
| Windom Park | 40 | 4663 | 0.9 | 12 |  |
| Logan Park | 39 | 4663 | 0.8 | 12 |  |
| Elliot Park | 38 | 4663 | 0.8 | 14 |  |
| Steven's Square - Loring Heights | 38 | 4663 | 0.8 | 13 |  |
| Cedar - Isles - Dean | 37 | 4663 | 0.8 | 13 |  |
| Howe | 37 | 4663 | 0.8 | 12 |  |
| Northeast Park | 36 | 4663 | 0.8 | 13 |  |
| Windom | 36 | 4663 | 0.8 | 11 |  |
| Cooper | 35 | 4663 | 0.8 | 12 |  |
| Como | 34 | 4663 | 0.7 | 10 |  |
| Minnehaha | 33 | 4663 | 0.7 | 9 |  |
| Mid - City Industrial | 32 | 4663 | 0.7 | 10 |  |
| West Maka Ska | 32 | 4663 | 0.7 | 10 |  |
| Webber - Camden | 30 | 4663 | 0.6 | 10 |  |
| Ericsson | 28 | 4663 | 0.6 | 9 | yes |
| Armatage | 24 | 4663 | 0.5 | 8 | yes |
| St. Anthony West | 23 | 4663 | 0.5 | 7 | yes |
| Diamond Lake | 22 | 4663 | 0.5 | 6 | yes |
| Northrop | 21 | 4663 | 0.5 | 9 | yes |
| Field | 20 | 4663 | 0.4 | 6 | yes |
| Jordan | 20 | 4663 | 0.4 | 9 | yes |
| Corcoran | 19 | 4663 | 0.4 | 6 | yes |
| Lynnhurst | 19 | 4663 | 0.4 | 7 | yes |
| East Bde Maka Ska | 18 | 4663 | 0.4 | 9 | yes |
| Hale | 16 | 4663 | 0.3 | 4 | yes |
| Harrison | 16 | 4663 | 0.3 | 7 | yes |
| St. Anthony East | 16 | 4663 | 0.3 | 4 | yes |
| East Harriet | 15 | 4663 | 0.3 | 5 | yes |
| Keewaydin | 15 | 4663 | 0.3 | 4 | yes |
| Bottineau | 13 | 4663 | 0.3 | 4 | yes |
| Lowry Hill | 13 | 4663 | 0.3 | 4 | yes |
| Lind - Bohanon | 12 | 4663 | 0.3 | 4 | yes |
| McKinley | 12 | 4663 | 0.3 | 5 | yes |
| Willard - Hay | 12 | 4663 | 0.3 | 6 | yes |
| Bryn - Mawr | 11 | 4663 | 0.2 | 3 | yes |
| Victory | 10 | 4663 | 0.2 | 3 | yes |
| Wenonah | 10 | 4663 | 0.2 | 4 | yes |
| Cleveland | 9 | 4663 | 0.2 | 3 | yes |
| Marshall Terrace | 9 | 4663 | 0.2 | 3 | yes |
| Folwell | 8 | 4663 | 0.2 | 3 | yes |
| Morris Park | 8 | 4663 | 0.2 | 2 | yes |
| Waite Park | 8 | 4663 | 0.2 | 2 | yes |
| Beltrami | 6 | 4663 | 0.1 | 2 | yes |
| Sumner - Glenwood | 6 | 4663 | 0.1 | 2 | yes |
| Camden Industrial | 5 | 4663 | 0.1 | 2 | yes |
| Columbia Park | 4 | 4663 | 0.1 | 1 | yes |
| Kenwood | 4 | 4663 | 0.1 | 1 | yes |
| Page | 4 | 4663 | 0.1 | 1 | yes |
| Kenny | 3 | 4663 | 0.1 | 1 | yes |
| Bancroft | 1 | 4663 | 0 | 1 | yes |
| Shingle Creek | 1 | 4663 | 0 | 1 | yes |

## Q3a  Inspections with and without a Priority 1 violation

File: `output/tables/q03a_priority1_result.csv`. 2 rows; 0 flagged as fewer than 30 rows.

| pass_no_p1 (no label yet) | Inspections (n) | All inspections (n) | Share of all inspections (%) | Fewer than 30 rows |
|---|---|---|---|---|
| 0 = at least one Priority 1 violation | 2751 | 4663 | 59 |  |
| 1 = no Priority 1 violation | 1912 | 4663 | 41 |  |

## Q3b  Inspections by number of Priority 1 violations

File: `output/tables/q03b_priority1_count.csv`. 9 rows; 3 flagged as fewer than 30 rows.

| n_priority1 (no label yet) | Inspections (n) | All inspections (n) | Share of all inspections (%) | Fewer than 30 rows |
|---|---|---|---|---|
| 0 | 1912 | 4663 | 41 |  |
| 1 | 1563 | 4663 | 33.5 |  |
| 2 | 725 | 4663 | 15.5 |  |
| 3 | 272 | 4663 | 5.8 |  |
| 4 | 112 | 4663 | 2.4 |  |
| 5 | 52 | 4663 | 1.1 |  |
| 6 | 20 | 4663 | 0.4 | yes |
| 7 | 6 | 4663 | 0.1 | yes |
| 8 | 1 | 4663 | 0 | yes |

## Q4  Inspections by facility risk level

File: `output/tables/q04_risk_level.csv`. 3 rows; 0 flagged as fewer than 30 rows.

| Facility risk level | Inspections (n) | All inspections (n) | Share of all inspections (%) | Fewer than 30 rows |
|---|---|---|---|---|
| 1 | 3848 | 4663 | 82.5 |  |
| 2 | 707 | 4663 | 15.2 |  |
| 3 | 108 | 4663 | 2.3 |  |

## Q5  Inspection scores by neighborhood

File: `output/tables/q05_score_by_neighborhood.csv`. 85 rows; 37 flagged as fewer than 30 rows.

| Rank (by median, then mean) | Neighborhood where the restaurant is located | Inspections (n) | Inspection score - median | Inspection score - mean | Inspection score - first quartile | Inspection score - third quartile | Inspection score - interquartile range | Fewer than 30 rows |
|---|---|---|---|---|---|---|---|---|
| 1 | Shingle Creek | 1 | 100 | 100 | 100 | 100 | 0 | yes |
| 2 | Lowry Hill | 13 | 100 | 98.77 | 98 | 100 | 2 | yes |
| 3 | Waite Park | 8 | 100 | 98 | 96 | 100 | 4 | yes |
| 4 | Marshall Terrace | 9 | 100 | 96.22 | 94 | 100 | 6 | yes |
| 5 | Bancroft | 1 | 98 | 98 | 98 | 98 | 0 | yes |
| 6 | Northeast Park | 36 | 98 | 97.83 | 96 | 100 | 4 |  |
| 7 | Howe | 37 | 98 | 96.86 | 96 | 100 | 4 |  |
| 8 | Corcoran | 19 | 98 | 96.84 | 94 | 100 | 6 | yes |
| 9 | Holland | 54 | 98 | 96.74 | 94 | 100 | 6 |  |
| 10 | Wenonah | 10 | 98 | 96.6 | 94 | 99.5 | 5.5 | yes |
| 11 | Hiawatha | 55 | 98 | 96.58 | 94 | 100 | 6 |  |
| 12 | Longfellow | 68 | 98 | 96.21 | 94 | 100 | 6 |  |
| 13 | Sheridan | 58 | 98 | 96.17 | 94 | 100 | 6 |  |
| 14 | Morris Park | 8 | 98 | 96 | 92 | 100 | 8 | yes |
| 15 | Logan Park | 39 | 98 | 95.9 | 94 | 100 | 6 |  |
| 16 | Cedar - Isles - Dean | 37 | 98 | 95.68 | 94 | 100 | 6 |  |
| 17 | Linden Hills | 70 | 98 | 95.57 | 94 | 100 | 6 |  |
| 18 | Kenny | 3 | 98 | 95.33 | 93 | 99 | 6 | yes |
| 19 | Hale | 16 | 98 | 94.25 | 92 | 100 | 8 | yes |
| 20 | Columbia Park | 4 | 97 | 97 | 94 | 100 | 6 | yes |
| 21 | West Maka Ska | 32 | 97 | 95.69 | 95.5 | 100 | 4.5 |  |
| 22 | Harrison | 16 | 97 | 93.12 | 91.5 | 98.5 | 7 | yes |
| 23 | Standish | 56 | 96 | 96.46 | 94 | 100 | 6 |  |
| 24 | St. Anthony West | 23 | 96 | 96.43 | 94 | 100 | 6 | yes |
| 25 | Cooper | 35 | 96 | 96 | 94 | 100 | 6 |  |
| 26 | Seward | 66 | 96 | 95.64 | 94 | 98 | 4 |  |
| 27 | Audubon Park | 41 | 96 | 95.51 | 94 | 100 | 6 |  |
| 28 | Minnehaha | 33 | 96 | 95.15 | 94 | 100 | 6 |  |
| 29 | Keewaydin | 15 | 96 | 94.93 | 92 | 98 | 6 | yes |
| 30 | Phillips West | 42 | 96 | 94.81 | 92.5 | 99.5 | 7 |  |
| 31 | Windom Park | 40 | 96 | 94.4 | 92 | 98.5 | 6.5 |  |
| 32 | Victory | 10 | 96 | 94.2 | 91.5 | 96 | 4.5 | yes |
| 33 | Northrop | 21 | 96 | 94 | 92 | 98 | 6 | yes |
| 34 | (no neighborhood) | 93 | 96 | 93.85 | 92 | 98 | 6 |  |
| 35 | Diamond Lake | 22 | 96 | 93.64 | 90.5 | 98 | 7.5 | yes |
| 36 | Beltrami | 6 | 96 | 93.33 | 88 | 98 | 10 | yes |
| 37 | Nicollet Island - East Bank | 132 | 96 | 93.23 | 90 | 98 | 8 |  |
| 38 | Hawthorne | 60 | 96 | 92.63 | 89.5 | 98 | 8.5 |  |
| 39 | Tangletown | 55 | 96 | 92.58 | 86 | 98 | 12 |  |
| 40 | St. Anthony East | 16 | 95 | 94.12 | 92 | 98 | 6 | yes |
| 41 | Page | 4 | 95 | 91.5 | 89.5 | 97 | 7.5 | yes |
| 42 | Bottineau | 13 | 94 | 95.38 | 94 | 100 | 6 | yes |
| 43 | Near - North | 47 | 94 | 94.34 | 92 | 99 | 7 |  |
| 44 | Central | 80 | 94 | 94.05 | 92 | 98 | 6 |  |
| 45 | Midtown Phillips | 94 | 94 | 93.6 | 90 | 98 | 8 |  |
| 46 | Downtown West | 748 | 94 | 93.46 | 90 | 98 | 8 |  |
| 47 | North Loop | 222 | 94 | 93.44 | 92 | 96 | 4 |  |
| 48 | Bryn - Mawr | 11 | 94 | 93.27 | 92 | 96 | 4 | yes |
| 49 | East Isles | 84 | 94 | 93.14 | 91.5 | 98 | 6.5 |  |
| 50 | Ericsson | 28 | 94 | 93.07 | 89.5 | 96.5 | 7 | yes |
| 51 | East Phillips | 43 | 94 | 92.88 | 90 | 96 | 6 |  |
| 52 | Marcy Holmes | 179 | 94 | 92.88 | 90 | 98 | 8 |  |
| 53 | Powderhorn Park | 106 | 94 | 92.85 | 90 | 96 | 6 |  |
| 54 | Lowry Hill East | 129 | 94 | 92.68 | 90 | 96 | 6 |  |
| 55 | Whittier | 318 | 94 | 92.52 | 90 | 98 | 8 |  |
| 56 | East Harriet | 15 | 94 | 92.27 | 88 | 96 | 8 | yes |
| 57 | Cedar Riverside | 122 | 94 | 92.2 | 88.5 | 100 | 11.5 |  |
| 58 | South Uptown | 44 | 94 | 92.09 | 92 | 96 | 4 |  |
| 59 | King Field | 74 | 94 | 91.62 | 88 | 98 | 10 |  |
| 60 | Ventura Village | 69 | 94 | 91.19 | 86 | 98 | 12 |  |
| 61 | Armatage | 24 | 94 | 91 | 90 | 96.5 | 6.5 | yes |
| 62 | University of Minnesota | 55 | 94 | 90.91 | 90 | 96 | 6 |  |
| 63 | Loring Park | 94 | 94 | 90.81 | 86 | 98 | 12 |  |
| 64 | Lyndale | 83 | 94 | 90.7 | 87 | 96 | 9 |  |
| 65 | Windom | 36 | 94 | 89.28 | 88 | 96.5 | 8.5 |  |
| 66 | Como | 34 | 93 | 91.88 | 90 | 96 | 6 |  |
| 67 | McKinley | 12 | 93 | 90.83 | 89 | 96 | 7 | yes |
| 68 | Willard - Hay | 12 | 93 | 90.67 | 87.5 | 96 | 8.5 | yes |
| 69 | Mid - City Industrial | 32 | 92 | 92.44 | 88 | 96.5 | 8.5 |  |
| 70 | Sumner - Glenwood | 6 | 92 | 91.33 | 89 | 95 | 6 | yes |
| 71 | Steven's Square - Loring Heights | 38 | 92 | 90.89 | 88 | 95.5 | 7.5 |  |
| 72 | Fulton | 46 | 92 | 90.7 | 88 | 96 | 8 |  |
| 73 | Webber - Camden | 30 | 92 | 90.6 | 88 | 95.5 | 7.5 |  |
| 74 | Downtown East | 82 | 92 | 90.22 | 86 | 95.5 | 9.5 |  |
| 75 | East Bde Maka Ska | 18 | 92 | 90.11 | 86.5 | 94 | 7.5 | yes |
| 76 | Elliot Park | 38 | 92 | 90.11 | 88 | 94 | 6 |  |
| 77 | Prospect Park - East River Road | 136 | 92 | 89.66 | 86 | 96 | 10 |  |
| 78 | Cleveland | 9 | 92 | 86 | 76 | 94 | 18 | yes |
| 79 | Lynnhurst | 19 | 92 | 85.89 | 81 | 95 | 14 | yes |
| 80 | Jordan | 20 | 91 | 86.9 | 76 | 100 | 24 | yes |
| 81 | Field | 20 | 90 | 88.2 | 87.5 | 92.5 | 5 | yes |
| 82 | Kenwood | 4 | 90 | 87 | 80.5 | 96.5 | 16 | yes |
| 83 | Lind - Bohanon | 12 | 85 | 84.5 | 78 | 90.5 | 12.5 | yes |
| 84 | Camden Industrial | 5 | 82 | 79.6 | 80 | 82 | 2 | yes |
| 85 | Folwell | 8 | 75 | 74.75 | 64.5 | 85.5 | 21 | yes |

## Q6  Share of inspections with a Priority 1 violation, by neighborhood

File: `output/tables/q06_priority1_share_by_neighborhood.csv`. 85 rows; 37 flagged as fewer than 30 rows.

| Rank (by share) | Neighborhood where the restaurant is located | Inspections (n) | pass_no_p1 (no label yet) = 0 (at least one Priority 1 violation) (n) | pass_no_p1 (no label yet) = 0 (at least one Priority 1 violation) (%) | Fewer than 30 rows |
|---|---|---|---|---|---|
| 1 | Lind - Bohanon | 12 | 12 | 100 | yes |
| 2 | Folwell | 8 | 8 | 100 | yes |
| 3 | Camden Industrial | 5 | 5 | 100 | yes |
| 4 | Cleveland | 9 | 8 | 88.9 | yes |
| 5 | South Uptown | 44 | 38 | 86.4 |  |
| 6 | East Bde Maka Ska | 18 | 15 | 83.3 | yes |
| 7 | McKinley | 12 | 10 | 83.3 | yes |
| 8 | Webber - Camden | 30 | 24 | 80 |  |
| 9 | Field | 20 | 16 | 80 | yes |
| 10 | Elliot Park | 38 | 29 | 76.3 |  |
| 11 | Lyndale | 83 | 63 | 75.9 |  |
| 12 | Prospect Park - East River Road | 136 | 103 | 75.7 |  |
| 13 | Willard - Hay | 12 | 9 | 75 | yes |
| 14 | Kenwood | 4 | 3 | 75 | yes |
| 15 | Downtown East | 82 | 61 | 74.4 |  |
| 16 | Steven's Square - Loring Heights | 38 | 28 | 73.7 |  |
| 17 | Lynnhurst | 19 | 14 | 73.7 | yes |
| 18 | Como | 34 | 25 | 73.5 |  |
| 19 | East Isles | 84 | 60 | 71.4 |  |
| 20 | East Phillips | 43 | 30 | 69.8 |  |
| 21 | Bottineau | 13 | 9 | 69.2 | yes |
| 22 | North Loop | 222 | 149 | 67.1 |  |
| 23 | Powderhorn Park | 106 | 71 | 67 |  |
| 24 | Sumner - Glenwood | 6 | 4 | 66.7 | yes |
| 25 | King Field | 74 | 49 | 66.2 |  |
| 26 | Near - North | 47 | 31 | 66 |  |
| 27 | Lowry Hill East | 129 | 85 | 65.9 |  |
| 28 | Whittier | 318 | 209 | 65.7 |  |
| 29 | Ventura Village | 69 | 45 | 65.2 |  |
| 30 | Fulton | 46 | 30 | 65.2 |  |
| 31 | Tangletown | 55 | 35 | 63.6 |  |
| 32 | University of Minnesota | 55 | 35 | 63.6 |  |
| 33 | Bryn - Mawr | 11 | 7 | 63.6 | yes |
| 34 | Marcy Holmes | 179 | 113 | 63.1 |  |
| 35 | (no neighborhood) | 93 | 58 | 62.4 |  |
| 36 | Windom | 36 | 22 | 61.1 |  |
| 37 | Ericsson | 28 | 17 | 60.7 | yes |
| 38 | Hawthorne | 60 | 36 | 60 |  |
| 39 | Jordan | 20 | 12 | 60 | yes |
| 40 | East Harriet | 15 | 9 | 60 | yes |
| 41 | Mid - City Industrial | 32 | 19 | 59.4 |  |
| 42 | Windom Park | 40 | 23 | 57.5 |  |
| 43 | Central | 80 | 45 | 56.2 |  |
| 44 | Cedar Riverside | 122 | 68 | 55.7 |  |
| 45 | Nicollet Island - East Bank | 132 | 73 | 55.3 |  |
| 46 | Loring Park | 94 | 52 | 55.3 |  |
| 47 | Downtown West | 748 | 411 | 54.9 |  |
| 48 | Armatage | 24 | 13 | 54.2 | yes |
| 49 | Seward | 66 | 35 | 53 |  |
| 50 | Phillips West | 42 | 22 | 52.4 |  |
| 51 | Northrop | 21 | 11 | 52.4 | yes |
| 52 | St. Anthony West | 23 | 12 | 52.2 | yes |
| 53 | Midtown Phillips | 94 | 47 | 50 |  |
| 54 | Diamond Lake | 22 | 11 | 50 | yes |
| 55 | St. Anthony East | 16 | 8 | 50 | yes |
| 56 | Victory | 10 | 5 | 50 | yes |
| 57 | Morris Park | 8 | 4 | 50 | yes |
| 58 | Beltrami | 6 | 3 | 50 | yes |
| 59 | Columbia Park | 4 | 2 | 50 | yes |
| 60 | Keewaydin | 15 | 7 | 46.7 | yes |
| 61 | Holland | 54 | 25 | 46.3 |  |
| 62 | Logan Park | 39 | 18 | 46.2 |  |
| 63 | Cooper | 35 | 16 | 45.7 |  |
| 64 | Minnehaha | 33 | 15 | 45.5 |  |
| 65 | West Maka Ska | 32 | 14 | 43.8 |  |
| 66 | Hale | 16 | 7 | 43.8 | yes |
| 67 | Hiawatha | 55 | 24 | 43.6 |  |
| 68 | Corcoran | 19 | 8 | 42.1 | yes |
| 69 | Cedar - Isles - Dean | 37 | 15 | 40.5 |  |
| 70 | Linden Hills | 70 | 28 | 40 |  |
| 71 | Wenonah | 10 | 4 | 40 | yes |
| 72 | Sheridan | 58 | 23 | 39.7 |  |
| 73 | Standish | 56 | 22 | 39.3 |  |
| 74 | Audubon Park | 41 | 16 | 39 |  |
| 75 | Longfellow | 68 | 26 | 38.2 |  |
| 76 | Waite Park | 8 | 3 | 37.5 | yes |
| 77 | Marshall Terrace | 9 | 3 | 33.3 | yes |
| 78 | Kenny | 3 | 1 | 33.3 | yes |
| 79 | Harrison | 16 | 5 | 31.2 | yes |
| 80 | Howe | 37 | 10 | 27 |  |
| 81 | Page | 4 | 1 | 25 | yes |
| 82 | Northeast Park | 36 | 7 | 19.4 |  |
| 83 | Lowry Hill | 13 | 2 | 15.4 | yes |
| 84 | Bancroft | 1 | 0 | 0 | yes |
| 85 | Shingle Creek | 1 | 0 | 0 | yes |

## Q7  Priority 1 violations per inspection, by neighborhood

File: `output/tables/q07_priority1_count_by_neighborhood.csv`. 85 rows; 37 flagged as fewer than 30 rows.

| Rank (by mean) | Neighborhood where the restaurant is located | Inspections (n) | n_priority1 (no label yet) - total | n_priority1 (no label yet) - mean per inspection | n_priority1 (no label yet) - median per inspection | Fewer than 30 rows |
|---|---|---|---|---|---|---|
| 1 | Folwell | 8 | 33 | 4.12 | 3.5 | yes |
| 2 | Camden Industrial | 5 | 17 | 3.4 | 3 | yes |
| 3 | Lind - Bohanon | 12 | 31 | 2.58 | 3 | yes |
| 4 | Cleveland | 9 | 20 | 2.22 | 1 | yes |
| 5 | Jordan | 20 | 40 | 2 | 1.5 | yes |
| 6 | Kenwood | 4 | 8 | 2 | 1.5 | yes |
| 7 | Field | 20 | 35 | 1.75 | 2 | yes |
| 8 | East Bde Maka Ska | 18 | 30 | 1.67 | 2 | yes |
| 9 | McKinley | 12 | 20 | 1.67 | 1 | yes |
| 10 | Lynnhurst | 19 | 30 | 1.58 | 2 | yes |
| 11 | Prospect Park - East River Road | 136 | 213 | 1.57 | 1 |  |
| 12 | Lyndale | 83 | 126 | 1.52 | 1 |  |
| 13 | Elliot Park | 38 | 57 | 1.5 | 1 |  |
| 14 | Webber - Camden | 30 | 45 | 1.5 | 1 |  |
| 15 | Willard - Hay | 12 | 18 | 1.5 | 1 | yes |
| 16 | South Uptown | 44 | 60 | 1.36 | 1 |  |
| 17 | Windom | 36 | 49 | 1.36 | 1 |  |
| 18 | Ventura Village | 69 | 91 | 1.32 | 1 |  |
| 19 | Steven's Square - Loring Heights | 38 | 49 | 1.29 | 1 |  |
| 20 | Downtown East | 82 | 104 | 1.27 | 1 |  |
| 21 | East Isles | 84 | 103 | 1.23 | 1 |  |
| 22 | King Field | 74 | 91 | 1.23 | 1 |  |
| 23 | Como | 34 | 41 | 1.21 | 1 |  |
| 24 | Armatage | 24 | 29 | 1.21 | 1 | yes |
| 25 | Cedar Riverside | 122 | 144 | 1.18 | 1 |  |
| 26 | Lowry Hill East | 129 | 151 | 1.17 | 1 |  |
| 27 | Whittier | 318 | 370 | 1.16 | 1 |  |
| 28 | Hawthorne | 60 | 69 | 1.15 | 1 |  |
| 29 | University of Minnesota | 55 | 62 | 1.13 | 1 |  |
| 30 | Loring Park | 94 | 104 | 1.11 | 1 |  |
| 31 | Marcy Holmes | 179 | 194 | 1.08 | 1 |  |
| 32 | Tangletown | 55 | 59 | 1.07 | 1 |  |
| 33 | East Harriet | 15 | 16 | 1.07 | 1 | yes |
| 34 | (no neighborhood) | 93 | 98 | 1.05 | 1 |  |
| 35 | East Phillips | 43 | 44 | 1.02 | 1 |  |
| 36 | North Loop | 222 | 223 | 1 | 1 |  |
| 37 | Ericsson | 28 | 28 | 1 | 1 | yes |
| 38 | Sumner - Glenwood | 6 | 6 | 1 | 1 | yes |
| 39 | Powderhorn Park | 106 | 105 | 0.99 | 1 |  |
| 40 | Mid - City Industrial | 32 | 31 | 0.97 | 1 |  |
| 41 | Near - North | 47 | 44 | 0.94 | 1 |  |
| 42 | Nicollet Island - East Bank | 132 | 123 | 0.93 | 1 |  |
| 43 | Bottineau | 13 | 12 | 0.92 | 1 | yes |
| 44 | Bryn - Mawr | 11 | 10 | 0.91 | 1 | yes |
| 45 | Downtown West | 748 | 661 | 0.88 | 1 |  |
| 46 | Fulton | 46 | 40 | 0.87 | 1 |  |
| 47 | Midtown Phillips | 94 | 81 | 0.86 | 0.5 |  |
| 48 | Central | 80 | 68 | 0.85 | 1 |  |
| 49 | Windom Park | 40 | 34 | 0.85 | 1 |  |
| 50 | Diamond Lake | 22 | 18 | 0.82 | 0.5 | yes |
| 51 | Phillips West | 42 | 34 | 0.81 | 1 |  |
| 52 | Hale | 16 | 13 | 0.81 | 0 | yes |
| 53 | Victory | 10 | 8 | 0.8 | 0.5 | yes |
| 54 | Northrop | 21 | 16 | 0.76 | 1 | yes |
| 55 | St. Anthony East | 16 | 12 | 0.75 | 0.5 | yes |
| 56 | Page | 4 | 3 | 0.75 | 0 | yes |
| 57 | Seward | 66 | 49 | 0.74 | 1 |  |
| 58 | Minnehaha | 33 | 24 | 0.73 | 0 |  |
| 59 | Cooper | 35 | 24 | 0.69 | 0 |  |
| 60 | West Maka Ska | 32 | 22 | 0.69 | 0 |  |
| 61 | Cedar - Isles - Dean | 37 | 25 | 0.68 | 0 |  |
| 62 | Keewaydin | 15 | 10 | 0.67 | 0 | yes |
| 63 | Marshall Terrace | 9 | 6 | 0.67 | 0 | yes |
| 64 | Beltrami | 6 | 4 | 0.67 | 0.5 | yes |
| 65 | Kenny | 3 | 2 | 0.67 | 0 | yes |
| 66 | Audubon Park | 41 | 26 | 0.63 | 0 |  |
| 67 | Corcoran | 19 | 12 | 0.63 | 0 | yes |
| 68 | Logan Park | 39 | 24 | 0.62 | 0 |  |
| 69 | Harrison | 16 | 10 | 0.62 | 0 | yes |
| 70 | Morris Park | 8 | 5 | 0.62 | 0.5 | yes |
| 71 | Linden Hills | 70 | 43 | 0.61 | 0 |  |
| 72 | St. Anthony West | 23 | 14 | 0.61 | 1 | yes |
| 73 | Wenonah | 10 | 6 | 0.6 | 0 | yes |
| 74 | Sheridan | 58 | 34 | 0.59 | 0 |  |
| 75 | Holland | 54 | 30 | 0.56 | 0 |  |
| 76 | Hiawatha | 55 | 28 | 0.51 | 0 |  |
| 77 | Waite Park | 8 | 4 | 0.5 | 0 | yes |
| 78 | Columbia Park | 4 | 2 | 0.5 | 0.5 | yes |
| 79 | Longfellow | 68 | 33 | 0.49 | 0 |  |
| 80 | Standish | 56 | 26 | 0.46 | 0 |  |
| 81 | Howe | 37 | 12 | 0.32 | 0 |  |
| 82 | Northeast Park | 36 | 9 | 0.25 | 0 |  |
| 83 | Lowry Hill | 13 | 2 | 0.15 | 0 | yes |
| 84 | Bancroft | 1 | 0 | 0 | 0 | yes |
| 85 | Shingle Creek | 1 | 0 | 0 | 0 | yes |

## Q8  Facility risk-level mix by neighborhood

File: `output/tables/q08_risk_level_by_neighborhood.csv`. 85 rows; 37 flagged as fewer than 30 rows.

| Neighborhood where the restaurant is located | Inspections (n) | Facility risk level 1 (n) | Facility risk level 1 (%) | Facility risk level 2 (n) | Facility risk level 2 (%) | Facility risk level 3 (n) | Facility risk level 3 (%) | Fewer than 30 rows |
|---|---|---|---|---|---|---|---|---|
| Downtown West | 748 | 617 | 82.5 | 109 | 14.6 | 22 | 2.9 |  |
| Whittier | 318 | 258 | 81.1 | 48 | 15.1 | 12 | 3.8 |  |
| North Loop | 222 | 198 | 89.2 | 22 | 9.9 | 2 | 0.9 |  |
| Marcy Holmes | 179 | 147 | 82.1 | 32 | 17.9 | 0 | 0 |  |
| Prospect Park - East River Road | 136 | 110 | 80.9 | 26 | 19.1 | 0 | 0 |  |
| Nicollet Island - East Bank | 132 | 106 | 80.3 | 21 | 15.9 | 5 | 3.8 |  |
| Lowry Hill East | 129 | 82 | 63.6 | 37 | 28.7 | 10 | 7.8 |  |
| Cedar Riverside | 122 | 107 | 87.7 | 7 | 5.7 | 8 | 6.6 |  |
| Powderhorn Park | 106 | 97 | 91.5 | 9 | 8.5 | 0 | 0 |  |
| Loring Park | 94 | 71 | 75.5 | 17 | 18.1 | 6 | 6.4 |  |
| Midtown Phillips | 94 | 77 | 81.9 | 16 | 17 | 1 | 1.1 |  |
| (no neighborhood) | 93 | 84 | 90.3 | 6 | 6.5 | 3 | 3.2 |  |
| East Isles | 84 | 63 | 75 | 18 | 21.4 | 3 | 3.6 |  |
| Lyndale | 83 | 72 | 86.7 | 10 | 12 | 1 | 1.2 |  |
| Downtown East | 82 | 74 | 90.2 | 6 | 7.3 | 2 | 2.4 |  |
| Central | 80 | 74 | 92.5 | 6 | 7.5 | 0 | 0 |  |
| King Field | 74 | 63 | 85.1 | 9 | 12.2 | 2 | 2.7 |  |
| Linden Hills | 70 | 65 | 92.9 | 5 | 7.1 | 0 | 0 |  |
| Ventura Village | 69 | 55 | 79.7 | 12 | 17.4 | 2 | 2.9 |  |
| Longfellow | 68 | 62 | 91.2 | 4 | 5.9 | 2 | 2.9 |  |
| Seward | 66 | 58 | 87.9 | 8 | 12.1 | 0 | 0 |  |
| Hawthorne | 60 | 40 | 66.7 | 18 | 30 | 2 | 3.3 |  |
| Sheridan | 58 | 52 | 89.7 | 6 | 10.3 | 0 | 0 |  |
| Standish | 56 | 52 | 92.9 | 4 | 7.1 | 0 | 0 |  |
| Hiawatha | 55 | 43 | 78.2 | 12 | 21.8 | 0 | 0 |  |
| Tangletown | 55 | 41 | 74.5 | 12 | 21.8 | 2 | 3.6 |  |
| University of Minnesota | 55 | 45 | 81.8 | 10 | 18.2 | 0 | 0 |  |
| Holland | 54 | 47 | 87 | 3 | 5.6 | 4 | 7.4 |  |
| Near - North | 47 | 35 | 74.5 | 12 | 25.5 | 0 | 0 |  |
| Fulton | 46 | 34 | 73.9 | 10 | 21.7 | 2 | 4.3 |  |
| South Uptown | 44 | 25 | 56.8 | 19 | 43.2 | 0 | 0 |  |
| East Phillips | 43 | 40 | 93 | 3 | 7 | 0 | 0 |  |
| Phillips West | 42 | 39 | 92.9 | 3 | 7.1 | 0 | 0 |  |
| Audubon Park | 41 | 38 | 92.7 | 3 | 7.3 | 0 | 0 |  |
| Windom Park | 40 | 34 | 85 | 6 | 15 | 0 | 0 |  |
| Logan Park | 39 | 33 | 84.6 | 6 | 15.4 | 0 | 0 |  |
| Elliot Park | 38 | 38 | 100 | 0 | 0 | 0 | 0 |  |
| Steven's Square - Loring Heights | 38 | 36 | 94.7 | 0 | 0 | 2 | 5.3 |  |
| Cedar - Isles - Dean | 37 | 30 | 81.1 | 7 | 18.9 | 0 | 0 |  |
| Howe | 37 | 27 | 73 | 6 | 16.2 | 4 | 10.8 |  |
| Northeast Park | 36 | 24 | 66.7 | 12 | 33.3 | 0 | 0 |  |
| Windom | 36 | 29 | 80.6 | 7 | 19.4 | 0 | 0 |  |
| Cooper | 35 | 32 | 91.4 | 3 | 8.6 | 0 | 0 |  |
| Como | 34 | 29 | 85.3 | 3 | 8.8 | 2 | 5.9 |  |
| Minnehaha | 33 | 26 | 78.8 | 7 | 21.2 | 0 | 0 |  |
| Mid - City Industrial | 32 | 28 | 87.5 | 4 | 12.5 | 0 | 0 |  |
| West Maka Ska | 32 | 27 | 84.4 | 3 | 9.4 | 2 | 6.2 |  |
| Webber - Camden | 30 | 25 | 83.3 | 5 | 16.7 | 0 | 0 |  |
| Ericsson | 28 | 24 | 85.7 | 4 | 14.3 | 0 | 0 | yes |
| Armatage | 24 | 20 | 83.3 | 4 | 16.7 | 0 | 0 | yes |
| St. Anthony West | 23 | 18 | 78.3 | 5 | 21.7 | 0 | 0 | yes |
| Diamond Lake | 22 | 16 | 72.7 | 6 | 27.3 | 0 | 0 | yes |
| Northrop | 21 | 5 | 23.8 | 16 | 76.2 | 0 | 0 | yes |
| Field | 20 | 14 | 70 | 3 | 15 | 3 | 15 | yes |
| Jordan | 20 | 15 | 75 | 5 | 25 | 0 | 0 | yes |
| Corcoran | 19 | 16 | 84.2 | 3 | 15.8 | 0 | 0 | yes |
| Lynnhurst | 19 | 14 | 73.7 | 2 | 10.5 | 3 | 15.8 | yes |
| East Bde Maka Ska | 18 | 10 | 55.6 | 8 | 44.4 | 0 | 0 | yes |
| Hale | 16 | 16 | 100 | 0 | 0 | 0 | 0 | yes |
| Harrison | 16 | 13 | 81.2 | 3 | 18.8 | 0 | 0 | yes |
| St. Anthony East | 16 | 16 | 100 | 0 | 0 | 0 | 0 | yes |
| East Harriet | 15 | 15 | 100 | 0 | 0 | 0 | 0 | yes |
| Keewaydin | 15 | 12 | 80 | 3 | 20 | 0 | 0 | yes |
| Bottineau | 13 | 13 | 100 | 0 | 0 | 0 | 0 | yes |
| Lowry Hill | 13 | 13 | 100 | 0 | 0 | 0 | 0 | yes |
| Lind - Bohanon | 12 | 7 | 58.3 | 5 | 41.7 | 0 | 0 | yes |
| McKinley | 12 | 6 | 50 | 6 | 50 | 0 | 0 | yes |
| Willard - Hay | 12 | 6 | 50 | 6 | 50 | 0 | 0 | yes |
| Bryn - Mawr | 11 | 11 | 100 | 0 | 0 | 0 | 0 | yes |
| Victory | 10 | 7 | 70 | 3 | 30 | 0 | 0 | yes |
| Wenonah | 10 | 6 | 60 | 4 | 40 | 0 | 0 | yes |
| Cleveland | 9 | 9 | 100 | 0 | 0 | 0 | 0 | yes |
| Marshall Terrace | 9 | 5 | 55.6 | 4 | 44.4 | 0 | 0 | yes |
| Folwell | 8 | 5 | 62.5 | 3 | 37.5 | 0 | 0 | yes |
| Morris Park | 8 | 8 | 100 | 0 | 0 | 0 | 0 | yes |
| Waite Park | 8 | 8 | 100 | 0 | 0 | 0 | 0 | yes |
| Beltrami | 6 | 4 | 66.7 | 2 | 33.3 | 0 | 0 | yes |
| Sumner - Glenwood | 6 | 6 | 100 | 0 | 0 | 0 | 0 | yes |
| Camden Industrial | 5 | 5 | 100 | 0 | 0 | 0 | 0 | yes |
| Columbia Park | 4 | 4 | 100 | 0 | 0 | 0 | 0 | yes |
| Kenwood | 4 | 4 | 100 | 0 | 0 | 0 | 0 | yes |
| Page | 4 | 4 | 100 | 0 | 0 | 0 | 0 | yes |
| Kenny | 3 | 3 | 100 | 0 | 0 | 0 | 0 | yes |
| Bancroft | 1 | 1 | 100 | 0 | 0 | 0 | 0 | yes |
| Shingle Creek | 1 | 0 | 0 | 0 | 0 | 1 | 100 | yes |

## Q9  Inspection scores with and without a Priority 1 violation

File: `output/tables/q09_score_by_priority1_result.csv`. 2 rows; 0 flagged as fewer than 30 rows.

| pass_no_p1 (no label yet) | Inspections (n) | Inspection score - mean | Inspection score - median | Inspection score - first quartile | Inspection score - third quartile | Inspection score - minimum | Inspection score - maximum | Inspections with a score inside the other group's minimum-maximum range (n) | Inspections with a score inside the other group's minimum-maximum range (%) | Fewer than 30 rows |
|---|---|---|---|---|---|---|---|---|---|---|
| 0 = at least one Priority 1 violation | 2751 | 89.53 | 92 | 86 | 94 | 32 | 96 | 2749 | 99.9 |  |
| 1 = no Priority 1 violation | 1912 | 98.18 | 100 | 98 | 100 | 44 | 100 | 404 | 21.1 |  |

## Q10  Inspection scores by neighborhood within each risk level (combinations with no inspections are not listed)

File: `output/tables/q10_score_by_neighborhood_and_risk_level.csv`. 176 rows; 133 flagged as fewer than 30 rows.

| Facility risk level | Rank within risk level (by median, then mean) | Neighborhood where the restaurant is located | Inspections (n) | Inspection score - median | Inspection score - mean | Fewer than 30 rows |
|---|---|---|---|---|---|---|
| 1 | 1 | Lowry Hill | 13 | 100 | 98.77 | yes |
| 1 | 2 | Waite Park | 8 | 100 | 98 | yes |
| 1 | 3 | Corcoran | 16 | 99 | 97 | yes |
| 1 | 4 | Bancroft | 1 | 98 | 98 | yes |
| 1 | 5 | Northeast Park | 24 | 98 | 97.75 | yes |
| 1 | 6 | Holland | 47 | 98 | 96.94 |  |
| 1 | 7 | Hiawatha | 43 | 98 | 96.93 |  |
| 1 | 8 | Howe | 27 | 98 | 96.89 | yes |
| 1 | 9 | Morris Park | 8 | 98 | 96 | yes |
| 1 | 10 | Logan Park | 33 | 98 | 95.82 |  |
| 1 | 11 | Audubon Park | 38 | 98 | 95.63 |  |
| 1 | 12 | Linden Hills | 65 | 98 | 95.51 |  |
| 1 | 13 | Kenny | 3 | 98 | 95.33 | yes |
| 1 | 14 | Hale | 16 | 98 | 94.25 | yes |
| 1 | 15 | Columbia Park | 4 | 97 | 97 | yes |
| 1 | 16 | Longfellow | 62 | 97 | 96.06 |  |
| 1 | 17 | Sheridan | 52 | 97 | 95.81 |  |
| 1 | 18 | Standish | 52 | 96 | 96.42 |  |
| 1 | 19 | St. Anthony West | 18 | 96 | 96.11 | yes |
| 1 | 20 | Cooper | 32 | 96 | 96 |  |
| 1 | 21 | Minnehaha | 26 | 96 | 95.69 | yes |
| 1 | 22 | Seward | 58 | 96 | 95.59 |  |
| 1 | 23 | West Maka Ska | 27 | 96 | 95.41 | yes |
| 1 | 24 | Keewaydin | 12 | 96 | 95.33 | yes |
| 1 | 25 | Cedar - Isles - Dean | 30 | 96 | 94.8 |  |
| 1 | 26 | Phillips West | 39 | 96 | 94.72 |  |
| 1 | 27 | Victory | 7 | 96 | 93.71 | yes |
| 1 | 28 | Beltrami | 4 | 96 | 93.5 | yes |
| 1 | 29 | (no neighborhood) | 84 | 96 | 93.38 |  |
| 1 | 30 | Harrison | 13 | 96 | 92 | yes |
| 1 | 31 | St. Anthony East | 16 | 95 | 94.12 | yes |
| 1 | 32 | Windom Park | 34 | 95 | 93.71 |  |
| 1 | 33 | Ericsson | 24 | 95 | 93.42 | yes |
| 1 | 34 | McKinley | 6 | 95 | 91.67 | yes |
| 1 | 35 | Hawthorne | 40 | 95 | 91.55 |  |
| 1 | 36 | Page | 4 | 95 | 91.5 | yes |
| 1 | 37 | Bottineau | 13 | 94 | 95.38 | yes |
| 1 | 38 | Wenonah | 6 | 94 | 95 | yes |
| 1 | 39 | Marshall Terrace | 5 | 94 | 94 | yes |
| 1 | 40 | Central | 74 | 94 | 93.84 |  |
| 1 | 41 | Bryn - Mawr | 11 | 94 | 93.27 | yes |
| 1 | 42 | Near - North | 35 | 94 | 93.2 |  |
| 1 | 43 | Midtown Phillips | 77 | 94 | 92.94 |  |
| 1 | 44 | North Loop | 198 | 94 | 92.93 |  |
| 1 | 45 | Downtown West | 617 | 94 | 92.79 |  |
| 1 | 46 | Powderhorn Park | 97 | 94 | 92.6 |  |
| 1 | 47 | Nicollet Island - East Bank | 106 | 94 | 92.49 |  |
| 1 | 48 | East Isles | 63 | 94 | 92.35 |  |
| 1 | 49 | East Phillips | 40 | 94 | 92.35 |  |
| 1 | 50 | East Harriet | 15 | 94 | 92.27 | yes |
| 1 | 51 | Whittier | 258 | 94 | 92.26 |  |
| 1 | 52 | Tangletown | 41 | 94 | 91.37 |  |
| 1 | 53 | Cedar Riverside | 107 | 94 | 91.27 |  |
| 1 | 54 | King Field | 63 | 94 | 90.92 |  |
| 1 | 55 | University of Minnesota | 45 | 94 | 90.62 |  |
| 1 | 56 | Armatage | 20 | 94 | 90 | yes |
| 1 | 57 | Diamond Lake | 16 | 93 | 92.25 | yes |
| 1 | 58 | Marcy Holmes | 147 | 92 | 92.45 |  |
| 1 | 59 | Lowry Hill East | 82 | 92 | 91.46 |  |
| 1 | 60 | Mid - City Industrial | 28 | 92 | 91.36 | yes |
| 1 | 61 | Sumner - Glenwood | 6 | 92 | 91.33 | yes |
| 1 | 62 | Como | 29 | 92 | 91.24 | yes |
| 1 | 63 | South Uptown | 25 | 92 | 91.04 | yes |
| 1 | 64 | Steven's Square - Loring Heights | 36 | 92 | 90.83 |  |
| 1 | 65 | Webber - Camden | 25 | 92 | 90.4 | yes |
| 1 | 66 | Elliot Park | 38 | 92 | 90.11 |  |
| 1 | 67 | Lyndale | 72 | 92 | 89.89 |  |
| 1 | 68 | Loring Park | 71 | 92 | 89.49 |  |
| 1 | 69 | Prospect Park - East River Road | 110 | 92 | 89.25 |  |
| 1 | 70 | Windom | 29 | 92 | 88.83 | yes |
| 1 | 71 | Cleveland | 9 | 92 | 86 | yes |
| 1 | 72 | Fulton | 34 | 91 | 90.06 |  |
| 1 | 73 | Willard - Hay | 6 | 91 | 89.67 | yes |
| 1 | 74 | Ventura Village | 55 | 90 | 89.67 |  |
| 1 | 75 | Downtown East | 74 | 90 | 89.46 |  |
| 1 | 76 | East Bde Maka Ska | 10 | 90 | 87.8 | yes |
| 1 | 77 | Kenwood | 4 | 90 | 87 | yes |
| 1 | 78 | Field | 14 | 89 | 84.86 | yes |
| 1 | 79 | Lynnhurst | 14 | 87 | 82.71 | yes |
| 1 | 80 | Northrop | 5 | 86 | 89.2 | yes |
| 1 | 81 | Jordan | 15 | 86 | 82.53 | yes |
| 1 | 82 | Camden Industrial | 5 | 82 | 79.6 | yes |
| 1 | 83 | Lind - Bohanon | 7 | 78 | 80.29 | yes |
| 1 | 84 | Folwell | 5 | 76 | 74.4 | yes |
| 2 | 1 | East Phillips | 3 | 100 | 100 | yes |
| 2 | 2 | Jordan | 5 | 100 | 100 | yes |
| 2 | 3 | Mid - City Industrial | 4 | 100 | 100 | yes |
| 2 | 4 | Cedar - Isles - Dean | 7 | 100 | 99.43 | yes |
| 2 | 5 | Sheridan | 6 | 100 | 99.33 | yes |
| 2 | 6 | Marshall Terrace | 4 | 100 | 99 | yes |
| 2 | 7 | Windom Park | 6 | 100 | 98.33 | yes |
| 2 | 8 | Cedar Riverside | 7 | 100 | 98 | yes |
| 2 | 9 | Northeast Park | 12 | 100 | 98 | yes |
| 2 | 10 | West Maka Ska | 3 | 100 | 98 | yes |
| 2 | 11 | North Loop | 22 | 100 | 97.55 | yes |
| 2 | 12 | Wenonah | 4 | 99 | 99 | yes |
| 2 | 13 | (no neighborhood) | 6 | 99 | 98.67 | yes |
| 2 | 14 | Ventura Village | 12 | 99 | 96.83 | yes |
| 2 | 15 | Harrison | 3 | 98 | 98 | yes |
| 2 | 16 | Near - North | 12 | 98 | 97.67 | yes |
| 2 | 17 | Diamond Lake | 6 | 98 | 97.33 | yes |
| 2 | 18 | Howe | 6 | 98 | 96.67 | yes |
| 2 | 19 | Downtown West | 109 | 98 | 96.5 |  |
| 2 | 20 | Longfellow | 4 | 98 | 96.5 | yes |
| 2 | 21 | Linden Hills | 5 | 98 | 96.4 | yes |
| 2 | 22 | King Field | 9 | 98 | 96.22 | yes |
| 2 | 23 | Cooper | 3 | 98 | 96 | yes |
| 2 | 24 | Nicollet Island - East Bank | 21 | 98 | 96 | yes |
| 2 | 25 | Seward | 8 | 98 | 96 | yes |
| 2 | 26 | Standish | 4 | 97 | 97 | yes |
| 2 | 27 | Central | 6 | 97 | 96.67 | yes |
| 2 | 28 | Midtown Phillips | 16 | 97 | 96.38 | yes |
| 2 | 29 | Downtown East | 6 | 97 | 96.33 | yes |
| 2 | 30 | St. Anthony West | 5 | 96 | 97.6 | yes |
| 2 | 31 | Logan Park | 6 | 96 | 96.33 | yes |
| 2 | 32 | Armatage | 4 | 96 | 96 | yes |
| 2 | 33 | Corcoran | 3 | 96 | 96 | yes |
| 2 | 34 | Holland | 3 | 96 | 96 | yes |
| 2 | 35 | Phillips West | 3 | 96 | 96 | yes |
| 2 | 36 | Lyndale | 10 | 96 | 95.6 | yes |
| 2 | 37 | Powderhorn Park | 9 | 96 | 95.56 | yes |
| 2 | 38 | Northrop | 16 | 96 | 95.5 | yes |
| 2 | 39 | Tangletown | 12 | 96 | 95.5 | yes |
| 2 | 40 | Field | 3 | 96 | 95.33 | yes |
| 2 | 41 | Hiawatha | 12 | 96 | 95.33 | yes |
| 2 | 42 | Victory | 3 | 96 | 95.33 | yes |
| 2 | 43 | East Isles | 18 | 96 | 95 | yes |
| 2 | 44 | Marcy Holmes | 32 | 96 | 94.88 |  |
| 2 | 45 | Lowry Hill East | 37 | 96 | 94.7 |  |
| 2 | 46 | Loring Park | 17 | 96 | 94.24 | yes |
| 2 | 47 | Hawthorne | 18 | 96 | 94.22 | yes |
| 2 | 48 | Whittier | 48 | 96 | 93.67 |  |
| 2 | 49 | South Uptown | 19 | 96 | 93.47 | yes |
| 2 | 50 | Keewaydin | 3 | 96 | 93.33 | yes |
| 2 | 51 | Minnehaha | 7 | 96 | 93.14 | yes |
| 2 | 52 | Windom | 7 | 96 | 91.14 | yes |
| 2 | 53 | Lynnhurst | 2 | 95 | 95 | yes |
| 2 | 54 | Audubon Park | 3 | 94 | 94 | yes |
| 2 | 55 | Willard - Hay | 6 | 94 | 91.67 | yes |
| 2 | 56 | Prospect Park - East River Road | 26 | 94 | 91.38 | yes |
| 2 | 57 | Beltrami | 2 | 93 | 93 | yes |
| 2 | 58 | East Bde Maka Ska | 8 | 93 | 93 | yes |
| 2 | 59 | Fulton | 10 | 93 | 91.6 | yes |
| 2 | 60 | Como | 3 | 92 | 92.67 | yes |
| 2 | 61 | University of Minnesota | 10 | 92 | 92.2 | yes |
| 2 | 62 | Webber - Camden | 5 | 92 | 91.6 | yes |
| 2 | 63 | Ericsson | 4 | 92 | 91 | yes |
| 2 | 64 | Lind - Bohanon | 5 | 92 | 90.4 | yes |
| 2 | 65 | McKinley | 6 | 91 | 90 | yes |
| 2 | 66 | Folwell | 3 | 74 | 75.33 | yes |
| 3 | 1 | Como | 2 | 100 | 100 | yes |
| 3 | 2 | Downtown East | 2 | 100 | 100 | yes |
| 3 | 3 | Hawthorne | 2 | 100 | 100 | yes |
| 3 | 4 | Longfellow | 2 | 100 | 100 | yes |
| 3 | 5 | Lyndale | 1 | 100 | 100 | yes |
| 3 | 6 | Midtown Phillips | 1 | 100 | 100 | yes |
| 3 | 7 | Shingle Creek | 1 | 100 | 100 | yes |
| 3 | 8 | Tangletown | 2 | 100 | 100 | yes |
| 3 | 9 | Cedar Riverside | 8 | 100 | 99.5 | yes |
| 3 | 10 | East Isles | 3 | 100 | 98.67 | yes |
| 3 | 11 | Field | 3 | 100 | 96.67 | yes |
| 3 | 12 | Loring Park | 6 | 100 | 96.67 | yes |
| 3 | 13 | North Loop | 2 | 99 | 99 | yes |
| 3 | 14 | Ventura Village | 2 | 99 | 99 | yes |
| 3 | 15 | Downtown West | 22 | 98 | 97.27 | yes |
| 3 | 16 | Nicollet Island - East Bank | 5 | 98 | 97.2 | yes |
| 3 | 17 | Howe | 4 | 98 | 97 | yes |
| 3 | 18 | Fulton | 2 | 97 | 97 | yes |
| 3 | 19 | Lowry Hill East | 10 | 97 | 95.2 | yes |
| 3 | 20 | (no neighborhood) | 3 | 96 | 97.33 | yes |
| 3 | 21 | West Maka Ska | 2 | 96 | 96 | yes |
| 3 | 22 | Holland | 4 | 95 | 95 | yes |
| 3 | 23 | Whittier | 12 | 95 | 93.5 | yes |
| 3 | 24 | Lynnhurst | 3 | 94 | 94.67 | yes |
| 3 | 25 | King Field | 2 | 93 | 93 | yes |
| 3 | 26 | Steven's Square - Loring Heights | 2 | 92 | 92 | yes |

## Q11  Inspection scores and Priority 1 share by neighborhood and year (combinations with no inspections are not listed)

File: `output/tables/q11_neighborhood_by_year.csv`. 333 rows; 305 flagged as fewer than 30 rows.

| Neighborhood where the restaurant is located | Year the inspection was completed | Year note | Inspections (n) | Inspection score - median | pass_no_p1 (no label yet) = 0 (at least one Priority 1 violation) (n) | pass_no_p1 (no label yet) = 0 (at least one Priority 1 violation) (%) | Fewer than 30 rows |
|---|---|---|---|---|---|---|---|
| (no neighborhood) | 2023 |  | 19 | 96 | 9 | 47.4 | yes |
| (no neighborhood) | 2024 |  | 24 | 96 | 16 | 66.7 | yes |
| (no neighborhood) | 2025 |  | 29 | 96 | 19 | 65.5 | yes |
| (no neighborhood) | 2026 | partial year, to 2026-11-18 | 21 | 96 | 14 | 66.7 | yes |
| Armatage | 2023 |  | 5 | 80 | 4 | 80 | yes |
| Armatage | 2024 |  | 6 | 93 | 4 | 66.7 | yes |
| Armatage | 2025 |  | 6 | 94 | 3 | 50 | yes |
| Armatage | 2026 | partial year, to 2026-11-18 | 7 | 96 | 2 | 28.6 | yes |
| Audubon Park | 2023 |  | 10 | 96 | 5 | 50 | yes |
| Audubon Park | 2024 |  | 9 | 96 | 3 | 33.3 | yes |
| Audubon Park | 2025 |  | 9 | 98 | 3 | 33.3 | yes |
| Audubon Park | 2026 | partial year, to 2026-11-18 | 13 | 96 | 5 | 38.5 | yes |
| Bancroft | 2026 | partial year, to 2026-11-18 | 1 | 98 | 0 | 0 | yes |
| Beltrami | 2023 |  | 1 | 84 | 1 | 100 | yes |
| Beltrami | 2024 |  | 2 | 92 | 1 | 50 | yes |
| Beltrami | 2025 |  | 2 | 97 | 1 | 50 | yes |
| Beltrami | 2026 | partial year, to 2026-11-18 | 1 | 98 | 0 | 0 | yes |
| Bottineau | 2023 |  | 3 | 94 | 3 | 100 | yes |
| Bottineau | 2024 |  | 3 | 100 | 1 | 33.3 | yes |
| Bottineau | 2025 |  | 3 | 94 | 3 | 100 | yes |
| Bottineau | 2026 | partial year, to 2026-11-18 | 4 | 98 | 2 | 50 | yes |
| Bryn - Mawr | 2023 |  | 3 | 96 | 1 | 33.3 | yes |
| Bryn - Mawr | 2024 |  | 3 | 92 | 3 | 100 | yes |
| Bryn - Mawr | 2025 |  | 3 | 94 | 3 | 100 | yes |
| Bryn - Mawr | 2026 | partial year, to 2026-11-18 | 2 | 99 | 0 | 0 | yes |
| Camden Industrial | 2023 |  | 1 | 80 | 1 | 100 | yes |
| Camden Industrial | 2024 |  | 1 | 94 | 1 | 100 | yes |
| Camden Industrial | 2025 |  | 1 | 82 | 1 | 100 | yes |
| Camden Industrial | 2026 | partial year, to 2026-11-18 | 2 | 71 | 2 | 100 | yes |
| Cedar - Isles - Dean | 2023 |  | 6 | 97 | 3 | 50 | yes |
| Cedar - Isles - Dean | 2024 |  | 9 | 96 | 5 | 55.6 | yes |
| Cedar - Isles - Dean | 2025 |  | 10 | 98 | 4 | 40 | yes |
| Cedar - Isles - Dean | 2026 | partial year, to 2026-11-18 | 12 | 100 | 3 | 25 | yes |
| Cedar Riverside | 2023 |  | 29 | 96 | 14 | 48.3 | yes |
| Cedar Riverside | 2024 |  | 36 | 96 | 19 | 52.8 |  |
| Cedar Riverside | 2025 |  | 29 | 92 | 20 | 69 | yes |
| Cedar Riverside | 2026 | partial year, to 2026-11-18 | 28 | 94 | 15 | 53.6 | yes |
| Central | 2023 |  | 15 | 94 | 11 | 73.3 | yes |
| Central | 2024 |  | 18 | 94 | 10 | 55.6 | yes |
| Central | 2025 |  | 22 | 97 | 9 | 40.9 | yes |
| Central | 2026 | partial year, to 2026-11-18 | 25 | 94 | 15 | 60 | yes |
| Cleveland | 2023 |  | 1 | 96 | 1 | 100 | yes |
| Cleveland | 2024 |  | 2 | 83 | 2 | 100 | yes |
| Cleveland | 2025 |  | 3 | 76 | 3 | 100 | yes |
| Cleveland | 2026 | partial year, to 2026-11-18 | 3 | 92 | 2 | 66.7 | yes |
| Columbia Park | 2023 |  | 1 | 100 | 0 | 0 | yes |
| Columbia Park | 2024 |  | 1 | 94 | 1 | 100 | yes |
| Columbia Park | 2025 |  | 1 | 94 | 1 | 100 | yes |
| Columbia Park | 2026 | partial year, to 2026-11-18 | 1 | 100 | 0 | 0 | yes |
| Como | 2023 |  | 8 | 96 | 4 | 50 | yes |
| Como | 2024 |  | 8 | 89 | 6 | 75 | yes |
| Como | 2025 |  | 9 | 94 | 7 | 77.8 | yes |
| Como | 2026 | partial year, to 2026-11-18 | 9 | 92 | 8 | 88.9 | yes |
| Cooper | 2023 |  | 9 | 96 | 4 | 44.4 | yes |
| Cooper | 2024 |  | 6 | 95 | 4 | 66.7 | yes |
| Cooper | 2025 |  | 9 | 98 | 3 | 33.3 | yes |
| Cooper | 2026 | partial year, to 2026-11-18 | 11 | 98 | 5 | 45.5 | yes |
| Corcoran | 2023 |  | 6 | 100 | 2 | 33.3 | yes |
| Corcoran | 2024 |  | 5 | 96 | 3 | 60 | yes |
| Corcoran | 2025 |  | 6 | 99 | 2 | 33.3 | yes |
| Corcoran | 2026 | partial year, to 2026-11-18 | 2 | 97 | 1 | 50 | yes |
| Diamond Lake | 2023 |  | 6 | 92 | 5 | 83.3 | yes |
| Diamond Lake | 2024 |  | 5 | 98 | 2 | 40 | yes |
| Diamond Lake | 2025 |  | 6 | 95 | 3 | 50 | yes |
| Diamond Lake | 2026 | partial year, to 2026-11-18 | 5 | 98 | 1 | 20 | yes |
| Downtown East | 2023 |  | 17 | 94 | 11 | 64.7 | yes |
| Downtown East | 2024 |  | 21 | 88 | 14 | 66.7 | yes |
| Downtown East | 2025 |  | 21 | 90 | 16 | 76.2 | yes |
| Downtown East | 2026 | partial year, to 2026-11-18 | 23 | 92 | 20 | 87 | yes |
| Downtown West | 2023 |  | 176 | 94 | 98 | 55.7 |  |
| Downtown West | 2024 |  | 181 | 94 | 114 | 63 |  |
| Downtown West | 2025 |  | 196 | 96 | 100 | 51 |  |
| Downtown West | 2026 | partial year, to 2026-11-18 | 195 | 96 | 99 | 50.8 |  |
| East Bde Maka Ska | 2023 |  | 3 | 94 | 2 | 66.7 | yes |
| East Bde Maka Ska | 2024 |  | 3 | 92 | 3 | 100 | yes |
| East Bde Maka Ska | 2025 |  | 6 | 93 | 5 | 83.3 | yes |
| East Bde Maka Ska | 2026 | partial year, to 2026-11-18 | 6 | 90 | 5 | 83.3 | yes |
| East Harriet | 2023 |  | 3 | 94 | 1 | 33.3 | yes |
| East Harriet | 2024 |  | 6 | 96 | 3 | 50 | yes |
| East Harriet | 2025 |  | 5 | 86 | 4 | 80 | yes |
| East Harriet | 2026 | partial year, to 2026-11-18 | 1 | 90 | 1 | 100 | yes |
| East Isles | 2023 |  | 21 | 96 | 12 | 57.1 | yes |
| East Isles | 2024 |  | 19 | 94 | 16 | 84.2 | yes |
| East Isles | 2025 |  | 21 | 94 | 18 | 85.7 | yes |
| East Isles | 2026 | partial year, to 2026-11-18 | 23 | 96 | 14 | 60.9 | yes |
| East Phillips | 2023 |  | 11 | 94 | 7 | 63.6 | yes |
| East Phillips | 2024 |  | 11 | 96 | 7 | 63.6 | yes |
| East Phillips | 2025 |  | 10 | 94 | 9 | 90 | yes |
| East Phillips | 2026 | partial year, to 2026-11-18 | 11 | 94 | 7 | 63.6 | yes |
| Elliot Park | 2023 |  | 6 | 93 | 4 | 66.7 | yes |
| Elliot Park | 2024 |  | 8 | 91 | 7 | 87.5 | yes |
| Elliot Park | 2025 |  | 13 | 92 | 10 | 76.9 | yes |
| Elliot Park | 2026 | partial year, to 2026-11-18 | 11 | 92 | 8 | 72.7 | yes |
| Ericsson | 2023 |  | 5 | 86 | 4 | 80 | yes |
| Ericsson | 2024 |  | 8 | 94 | 6 | 75 | yes |
| Ericsson | 2025 |  | 6 | 95 | 2 | 33.3 | yes |
| Ericsson | 2026 | partial year, to 2026-11-18 | 9 | 96 | 5 | 55.6 | yes |
| Field | 2023 |  | 5 | 90 | 3 | 60 | yes |
| Field | 2024 |  | 5 | 90 | 4 | 80 | yes |
| Field | 2025 |  | 4 | 89 | 4 | 100 | yes |
| Field | 2026 | partial year, to 2026-11-18 | 6 | 92 | 5 | 83.3 | yes |
| Folwell | 2023 |  | 2 | 70 | 2 | 100 | yes |
| Folwell | 2024 |  | 2 | 91 | 2 | 100 | yes |
| Folwell | 2025 |  | 1 | 56 | 1 | 100 | yes |
| Folwell | 2026 | partial year, to 2026-11-18 | 3 | 76 | 3 | 100 | yes |
| Fulton | 2023 |  | 10 | 94 | 8 | 80 | yes |
| Fulton | 2024 |  | 14 | 91 | 7 | 50 | yes |
| Fulton | 2025 |  | 12 | 91 | 8 | 66.7 | yes |
| Fulton | 2026 | partial year, to 2026-11-18 | 10 | 94 | 7 | 70 | yes |
| Hale | 2023 |  | 4 | 96 | 2 | 50 | yes |
| Hale | 2024 |  | 4 | 99 | 1 | 25 | yes |
| Hale | 2025 |  | 4 | 99 | 1 | 25 | yes |
| Hale | 2026 | partial year, to 2026-11-18 | 4 | 94 | 3 | 75 | yes |
| Harrison | 2023 |  | 2 | 83 | 1 | 50 | yes |
| Harrison | 2024 |  | 4 | 96 | 1 | 25 | yes |
| Harrison | 2025 |  | 5 | 96 | 2 | 40 | yes |
| Harrison | 2026 | partial year, to 2026-11-18 | 5 | 100 | 1 | 20 | yes |
| Hawthorne | 2023 |  | 12 | 96 | 7 | 58.3 | yes |
| Hawthorne | 2024 |  | 16 | 96 | 10 | 62.5 | yes |
| Hawthorne | 2025 |  | 18 | 96 | 11 | 61.1 | yes |
| Hawthorne | 2026 | partial year, to 2026-11-18 | 14 | 94 | 8 | 57.1 | yes |
| Hiawatha | 2023 |  | 13 | 94 | 8 | 61.5 | yes |
| Hiawatha | 2024 |  | 14 | 99 | 3 | 21.4 | yes |
| Hiawatha | 2025 |  | 13 | 98 | 6 | 46.2 | yes |
| Hiawatha | 2026 | partial year, to 2026-11-18 | 15 | 96 | 7 | 46.7 | yes |
| Holland | 2023 |  | 14 | 97 | 6 | 42.9 | yes |
| Holland | 2024 |  | 12 | 98 | 5 | 41.7 | yes |
| Holland | 2025 |  | 14 | 98 | 6 | 42.9 | yes |
| Holland | 2026 | partial year, to 2026-11-18 | 14 | 96 | 8 | 57.1 | yes |
| Howe | 2023 |  | 9 | 96 | 5 | 55.6 | yes |
| Howe | 2024 |  | 9 | 98 | 2 | 22.2 | yes |
| Howe | 2025 |  | 10 | 99 | 2 | 20 | yes |
| Howe | 2026 | partial year, to 2026-11-18 | 9 | 98 | 1 | 11.1 | yes |
| Jordan | 2023 |  | 3 | 96 | 2 | 66.7 | yes |
| Jordan | 2024 |  | 5 | 98 | 1 | 20 | yes |
| Jordan | 2025 |  | 5 | 86 | 4 | 80 | yes |
| Jordan | 2026 | partial year, to 2026-11-18 | 7 | 86 | 5 | 71.4 | yes |
| Keewaydin | 2023 |  | 4 | 91 | 3 | 75 | yes |
| Keewaydin | 2024 |  | 4 | 98 | 1 | 25 | yes |
| Keewaydin | 2025 |  | 3 | 98 | 0 | 0 | yes |
| Keewaydin | 2026 | partial year, to 2026-11-18 | 4 | 94 | 3 | 75 | yes |
| Kenny | 2023 |  | 1 | 88 | 1 | 100 | yes |
| Kenny | 2024 |  | 1 | 98 | 0 | 0 | yes |
| Kenny | 2025 |  | 1 | 100 | 0 | 0 | yes |
| Kenwood | 2023 |  | 1 | 98 | 0 | 0 | yes |
| Kenwood | 2024 |  | 1 | 70 | 1 | 100 | yes |
| Kenwood | 2025 |  | 1 | 84 | 1 | 100 | yes |
| Kenwood | 2026 | partial year, to 2026-11-18 | 1 | 96 | 1 | 100 | yes |
| King Field | 2023 |  | 14 | 94 | 9 | 64.3 | yes |
| King Field | 2024 |  | 19 | 92 | 15 | 78.9 | yes |
| King Field | 2025 |  | 18 | 95 | 10 | 55.6 | yes |
| King Field | 2026 | partial year, to 2026-11-18 | 23 | 96 | 15 | 65.2 | yes |
| Lind - Bohanon | 2023 |  | 2 | 88 | 2 | 100 | yes |
| Lind - Bohanon | 2024 |  | 4 | 82 | 4 | 100 | yes |
| Lind - Bohanon | 2025 |  | 3 | 80 | 3 | 100 | yes |
| Lind - Bohanon | 2026 | partial year, to 2026-11-18 | 3 | 86 | 3 | 100 | yes |
| Linden Hills | 2023 |  | 15 | 96 | 6 | 40 | yes |
| Linden Hills | 2024 |  | 19 | 96 | 10 | 52.6 | yes |
| Linden Hills | 2025 |  | 21 | 98 | 10 | 47.6 | yes |
| Linden Hills | 2026 | partial year, to 2026-11-18 | 15 | 100 | 2 | 13.3 | yes |
| Logan Park | 2023 |  | 9 | 94 | 7 | 77.8 | yes |
| Logan Park | 2024 |  | 11 | 98 | 4 | 36.4 | yes |
| Logan Park | 2025 |  | 8 | 100 | 3 | 37.5 | yes |
| Logan Park | 2026 | partial year, to 2026-11-18 | 11 | 100 | 4 | 36.4 | yes |
| Longfellow | 2023 |  | 18 | 94 | 11 | 61.1 | yes |
| Longfellow | 2024 |  | 16 | 98 | 4 | 25 | yes |
| Longfellow | 2025 |  | 16 | 96 | 7 | 43.8 | yes |
| Longfellow | 2026 | partial year, to 2026-11-18 | 18 | 100 | 4 | 22.2 | yes |
| Loring Park | 2023 |  | 22 | 90 | 16 | 72.7 | yes |
| Loring Park | 2024 |  | 22 | 94 | 13 | 59.1 | yes |
| Loring Park | 2025 |  | 24 | 95 | 10 | 41.7 | yes |
| Loring Park | 2026 | partial year, to 2026-11-18 | 26 | 95 | 13 | 50 | yes |
| Lowry Hill | 2023 |  | 2 | 99 | 0 | 0 | yes |
| Lowry Hill | 2024 |  | 4 | 99 | 1 | 25 | yes |
| Lowry Hill | 2025 |  | 4 | 100 | 0 | 0 | yes |
| Lowry Hill | 2026 | partial year, to 2026-11-18 | 3 | 96 | 1 | 33.3 | yes |
| Lowry Hill East | 2023 |  | 26 | 95 | 16 | 61.5 | yes |
| Lowry Hill East | 2024 |  | 34 | 92 | 22 | 64.7 |  |
| Lowry Hill East | 2025 |  | 39 | 94 | 27 | 69.2 |  |
| Lowry Hill East | 2026 | partial year, to 2026-11-18 | 30 | 96 | 20 | 66.7 |  |
| Lyndale | 2023 |  | 19 | 94 | 16 | 84.2 | yes |
| Lyndale | 2024 |  | 21 | 92 | 17 | 81 | yes |
| Lyndale | 2025 |  | 23 | 90 | 19 | 82.6 | yes |
| Lyndale | 2026 | partial year, to 2026-11-18 | 20 | 96 | 11 | 55 | yes |
| Lynnhurst | 2023 |  | 3 | 94 | 1 | 33.3 | yes |
| Lynnhurst | 2024 |  | 5 | 92 | 5 | 100 | yes |
| Lynnhurst | 2025 |  | 6 | 93 | 4 | 66.7 | yes |
| Lynnhurst | 2026 | partial year, to 2026-11-18 | 5 | 86 | 4 | 80 | yes |
| Marcy Holmes | 2023 |  | 39 | 92 | 27 | 69.2 |  |
| Marcy Holmes | 2024 |  | 41 | 92 | 31 | 75.6 |  |
| Marcy Holmes | 2025 |  | 47 | 96 | 24 | 51.1 |  |
| Marcy Holmes | 2026 | partial year, to 2026-11-18 | 52 | 95 | 31 | 59.6 |  |
| Marshall Terrace | 2023 |  | 3 | 96 | 2 | 66.7 | yes |
| Marshall Terrace | 2024 |  | 2 | 96 | 0 | 0 | yes |
| Marshall Terrace | 2025 |  | 3 | 100 | 1 | 33.3 | yes |
| Marshall Terrace | 2026 | partial year, to 2026-11-18 | 1 | 100 | 0 | 0 | yes |
| McKinley | 2023 |  | 1 | 92 | 1 | 100 | yes |
| McKinley | 2024 |  | 4 | 98 | 2 | 50 | yes |
| McKinley | 2025 |  | 3 | 96 | 3 | 100 | yes |
| McKinley | 2026 | partial year, to 2026-11-18 | 4 | 83 | 4 | 100 | yes |
| Mid - City Industrial | 2023 |  | 6 | 93 | 4 | 66.7 | yes |
| Mid - City Industrial | 2024 |  | 9 | 94 | 4 | 44.4 | yes |
| Mid - City Industrial | 2025 |  | 10 | 91 | 6 | 60 | yes |
| Mid - City Industrial | 2026 | partial year, to 2026-11-18 | 7 | 92 | 5 | 71.4 | yes |
| Midtown Phillips | 2023 |  | 18 | 94 | 9 | 50 | yes |
| Midtown Phillips | 2024 |  | 20 | 94 | 10 | 50 | yes |
| Midtown Phillips | 2025 |  | 26 | 95 | 15 | 57.7 | yes |
| Midtown Phillips | 2026 | partial year, to 2026-11-18 | 30 | 96 | 13 | 43.3 |  |
| Minnehaha | 2023 |  | 9 | 94 | 6 | 66.7 | yes |
| Minnehaha | 2024 |  | 8 | 98 | 3 | 37.5 | yes |
| Minnehaha | 2025 |  | 9 | 94 | 4 | 44.4 | yes |
| Minnehaha | 2026 | partial year, to 2026-11-18 | 7 | 96 | 2 | 28.6 | yes |
| Morris Park | 2023 |  | 2 | 96 | 1 | 50 | yes |
| Morris Park | 2024 |  | 2 | 98 | 1 | 50 | yes |
| Morris Park | 2025 |  | 2 | 94 | 1 | 50 | yes |
| Morris Park | 2026 | partial year, to 2026-11-18 | 2 | 96 | 1 | 50 | yes |
| Near - North | 2023 |  | 14 | 94 | 12 | 85.7 | yes |
| Near - North | 2024 |  | 12 | 96 | 10 | 83.3 | yes |
| Near - North | 2025 |  | 12 | 93 | 7 | 58.3 | yes |
| Near - North | 2026 | partial year, to 2026-11-18 | 9 | 100 | 2 | 22.2 | yes |
| Nicollet Island - East Bank | 2023 |  | 28 | 93 | 19 | 67.9 | yes |
| Nicollet Island - East Bank | 2024 |  | 35 | 94 | 17 | 48.6 |  |
| Nicollet Island - East Bank | 2025 |  | 36 | 96 | 21 | 58.3 |  |
| Nicollet Island - East Bank | 2026 | partial year, to 2026-11-18 | 33 | 96 | 16 | 48.5 |  |
| North Loop | 2023 |  | 45 | 94 | 29 | 64.4 |  |
| North Loop | 2024 |  | 55 | 94 | 36 | 65.5 |  |
| North Loop | 2025 |  | 60 | 94 | 44 | 73.3 |  |
| North Loop | 2026 | partial year, to 2026-11-18 | 62 | 94 | 40 | 64.5 |  |
| Northeast Park | 2023 |  | 7 | 100 | 0 | 0 | yes |
| Northeast Park | 2024 |  | 10 | 98 | 4 | 40 | yes |
| Northeast Park | 2025 |  | 9 | 98 | 1 | 11.1 | yes |
| Northeast Park | 2026 | partial year, to 2026-11-18 | 10 | 99 | 2 | 20 | yes |
| Northrop | 2023 |  | 3 | 92 | 2 | 66.7 | yes |
| Northrop | 2024 |  | 6 | 94 | 5 | 83.3 | yes |
| Northrop | 2025 |  | 8 | 97 | 3 | 37.5 | yes |
| Northrop | 2026 | partial year, to 2026-11-18 | 4 | 98 | 1 | 25 | yes |
| Page | 2023 |  | 1 | 94 | 0 | 0 | yes |
| Page | 2024 |  | 1 | 76 | 1 | 100 | yes |
| Page | 2025 |  | 1 | 96 | 0 | 0 | yes |
| Page | 2026 | partial year, to 2026-11-18 | 1 | 100 | 0 | 0 | yes |
| Phillips West | 2023 |  | 10 | 96 | 4 | 40 | yes |
| Phillips West | 2024 |  | 10 | 96 | 5 | 50 | yes |
| Phillips West | 2025 |  | 12 | 96 | 8 | 66.7 | yes |
| Phillips West | 2026 | partial year, to 2026-11-18 | 10 | 95 | 5 | 50 | yes |
| Powderhorn Park | 2023 |  | 24 | 94 | 14 | 58.3 | yes |
| Powderhorn Park | 2024 |  | 26 | 96 | 18 | 69.2 | yes |
| Powderhorn Park | 2025 |  | 31 | 94 | 24 | 77.4 |  |
| Powderhorn Park | 2026 | partial year, to 2026-11-18 | 25 | 92 | 15 | 60 | yes |
| Prospect Park - East River Road | 2023 |  | 25 | 94 | 15 | 60 | yes |
| Prospect Park - East River Road | 2024 |  | 33 | 90 | 27 | 81.8 |  |
| Prospect Park - East River Road | 2025 |  | 38 | 88 | 33 | 86.8 |  |
| Prospect Park - East River Road | 2026 | partial year, to 2026-11-18 | 40 | 94 | 28 | 70 |  |
| Seward | 2023 |  | 13 | 94 | 11 | 84.6 | yes |
| Seward | 2024 |  | 19 | 98 | 7 | 36.8 | yes |
| Seward | 2025 |  | 18 | 96 | 10 | 55.6 | yes |
| Seward | 2026 | partial year, to 2026-11-18 | 16 | 99 | 7 | 43.8 | yes |
| Sheridan | 2023 |  | 14 | 100 | 2 | 14.3 | yes |
| Sheridan | 2024 |  | 12 | 96 | 6 | 50 | yes |
| Sheridan | 2025 |  | 15 | 96 | 9 | 60 | yes |
| Sheridan | 2026 | partial year, to 2026-11-18 | 17 | 100 | 6 | 35.3 | yes |
| Shingle Creek | 2025 |  | 1 | 100 | 0 | 0 | yes |
| South Uptown | 2023 |  | 9 | 94 | 7 | 77.8 | yes |
| South Uptown | 2024 |  | 8 | 92 | 7 | 87.5 | yes |
| South Uptown | 2025 |  | 14 | 94 | 11 | 78.6 | yes |
| South Uptown | 2026 | partial year, to 2026-11-18 | 13 | 92 | 13 | 100 | yes |
| St. Anthony East | 2023 |  | 5 | 96 | 2 | 40 | yes |
| St. Anthony East | 2024 |  | 4 | 95 | 2 | 50 | yes |
| St. Anthony East | 2025 |  | 4 | 94 | 2 | 50 | yes |
| St. Anthony East | 2026 | partial year, to 2026-11-18 | 3 | 90 | 2 | 66.7 | yes |
| St. Anthony West | 2023 |  | 5 | 96 | 4 | 80 | yes |
| St. Anthony West | 2024 |  | 5 | 98 | 1 | 20 | yes |
| St. Anthony West | 2025 |  | 7 | 98 | 3 | 42.9 | yes |
| St. Anthony West | 2026 | partial year, to 2026-11-18 | 6 | 96 | 4 | 66.7 | yes |
| Standish | 2023 |  | 13 | 96 | 6 | 46.2 | yes |
| Standish | 2024 |  | 14 | 97 | 6 | 42.9 | yes |
| Standish | 2025 |  | 15 | 98 | 3 | 20 | yes |
| Standish | 2026 | partial year, to 2026-11-18 | 14 | 97 | 7 | 50 | yes |
| Steven's Square - Loring Heights | 2023 |  | 6 | 88 | 5 | 83.3 | yes |
| Steven's Square - Loring Heights | 2024 |  | 11 | 92 | 10 | 90.9 | yes |
| Steven's Square - Loring Heights | 2025 |  | 11 | 94 | 6 | 54.5 | yes |
| Steven's Square - Loring Heights | 2026 | partial year, to 2026-11-18 | 10 | 92 | 7 | 70 | yes |
| Sumner - Glenwood | 2023 |  | 2 | 95 | 1 | 50 | yes |
| Sumner - Glenwood | 2024 |  | 1 | 88 | 1 | 100 | yes |
| Sumner - Glenwood | 2025 |  | 2 | 87 | 2 | 100 | yes |
| Sumner - Glenwood | 2026 | partial year, to 2026-11-18 | 1 | 96 | 0 | 0 | yes |
| Tangletown | 2023 |  | 11 | 96 | 7 | 63.6 | yes |
| Tangletown | 2024 |  | 14 | 94 | 11 | 78.6 | yes |
| Tangletown | 2025 |  | 15 | 94 | 9 | 60 | yes |
| Tangletown | 2026 | partial year, to 2026-11-18 | 15 | 96 | 8 | 53.3 | yes |
| University of Minnesota | 2023 |  | 13 | 94 | 9 | 69.2 | yes |
| University of Minnesota | 2024 |  | 13 | 94 | 9 | 69.2 | yes |
| University of Minnesota | 2025 |  | 15 | 94 | 8 | 53.3 | yes |
| University of Minnesota | 2026 | partial year, to 2026-11-18 | 14 | 92 | 9 | 64.3 | yes |
| Ventura Village | 2023 |  | 15 | 92 | 11 | 73.3 | yes |
| Ventura Village | 2024 |  | 14 | 91 | 8 | 57.1 | yes |
| Ventura Village | 2025 |  | 22 | 94 | 16 | 72.7 | yes |
| Ventura Village | 2026 | partial year, to 2026-11-18 | 18 | 96 | 10 | 55.6 | yes |
| Victory | 2023 |  | 3 | 96 | 2 | 66.7 | yes |
| Victory | 2024 |  | 3 | 96 | 1 | 33.3 | yes |
| Victory | 2025 |  | 1 | 100 | 0 | 0 | yes |
| Victory | 2026 | partial year, to 2026-11-18 | 3 | 96 | 2 | 66.7 | yes |
| Waite Park | 2023 |  | 2 | 100 | 0 | 0 | yes |
| Waite Park | 2024 |  | 2 | 94 | 2 | 100 | yes |
| Waite Park | 2025 |  | 2 | 98 | 1 | 50 | yes |
| Waite Park | 2026 | partial year, to 2026-11-18 | 2 | 100 | 0 | 0 | yes |
| Webber - Camden | 2023 |  | 6 | 94 | 5 | 83.3 | yes |
| Webber - Camden | 2024 |  | 8 | 92 | 6 | 75 | yes |
| Webber - Camden | 2025 |  | 10 | 92 | 8 | 80 | yes |
| Webber - Camden | 2026 | partial year, to 2026-11-18 | 6 | 88 | 5 | 83.3 | yes |
| Wenonah | 2023 |  | 1 | 92 | 1 | 100 | yes |
| Wenonah | 2024 |  | 3 | 98 | 1 | 33.3 | yes |
| Wenonah | 2025 |  | 2 | 99 | 0 | 0 | yes |
| Wenonah | 2026 | partial year, to 2026-11-18 | 4 | 96 | 2 | 50 | yes |
| West Maka Ska | 2023 |  | 7 | 94 | 5 | 71.4 | yes |
| West Maka Ska | 2024 |  | 7 | 96 | 4 | 57.1 | yes |
| West Maka Ska | 2025 |  | 9 | 98 | 4 | 44.4 | yes |
| West Maka Ska | 2026 | partial year, to 2026-11-18 | 9 | 98 | 1 | 11.1 | yes |
| Whittier | 2023 |  | 59 | 92 | 45 | 76.3 |  |
| Whittier | 2024 |  | 65 | 96 | 43 | 66.2 |  |
| Whittier | 2025 |  | 98 | 96 | 64 | 65.3 |  |
| Whittier | 2026 | partial year, to 2026-11-18 | 96 | 96 | 57 | 59.4 |  |
| Willard - Hay | 2023 |  | 3 | 88 | 3 | 100 | yes |
| Willard - Hay | 2024 |  | 2 | 84 | 2 | 100 | yes |
| Willard - Hay | 2025 |  | 3 | 94 | 2 | 66.7 | yes |
| Willard - Hay | 2026 | partial year, to 2026-11-18 | 4 | 94 | 2 | 50 | yes |
| Windom | 2023 |  | 9 | 88 | 7 | 77.8 | yes |
| Windom | 2024 |  | 8 | 97 | 3 | 37.5 | yes |
| Windom | 2025 |  | 9 | 94 | 4 | 44.4 | yes |
| Windom | 2026 | partial year, to 2026-11-18 | 10 | 92 | 8 | 80 | yes |
| Windom Park | 2023 |  | 9 | 94 | 7 | 77.8 | yes |
| Windom Park | 2024 |  | 8 | 96 | 5 | 62.5 | yes |
| Windom Park | 2025 |  | 11 | 94 | 7 | 63.6 | yes |
| Windom Park | 2026 | partial year, to 2026-11-18 | 12 | 98 | 4 | 33.3 | yes |

## Q12  Share with a Priority 1 violation, by neighborhood and previous result (combinations with no inspections are not listed)

File: `output/tables/q12_priority1_by_previous_result.csv`. 247 rows; 212 flagged as fewer than 30 rows.

| Neighborhood where the restaurant is located | prev_pass_no_p1 (no label yet) | Inspections (n) | pass_no_p1 (no label yet) = 0 (at least one Priority 1 violation) (n) | pass_no_p1 (no label yet) = 0 (at least one Priority 1 violation) (%) | Fewer than 30 rows |
|---|---|---|---|---|---|
| (no neighborhood) | Previous 0 = at least one Priority 1 violation | 39 | 31 | 79.5 |  |
| (no neighborhood) | Previous 1 = no Priority 1 violation | 24 | 10 | 41.7 | yes |
| (no neighborhood) | None: no earlier routine inspection in the data | 30 | 17 | 56.7 |  |
| Armatage | Previous 0 = at least one Priority 1 violation | 10 | 7 | 70 | yes |
| Armatage | Previous 1 = no Priority 1 violation | 6 | 0 | 0 | yes |
| Armatage | None: no earlier routine inspection in the data | 8 | 6 | 75 | yes |
| Audubon Park | Previous 0 = at least one Priority 1 violation | 11 | 5 | 45.5 | yes |
| Audubon Park | Previous 1 = no Priority 1 violation | 17 | 4 | 23.5 | yes |
| Audubon Park | None: no earlier routine inspection in the data | 13 | 7 | 53.8 | yes |
| Bancroft | None: no earlier routine inspection in the data | 1 | 0 | 0 | yes |
| Beltrami | Previous 0 = at least one Priority 1 violation | 3 | 0 | 0 | yes |
| Beltrami | Previous 1 = no Priority 1 violation | 1 | 1 | 100 | yes |
| Beltrami | None: no earlier routine inspection in the data | 2 | 2 | 100 | yes |
| Bottineau | Previous 0 = at least one Priority 1 violation | 7 | 4 | 57.1 | yes |
| Bottineau | Previous 1 = no Priority 1 violation | 2 | 2 | 100 | yes |
| Bottineau | None: no earlier routine inspection in the data | 4 | 3 | 75 | yes |
| Bryn - Mawr | Previous 0 = at least one Priority 1 violation | 6 | 4 | 66.7 | yes |
| Bryn - Mawr | Previous 1 = no Priority 1 violation | 2 | 2 | 100 | yes |
| Bryn - Mawr | None: no earlier routine inspection in the data | 3 | 1 | 33.3 | yes |
| Camden Industrial | Previous 0 = at least one Priority 1 violation | 3 | 3 | 100 | yes |
| Camden Industrial | None: no earlier routine inspection in the data | 2 | 2 | 100 | yes |
| Cedar - Isles - Dean | Previous 0 = at least one Priority 1 violation | 12 | 7 | 58.3 | yes |
| Cedar - Isles - Dean | Previous 1 = no Priority 1 violation | 12 | 1 | 8.3 | yes |
| Cedar - Isles - Dean | None: no earlier routine inspection in the data | 13 | 7 | 53.8 | yes |
| Cedar Riverside | Previous 0 = at least one Priority 1 violation | 47 | 32 | 68.1 |  |
| Cedar Riverside | Previous 1 = no Priority 1 violation | 35 | 15 | 42.9 |  |
| Cedar Riverside | None: no earlier routine inspection in the data | 40 | 21 | 52.5 |  |
| Central | Previous 0 = at least one Priority 1 violation | 30 | 18 | 60 |  |
| Central | Previous 1 = no Priority 1 violation | 23 | 10 | 43.5 | yes |
| Central | None: no earlier routine inspection in the data | 27 | 17 | 63 | yes |
| Cleveland | Previous 0 = at least one Priority 1 violation | 6 | 5 | 83.3 | yes |
| Cleveland | None: no earlier routine inspection in the data | 3 | 3 | 100 | yes |
| Columbia Park | Previous 0 = at least one Priority 1 violation | 2 | 1 | 50 | yes |
| Columbia Park | Previous 1 = no Priority 1 violation | 1 | 1 | 100 | yes |
| Columbia Park | None: no earlier routine inspection in the data | 1 | 0 | 0 | yes |
| Como | Previous 0 = at least one Priority 1 violation | 17 | 15 | 88.2 | yes |
| Como | Previous 1 = no Priority 1 violation | 7 | 4 | 57.1 | yes |
| Como | None: no earlier routine inspection in the data | 10 | 6 | 60 | yes |
| Cooper | Previous 0 = at least one Priority 1 violation | 10 | 6 | 60 | yes |
| Cooper | Previous 1 = no Priority 1 violation | 13 | 6 | 46.2 | yes |
| Cooper | None: no earlier routine inspection in the data | 12 | 4 | 33.3 | yes |
| Corcoran | Previous 0 = at least one Priority 1 violation | 6 | 4 | 66.7 | yes |
| Corcoran | Previous 1 = no Priority 1 violation | 7 | 2 | 28.6 | yes |
| Corcoran | None: no earlier routine inspection in the data | 6 | 2 | 33.3 | yes |
| Diamond Lake | Previous 0 = at least one Priority 1 violation | 10 | 3 | 30 | yes |
| Diamond Lake | Previous 1 = no Priority 1 violation | 6 | 3 | 50 | yes |
| Diamond Lake | None: no earlier routine inspection in the data | 6 | 5 | 83.3 | yes |
| Downtown East | Previous 0 = at least one Priority 1 violation | 39 | 34 | 87.2 |  |
| Downtown East | Previous 1 = no Priority 1 violation | 17 | 11 | 64.7 | yes |
| Downtown East | None: no earlier routine inspection in the data | 26 | 16 | 61.5 | yes |
| Downtown West | Previous 0 = at least one Priority 1 violation | 292 | 192 | 65.8 |  |
| Downtown West | Previous 1 = no Priority 1 violation | 217 | 88 | 40.6 |  |
| Downtown West | None: no earlier routine inspection in the data | 239 | 131 | 54.8 |  |
| East Bde Maka Ska | Previous 0 = at least one Priority 1 violation | 8 | 7 | 87.5 | yes |
| East Bde Maka Ska | Previous 1 = no Priority 1 violation | 1 | 1 | 100 | yes |
| East Bde Maka Ska | None: no earlier routine inspection in the data | 9 | 7 | 77.8 | yes |
| East Harriet | Previous 0 = at least one Priority 1 violation | 5 | 3 | 60 | yes |
| East Harriet | Previous 1 = no Priority 1 violation | 5 | 4 | 80 | yes |
| East Harriet | None: no earlier routine inspection in the data | 5 | 2 | 40 | yes |
| East Isles | Previous 0 = at least one Priority 1 violation | 43 | 33 | 76.7 |  |
| East Isles | Previous 1 = no Priority 1 violation | 15 | 11 | 73.3 | yes |
| East Isles | None: no earlier routine inspection in the data | 26 | 16 | 61.5 | yes |
| East Phillips | Previous 0 = at least one Priority 1 violation | 20 | 17 | 85 | yes |
| East Phillips | Previous 1 = no Priority 1 violation | 9 | 4 | 44.4 | yes |
| East Phillips | None: no earlier routine inspection in the data | 14 | 9 | 64.3 | yes |
| Elliot Park | Previous 0 = at least one Priority 1 violation | 20 | 16 | 80 | yes |
| Elliot Park | Previous 1 = no Priority 1 violation | 4 | 3 | 75 | yes |
| Elliot Park | None: no earlier routine inspection in the data | 14 | 10 | 71.4 | yes |
| Ericsson | Previous 0 = at least one Priority 1 violation | 12 | 9 | 75 | yes |
| Ericsson | Previous 1 = no Priority 1 violation | 7 | 3 | 42.9 | yes |
| Ericsson | None: no earlier routine inspection in the data | 9 | 5 | 55.6 | yes |
| Field | Previous 0 = at least one Priority 1 violation | 11 | 9 | 81.8 | yes |
| Field | Previous 1 = no Priority 1 violation | 3 | 3 | 100 | yes |
| Field | None: no earlier routine inspection in the data | 6 | 4 | 66.7 | yes |
| Folwell | Previous 0 = at least one Priority 1 violation | 5 | 5 | 100 | yes |
| Folwell | None: no earlier routine inspection in the data | 3 | 3 | 100 | yes |
| Fulton | Previous 0 = at least one Priority 1 violation | 20 | 14 | 70 | yes |
| Fulton | Previous 1 = no Priority 1 violation | 11 | 5 | 45.5 | yes |
| Fulton | None: no earlier routine inspection in the data | 15 | 11 | 73.3 | yes |
| Hale | Previous 0 = at least one Priority 1 violation | 4 | 3 | 75 | yes |
| Hale | Previous 1 = no Priority 1 violation | 8 | 1 | 12.5 | yes |
| Hale | None: no earlier routine inspection in the data | 4 | 3 | 75 | yes |
| Harrison | Previous 0 = at least one Priority 1 violation | 3 | 1 | 33.3 | yes |
| Harrison | Previous 1 = no Priority 1 violation | 6 | 1 | 16.7 | yes |
| Harrison | None: no earlier routine inspection in the data | 7 | 3 | 42.9 | yes |
| Hawthorne | Previous 0 = at least one Priority 1 violation | 23 | 17 | 73.9 | yes |
| Hawthorne | Previous 1 = no Priority 1 violation | 16 | 6 | 37.5 | yes |
| Hawthorne | None: no earlier routine inspection in the data | 21 | 13 | 61.9 | yes |
| Hiawatha | Previous 0 = at least one Priority 1 violation | 16 | 5 | 31.2 | yes |
| Hiawatha | Previous 1 = no Priority 1 violation | 23 | 10 | 43.5 | yes |
| Hiawatha | None: no earlier routine inspection in the data | 16 | 9 | 56.2 | yes |
| Holland | Previous 0 = at least one Priority 1 violation | 16 | 8 | 50 | yes |
| Holland | Previous 1 = no Priority 1 violation | 21 | 10 | 47.6 | yes |
| Holland | None: no earlier routine inspection in the data | 17 | 7 | 41.2 | yes |
| Howe | Previous 0 = at least one Priority 1 violation | 9 | 2 | 22.2 | yes |
| Howe | Previous 1 = no Priority 1 violation | 16 | 3 | 18.8 | yes |
| Howe | None: no earlier routine inspection in the data | 12 | 5 | 41.7 | yes |
| Jordan | Previous 0 = at least one Priority 1 violation | 6 | 5 | 83.3 | yes |
| Jordan | Previous 1 = no Priority 1 violation | 5 | 1 | 20 | yes |
| Jordan | None: no earlier routine inspection in the data | 9 | 6 | 66.7 | yes |
| Keewaydin | Previous 0 = at least one Priority 1 violation | 4 | 0 | 0 | yes |
| Keewaydin | Previous 1 = no Priority 1 violation | 7 | 4 | 57.1 | yes |
| Keewaydin | None: no earlier routine inspection in the data | 4 | 3 | 75 | yes |
| Kenny | Previous 0 = at least one Priority 1 violation | 1 | 0 | 0 | yes |
| Kenny | Previous 1 = no Priority 1 violation | 1 | 0 | 0 | yes |
| Kenny | None: no earlier routine inspection in the data | 1 | 1 | 100 | yes |
| Kenwood | Previous 0 = at least one Priority 1 violation | 2 | 2 | 100 | yes |
| Kenwood | Previous 1 = no Priority 1 violation | 1 | 1 | 100 | yes |
| Kenwood | None: no earlier routine inspection in the data | 1 | 0 | 0 | yes |
| King Field | Previous 0 = at least one Priority 1 violation | 33 | 23 | 69.7 |  |
| King Field | Previous 1 = no Priority 1 violation | 15 | 9 | 60 | yes |
| King Field | None: no earlier routine inspection in the data | 26 | 17 | 65.4 | yes |
| Lind - Bohanon | Previous 0 = at least one Priority 1 violation | 8 | 8 | 100 | yes |
| Lind - Bohanon | None: no earlier routine inspection in the data | 4 | 4 | 100 | yes |
| Linden Hills | Previous 0 = at least one Priority 1 violation | 22 | 9 | 40.9 | yes |
| Linden Hills | Previous 1 = no Priority 1 violation | 27 | 7 | 25.9 | yes |
| Linden Hills | None: no earlier routine inspection in the data | 21 | 12 | 57.1 | yes |
| Logan Park | Previous 0 = at least one Priority 1 violation | 14 | 9 | 64.3 | yes |
| Logan Park | Previous 1 = no Priority 1 violation | 13 | 2 | 15.4 | yes |
| Logan Park | None: no earlier routine inspection in the data | 12 | 7 | 58.3 | yes |
| Longfellow | Previous 0 = at least one Priority 1 violation | 20 | 8 | 40 | yes |
| Longfellow | Previous 1 = no Priority 1 violation | 27 | 6 | 22.2 | yes |
| Longfellow | None: no earlier routine inspection in the data | 21 | 12 | 57.1 | yes |
| Loring Park | Previous 0 = at least one Priority 1 violation | 38 | 25 | 65.8 |  |
| Loring Park | Previous 1 = no Priority 1 violation | 28 | 10 | 35.7 | yes |
| Loring Park | None: no earlier routine inspection in the data | 28 | 17 | 60.7 | yes |
| Lowry Hill | Previous 0 = at least one Priority 1 violation | 1 | 0 | 0 | yes |
| Lowry Hill | Previous 1 = no Priority 1 violation | 8 | 1 | 12.5 | yes |
| Lowry Hill | None: no earlier routine inspection in the data | 4 | 1 | 25 | yes |
| Lowry Hill East | Previous 0 = at least one Priority 1 violation | 52 | 41 | 78.8 |  |
| Lowry Hill East | Previous 1 = no Priority 1 violation | 28 | 15 | 53.6 | yes |
| Lowry Hill East | None: no earlier routine inspection in the data | 49 | 29 | 59.2 |  |
| Lyndale | Previous 0 = at least one Priority 1 violation | 47 | 38 | 80.9 |  |
| Lyndale | Previous 1 = no Priority 1 violation | 10 | 5 | 50 | yes |
| Lyndale | None: no earlier routine inspection in the data | 26 | 20 | 76.9 | yes |
| Lynnhurst | Previous 0 = at least one Priority 1 violation | 9 | 7 | 77.8 | yes |
| Lynnhurst | Previous 1 = no Priority 1 violation | 3 | 3 | 100 | yes |
| Lynnhurst | None: no earlier routine inspection in the data | 7 | 4 | 57.1 | yes |
| Marcy Holmes | Previous 0 = at least one Priority 1 violation | 78 | 59 | 75.6 |  |
| Marcy Holmes | Previous 1 = no Priority 1 violation | 41 | 18 | 43.9 |  |
| Marcy Holmes | None: no earlier routine inspection in the data | 60 | 36 | 60 |  |
| Marshall Terrace | Previous 0 = at least one Priority 1 violation | 2 | 0 | 0 | yes |
| Marshall Terrace | Previous 1 = no Priority 1 violation | 4 | 1 | 25 | yes |
| Marshall Terrace | None: no earlier routine inspection in the data | 3 | 2 | 66.7 | yes |
| McKinley | Previous 0 = at least one Priority 1 violation | 5 | 5 | 100 | yes |
| McKinley | Previous 1 = no Priority 1 violation | 2 | 2 | 100 | yes |
| McKinley | None: no earlier routine inspection in the data | 5 | 3 | 60 | yes |
| Mid - City Industrial | Previous 0 = at least one Priority 1 violation | 14 | 9 | 64.3 | yes |
| Mid - City Industrial | Previous 1 = no Priority 1 violation | 8 | 5 | 62.5 | yes |
| Mid - City Industrial | None: no earlier routine inspection in the data | 10 | 5 | 50 | yes |
| Midtown Phillips | Previous 0 = at least one Priority 1 violation | 32 | 19 | 59.4 |  |
| Midtown Phillips | Previous 1 = no Priority 1 violation | 29 | 10 | 34.5 | yes |
| Midtown Phillips | None: no earlier routine inspection in the data | 33 | 18 | 54.5 |  |
| Minnehaha | Previous 0 = at least one Priority 1 violation | 13 | 6 | 46.2 | yes |
| Minnehaha | Previous 1 = no Priority 1 violation | 11 | 3 | 27.3 | yes |
| Minnehaha | None: no earlier routine inspection in the data | 9 | 6 | 66.7 | yes |
| Morris Park | Previous 0 = at least one Priority 1 violation | 3 | 1 | 33.3 | yes |
| Morris Park | Previous 1 = no Priority 1 violation | 3 | 2 | 66.7 | yes |
| Morris Park | None: no earlier routine inspection in the data | 2 | 1 | 50 | yes |
| Near - North | Previous 0 = at least one Priority 1 violation | 23 | 17 | 73.9 | yes |
| Near - North | Previous 1 = no Priority 1 violation | 8 | 0 | 0 | yes |
| Near - North | None: no earlier routine inspection in the data | 16 | 14 | 87.5 | yes |
| Nicollet Island - East Bank | Previous 0 = at least one Priority 1 violation | 51 | 32 | 62.7 |  |
| Nicollet Island - East Bank | Previous 1 = no Priority 1 violation | 39 | 16 | 41 |  |
| Nicollet Island - East Bank | None: no earlier routine inspection in the data | 42 | 25 | 59.5 |  |
| North Loop | Previous 0 = at least one Priority 1 violation | 99 | 72 | 72.7 |  |
| North Loop | Previous 1 = no Priority 1 violation | 49 | 27 | 55.1 |  |
| North Loop | None: no earlier routine inspection in the data | 74 | 50 | 67.6 |  |
| Northeast Park | Previous 0 = at least one Priority 1 violation | 5 | 0 | 0 | yes |
| Northeast Park | Previous 1 = no Priority 1 violation | 18 | 5 | 27.8 | yes |
| Northeast Park | None: no earlier routine inspection in the data | 13 | 2 | 15.4 | yes |
| Northrop | Previous 0 = at least one Priority 1 violation | 9 | 5 | 55.6 | yes |
| Northrop | Previous 1 = no Priority 1 violation | 3 | 1 | 33.3 | yes |
| Northrop | None: no earlier routine inspection in the data | 9 | 5 | 55.6 | yes |
| Page | Previous 0 = at least one Priority 1 violation | 1 | 0 | 0 | yes |
| Page | Previous 1 = no Priority 1 violation | 2 | 1 | 50 | yes |
| Page | None: no earlier routine inspection in the data | 1 | 0 | 0 | yes |
| Phillips West | Previous 0 = at least one Priority 1 violation | 14 | 9 | 64.3 | yes |
| Phillips West | Previous 1 = no Priority 1 violation | 14 | 6 | 42.9 | yes |
| Phillips West | None: no earlier routine inspection in the data | 14 | 7 | 50 | yes |
| Powderhorn Park | Previous 0 = at least one Priority 1 violation | 50 | 38 | 76 |  |
| Powderhorn Park | Previous 1 = no Priority 1 violation | 25 | 12 | 48 | yes |
| Powderhorn Park | None: no earlier routine inspection in the data | 31 | 21 | 67.7 |  |
| Prospect Park - East River Road | Previous 0 = at least one Priority 1 violation | 68 | 53 | 77.9 |  |
| Prospect Park - East River Road | Previous 1 = no Priority 1 violation | 19 | 14 | 73.7 | yes |
| Prospect Park - East River Road | None: no earlier routine inspection in the data | 49 | 36 | 73.5 |  |
| Seward | Previous 0 = at least one Priority 1 violation | 25 | 10 | 40 | yes |
| Seward | Previous 1 = no Priority 1 violation | 17 | 10 | 58.8 | yes |
| Seward | None: no earlier routine inspection in the data | 24 | 15 | 62.5 | yes |
| Sheridan | Previous 0 = at least one Priority 1 violation | 16 | 12 | 75 | yes |
| Sheridan | Previous 1 = no Priority 1 violation | 23 | 4 | 17.4 | yes |
| Sheridan | None: no earlier routine inspection in the data | 19 | 7 | 36.8 | yes |
| Shingle Creek | None: no earlier routine inspection in the data | 1 | 0 | 0 | yes |
| South Uptown | Previous 0 = at least one Priority 1 violation | 22 | 20 | 90.9 | yes |
| South Uptown | Previous 1 = no Priority 1 violation | 5 | 5 | 100 | yes |
| South Uptown | None: no earlier routine inspection in the data | 17 | 13 | 76.5 | yes |
| St. Anthony East | Previous 0 = at least one Priority 1 violation | 6 | 4 | 66.7 | yes |
| St. Anthony East | Previous 1 = no Priority 1 violation | 6 | 3 | 50 | yes |
| St. Anthony East | None: no earlier routine inspection in the data | 4 | 1 | 25 | yes |
| St. Anthony West | Previous 0 = at least one Priority 1 violation | 8 | 4 | 50 | yes |
| St. Anthony West | Previous 1 = no Priority 1 violation | 8 | 4 | 50 | yes |
| St. Anthony West | None: no earlier routine inspection in the data | 7 | 4 | 57.1 | yes |
| Standish | Previous 0 = at least one Priority 1 violation | 14 | 7 | 50 | yes |
| Standish | Previous 1 = no Priority 1 violation | 26 | 7 | 26.9 | yes |
| Standish | None: no earlier routine inspection in the data | 16 | 8 | 50 | yes |
| Steven's Square - Loring Heights | Previous 0 = at least one Priority 1 violation | 20 | 15 | 75 | yes |
| Steven's Square - Loring Heights | Previous 1 = no Priority 1 violation | 5 | 2 | 40 | yes |
| Steven's Square - Loring Heights | None: no earlier routine inspection in the data | 13 | 11 | 84.6 | yes |
| Sumner - Glenwood | Previous 0 = at least one Priority 1 violation | 3 | 2 | 66.7 | yes |
| Sumner - Glenwood | Previous 1 = no Priority 1 violation | 1 | 1 | 100 | yes |
| Sumner - Glenwood | None: no earlier routine inspection in the data | 2 | 1 | 50 | yes |
| Tangletown | Previous 0 = at least one Priority 1 violation | 24 | 17 | 70.8 | yes |
| Tangletown | Previous 1 = no Priority 1 violation | 12 | 4 | 33.3 | yes |
| Tangletown | None: no earlier routine inspection in the data | 19 | 14 | 73.7 | yes |
| University of Minnesota | Previous 0 = at least one Priority 1 violation | 22 | 14 | 63.6 | yes |
| University of Minnesota | Previous 1 = no Priority 1 violation | 13 | 7 | 53.8 | yes |
| University of Minnesota | None: no earlier routine inspection in the data | 20 | 14 | 70 | yes |
| Ventura Village | Previous 0 = at least one Priority 1 violation | 33 | 20 | 60.6 |  |
| Ventura Village | Previous 1 = no Priority 1 violation | 13 | 7 | 53.8 | yes |
| Ventura Village | None: no earlier routine inspection in the data | 23 | 18 | 78.3 | yes |
| Victory | Previous 0 = at least one Priority 1 violation | 3 | 1 | 33.3 | yes |
| Victory | Previous 1 = no Priority 1 violation | 4 | 2 | 50 | yes |
| Victory | None: no earlier routine inspection in the data | 3 | 2 | 66.7 | yes |
| Waite Park | Previous 0 = at least one Priority 1 violation | 3 | 1 | 33.3 | yes |
| Waite Park | Previous 1 = no Priority 1 violation | 3 | 2 | 66.7 | yes |
| Waite Park | None: no earlier routine inspection in the data | 2 | 0 | 0 | yes |
| Webber - Camden | Previous 0 = at least one Priority 1 violation | 16 | 14 | 87.5 | yes |
| Webber - Camden | Previous 1 = no Priority 1 violation | 4 | 2 | 50 | yes |
| Webber - Camden | None: no earlier routine inspection in the data | 10 | 8 | 80 | yes |
| Wenonah | Previous 0 = at least one Priority 1 violation | 2 | 1 | 50 | yes |
| Wenonah | Previous 1 = no Priority 1 violation | 4 | 2 | 50 | yes |
| Wenonah | None: no earlier routine inspection in the data | 4 | 1 | 25 | yes |
| West Maka Ska | Previous 0 = at least one Priority 1 violation | 12 | 6 | 50 | yes |
| West Maka Ska | Previous 1 = no Priority 1 violation | 10 | 1 | 10 | yes |
| West Maka Ska | None: no earlier routine inspection in the data | 10 | 7 | 70 | yes |
| Whittier | Previous 0 = at least one Priority 1 violation | 135 | 94 | 69.6 |  |
| Whittier | Previous 1 = no Priority 1 violation | 59 | 25 | 42.4 |  |
| Whittier | None: no earlier routine inspection in the data | 124 | 90 | 72.6 |  |
| Willard - Hay | Previous 0 = at least one Priority 1 violation | 5 | 4 | 80 | yes |
| Willard - Hay | Previous 1 = no Priority 1 violation | 1 | 1 | 100 | yes |
| Willard - Hay | None: no earlier routine inspection in the data | 6 | 4 | 66.7 | yes |
| Windom | Previous 0 = at least one Priority 1 violation | 14 | 6 | 42.9 | yes |
| Windom | Previous 1 = no Priority 1 violation | 11 | 8 | 72.7 | yes |
| Windom | None: no earlier routine inspection in the data | 11 | 8 | 72.7 | yes |
| Windom Park | Previous 0 = at least one Priority 1 violation | 19 | 11 | 57.9 | yes |
| Windom Park | Previous 1 = no Priority 1 violation | 9 | 3 | 33.3 | yes |
| Windom Park | None: no earlier routine inspection in the data | 12 | 9 | 75 | yes |
