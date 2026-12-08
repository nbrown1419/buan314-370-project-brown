# Exploratory data analysis plan

**Problem statement (descriptive):** A City of Minneapolis Health Department environmental health operations manager needs to see how routine restaurant inspection scores vary across Minneapolis neighborhoods, to understand whether certain neighborhoods pose a higher health risk than others.

**Data:** `data/processed/restaurant_inspections.rds`, with 4,663 routine restaurant inspections from 2023-01-03 to 2026-11-18. Variable definitions are in `documentation/codebook.md`.

**Status:** 10 sub-questions approved by the analyst (2026-12-06). Summary tables are produced by `scripts/06_explore.R` in `output/tables/` (`q01` to `q10`, with sub-question 3 in two parts, `q03a` and `q03b`). The analyst fills in the last two columns.

## Sub-questions

| # | Sub-question | Variables involved | Summary or comparison that would answer it | Chart form | What I expect | What I found |
|---|---|---|---|---|---|---|
| 1 | How are routine inspection scores distributed? | `score` | Count, mean, median, quartiles, minimum and maximum of `score`, plus the count and share of inspections scoring 100 (n = 4,663) | Histogram of `score` (1-point bins) | Strongly left-skewed with a mean around the low to mid 90s, a slightly higher median, and a spike at 100 | Mean inspection score - 93.08; median inspection score 94. |
| 2 | How many routine inspections and restaurants does each neighborhood have? | `neighborhood`, `facility_id` | Per neighborhood: number of inspections and number of distinct restaurants | Horizontal bar chart of inspections per neighborhood, sorted | Hundreds of inspections in heavily concentrated, high-density areas, and significantly less inspections in residential areas. | Same as "what I expect" |
| 3 | What share of routine inspections found at least one Priority 1 violation, and how many Priority 1 violations do inspections have? | `pass_no_p1`, `n_priority1` | Count and share of inspections with `pass_no_p1` = 0 and = 1; counts of inspections with 0, 1, 2, ... Priority 1 violations | Bar chart of counts by `n_priority1` | 60-75% of inspections result in no Priority 1 violations, and 25-40% of inspections result in at least one Priority 1 violation. | 2,751 inspections with at least one Priority 1 violation (59%) and 1,912 inspections with no Priority 1 violation (41%). |
| 4 | How are the inspections spread across the city's facility risk levels? | `risk_level` | Count and share of inspections at risk level 1, 2 and 3 | Bar chart of counts by risk level | Most risk levels reside in Levels 1 and 2. | 3,848 of inspections with a Facility Risk Level 1 (82.5%), 707 of inspections with a Facility Risk Level 2 (15.2%), and 108 inspections with a Facility Risk Level 3 (2.3%). |
| 5 | How do routine inspection scores vary across neighborhoods? | `score`, `neighborhood` | Per neighborhood: n, median, mean and interquartile range of `score`, ranked by median | Box plot for each neighborhood, sorted by median, with n shown | Potential differences in medians with less outliers in high-volume establishments. | Neighborhoods ranked in the top 5 and and bottom 8 have less inspections, and everything between that shows consistent high inspection numbers, with the exception of some outliers. |
| 6 | Which neighborhoods have the highest share of inspections with at least one Priority 1 violation? | `pass_no_p1`, `neighborhood` | Per neighborhood: count and share of inspections with `pass_no_p1` = 0, with n, ranked | Scatter plot of the share, with n labelled | Neighborhoods with higher restaurant volume will rank near the top. | Top 5 by share: Lind - Bohanon (12), Folwell (8), Camden Industrial (5), Cleveland (9), South Uptown (44). All of them, except for South Uptown, have fewer than 30 rows. Top 5 overall: Downtown West (748), Whittier (318), North Loop (222), Marcy Holmes (179), Prospect Park - East River Road (136). |
| 7 | Do neighborhoods differ in their mix of facility risk levels? | `risk_level`, `neighborhood` | Per neighborhood: count and share of inspections at each risk level, with n | 100% stacked bar chart, one bar per neighborhood | Neighborhoods will show noticeably different risk-level mixes depending on the foot traffic/entertainment value. | Same as "what I expect" |
| 8 | How closely do inspection scores line up with the Priority 1 result? | `score`, `pass_no_p1` | n, median, mean and quartiles of `score` for inspections with and without a Priority 1 violation; how much the two ranges overlap | Back-to-back bar chart of `score` for `pass_no_p1` = 0 and 1 | Inspections with no Priority 1 violation will have a higher median and tighter upper distribution, while those with at least one Priority 1 violation will score lower on average with a wider spread. | Same as "what I expect" |
| 9 | Do the same neighborhoods stand out in every year? | `score`, `pass_no_p1`, `neighborhood`, `year` | Per neighborhood and year: n, median `score` and share with a Priority 1 violation; 2026 marked as a partial year (to 2026-11-18) | Heatmap with neighborhoods as rows and years as columns, n shown in each cell | A few chronically high- or lower-performing neighborhoods may reoccur each year. | A few chronically high- or lower-performing neighborhoods reoccur each year. |
| 10 | Within each neighborhood, do restaurants with a Priority 1 violation at their previous routine inspection have one again? | `pass_no_p1`, `prev_pass_no_p1`, `neighborhood` | Per neighborhood: share with `pass_no_p1` = 0, split by `prev_pass_no_p1` = 0 or 1, with n in each group; the 1,555 inspections with no previous inspection are counted separately | Paired dot plot: two dots per neighborhood, one for each previous result | Restaurants with a previous Priority 1 violation will show a higher rate of a repeat Priority 1 violations than those without one. | Same as "what I expect" |

## Which part of the problem statement each sub-question serves

The statement is split into three parts:

- **A:** "routine restaurant inspection scores"
- **B:** "vary across Minneapolis neighborhoods"
- **C:** "whether certain neighborhoods pose a higher health risk than others"

| # | Part | How it traces |
|---|---|---|
| 1 | A | Describes the scores themselves before comparing them. |
| 2 | B | Shows how many inspections stand behind each neighborhood's figures. |
| 3 | C | Describes the Priority 1 measure that sub-questions 6, 8, 9 and 10 use for "health risk". |
| 4 | C | Describes the city's own risk categories. |
| 5 | A + B | Compares scores across neighborhoods (the core of the statement). |
| 6 | C | Asks which neighborhoods have a higher share of Priority 1 findings. |
| 7 | B + C | Asks whether neighborhoods differ in the kind of restaurants inspected. |
| 8 | A + C | Asks whether scores and the Priority 1 measure tell the same story about risk. |
| 9 | B + C ("certain neighborhoods") | Asks whether the neighborhoods that stand out are the same ones every year. |
| 10 | C ("pose a higher health risk") | Asks whether Priority 1 findings repeat at the same restaurants, neighborhood by neighborhood. |

**Coverage**

- **One variable:** sub-questions 1, 2, 3 and 4.
- **Two variables:** sub-questions 5, 6, 7 and 8.
- **Three variables:** sub-questions 9 and 10.
- **Time:** sub-question 9 (`year`).
- **Place:** `neighborhood` in sub-questions 2, 5, 6, 7, 9 and 10.

The data has no map coordinates, so the charts are rankings rather than maps. `ward` is available as a second place variable but is not part of the statement.

## Decisions left to the analyst

- **What counts as "health risk".** The data dictionary defines `ViolationPriority` only as "Severity of the violation". It defines `RiskLevel` as a categorization by food preparation methods that "is not determined through previous performance on inspections". The plan uses three possible measures: score, Priority 1 violations and risk level. Which measure or measures answer the statement is your decision.
- **Missing neighborhood (decided 2026-12-06).** The 93 inspections with no neighborhood are shown as their own row, "(no neighborhood)", in every neighborhood table.
- **Small neighborhoods.** You could set a minimum number of inspections a neighborhood needs before it is ranked.
- **Flagged rows.** `same_day_pair` (16), `score_mismatch` (39) and `low_inspection_id` (11) are kept in the data. They could be included as they are or shown separately.
