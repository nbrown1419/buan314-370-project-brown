# Interactive report plan (docs/index.html)

**Status:** plan written 2026-12-07. On 2026-12-18 `docs/index.html` was rewritten by hand with every section of the static report, a table of contents and a labeled placeholder for each figure, table and the explorer; no view is drawn yet. The earlier figure 5 (prompt-log row 82) is in git history (commit d931987). The page's data are written into it by `scripts/17_interactive_data.R`, and its colors by `scripts/09_report_data.R`.

**Numbering:** the page uses the static report's figure numbers (Figures 1-5 in the text, 6-14 in Appendix D). The "Figure 1 ... Figure 10" rows below are the analysis figures (`fig01` ... `fig10`).

**Reader:** a City of Minneapolis Health Department environmental health operations manager (problem statement in `documentation/eda_plan.md`).

**Rules this plan follows (CLAUDE.md and the course brief):**
- The page shows the same visualizations as the LaTeX report. Each one is rebuilt in the page's own CSS and JavaScript, with no images and no web libraries.
- At least three views are interactive. This plan makes nine interactive, the ones the analyst chose: figures 1, 2, 3, 5, 6, 7, 8, 9 and 10.
- The page has one explorer in which two controls change a chart and a summary number and table.
- Each view uses at most about 5,000 data points.
- All data come from the processed data (`data/processed/restaurant_inspections.rds`, 4,663 rows, one per routine inspection) or from the `output/tables/fig*` tables made from it by `scripts/08_figures.R`. A numbered script (`scripts/09_report_data.R`) writes the data into the page, as it already does for figure 5.

## One row per view

"Points" is the largest number of marks or values the view draws at once.

| View | Sub-question | Static or interactive | What the reader can do | What changes on screen | Data it needs | Points |
|---|---|---|---|---|---|---|
| Figure 1: score distribution (histogram) | 1. How are scores distributed? | Interactive | Hover over a bar | A box shows the score, the number of inspections with it, its share of 4,663, and the number and share scoring at or below it; the bar is outlined | `output/tables/fig01_score_distribution_bins.csv` (one row per score that occurs) and `fig01_score_distribution_summary.csv` (mean, median, quartiles for the caption) | 28 bars |
| Figure 2: inspections and restaurants per neighborhood (bars with dots) | 2. How many inspections and restaurants does each neighborhood have? | Interactive | Hover over a row; switch the order between "most inspections first" and "A to Z" | Hover: a box shows inspections, distinct restaurants, inspections per restaurant and rank. Order switch: the 85 rows re-sort and redraw | `output/tables/fig02_inspections_per_neighborhood.csv` (85 rows: 84 neighborhoods plus no neighborhood) | 85 bars + 85 dots |
| Figure 3: Priority 1 violations per inspection (bars) | 3. What share has at least one Priority 1 violation, and how many do inspections have? | Interactive | Hover over a bar | A box shows the number of Priority 1 violations, inspections, share of 4,663, and the share with that many or more | `output/tables/fig03_priority1_count.csv` (9 rows: 0 to 8 violations) | 9 bars |
| Figure 4: risk levels (bars) | 4. How are inspections spread across risk levels? | Static | Read only | Nothing | `output/tables/fig04_risk_level.csv` (3 rows) | 3 bars |
| Figure 5: score by neighborhood (box plots) | 5. How do scores vary across neighborhoods? | Interactive (built) | Hover over a dot or a row; tick "Show every inspection as a dot" | Dot: that inspection's score, restaurant ID, date, Priority 1 count, risk level and the restaurant's other inspections; the restaurant's other dots turn orange. Row: n, median, mean, middle half, range, rank. Tick box: all inspections drawn instead of the 136 outliers | All 4,663 processed rows: `neighborhood`, `score`, `facility_id`, `inspection_date`, `n_priority1`, `risk_level`; plus `output/tables/fig05_score_by_neighborhood.csv` (85 rows) | 4,613 dots at most (the 50 scores below 70 are off the axis, as in the static figure) |
| Figure 6: share with a Priority 1 violation by neighborhood (scatter plot) | 6. Which neighborhoods have the highest share? | Interactive | Hover over any point; type or pick a neighborhood name | Hover: a box shows the name, "k of n" and the share. Name pick: that point is outlined and labelled, and the others fade | `output/tables/fig06_priority1_share_by_neighborhood.csv` (85 rows) | 85 points |
| Figure 7: risk-level mix by neighborhood (100% stacked bars) | 7. Do neighborhoods differ in their risk-level mix? | Interactive | Hover over a bar segment; click a risk level in the legend to sort by it | Hover: a box shows the neighborhood, the level, its count and share, and the row total. Legend click: the rows re-sort by the share at that level (the static figure sorts by Level 2 + 3) | `output/tables/fig07_risk_level_by_neighborhood.csv` (85 rows x 3 levels) | 255 segments |
| Figure 8: score by Priority 1 result (back-to-back bars) | 8. How closely do scores line up with the Priority 1 result? | Interactive | Hover over a bar | A box shows the score row, the number of inspections in each group at that score, and each group's share at or above it | `output/tables/fig08_score_by_priority1_result_counts.csv` (17 score rows x 2 groups = 34 rows) and `fig08_score_by_priority1_result.csv` (2 rows: medians and means) | 34 bars |
| Figure 9: neighborhoods against the city, by year (dot plot) | 9. Do the same neighborhoods stand out every year? | Interactive | Hover over a dot; click a year in the legend to show only that year | Hover: a box shows the year, "k of n", the share, the city share that year and the difference. Year click: the other years' dots fade | `output/tables/fig09_neighborhood_by_year.csv` (333 neighborhood-year rows; 47 neighborhoods x 4 years = 188 drawn) and its summary table (the four city shares) | 188 dots |
| Figure 10: Priority 1 result by previous result (paired dot plot) | 10. Do restaurants with a previous Priority 1 violation have one again? | Interactive | Hover over a row; tick "Show small neighborhoods one by one" | Hover: a box shows both shares with "k of n", the gap and the no-earlier-inspection count. Tick box: the pooled row is replaced by the 53 neighborhoods with fewer than 30 inspections, each on its own row | `output/tables/fig10_priority1_by_previous_result.csv` (83 rows: 82 neighborhoods plus no neighborhood) and `fig10_priority1_by_previous_result_summary.csv` (all-neighborhoods and pooled rows) | 84 rows x 3 marks = 252 at most |
| Correlation heat map (`output/figures/corr_heatmap.png`, from `06_explore.R`) | None (exploration check, not a sub-question) | Static (included: analyst's decision, 2026-12-07) | Read only | Nothing | `output/tables/corr_matrix.csv` (13 x 13 matrix of the numeric variables) | 169 cells |
| **Explorer:** neighborhoods against the city, by year and size | 6 and 9 (problem statement part C: "whether certain neighborhoods pose a higher health risk") | Interactive (not in the LaTeX report; the course requires it) | Two controls, described below | A ranked chart and a summary number and table, described below | Processed rows, all 4,663: `neighborhood`, `year`, `pass_no_p1`, `score` | 85 rows drawn at most, computed from 4,663 rows |

### The explorer

- **Control 1: Year.** A drop-down list: All years, 2023, 2024, 2025, "2026 (partial year, to 18 November)". **Starting value: All years.**
- **Control 2: Minimum inspections for a neighborhood to be shown.** A slider from 1 to 100, in steps of 1. **Starting value: 30**, the cut-off used in figures 5 to 10.
- **Chart that changes.** A horizontal dot chart with one row per neighborhood that meets the minimum in the chosen year. Each row shows the share of inspections with at least one Priority 1 violation, ranked from highest to lowest and labelled "k of n". A vertical line marks the city share for the chosen year. The no-neighborhood row is shown last and not ranked, as decided on 2026-12-06.
- **Summary number that updates:** "Showing X of 84 neighborhoods: Y of Z inspections in [year] (P%)". Below it, the city share for that year as "k of n (p%)".
- **Summary table that updates:** the five highest and five lowest neighborhoods shown. Columns: neighborhood, inspections, with a Priority 1 violation, share, median score.
- **Why it needs only these rows:** every number above is a count, share or median of `pass_no_p1` and `score` within a neighborhood and a year. The page computes them from the 4,663 rows, so no summary table and no sample is needed.

## Size check (at most about 5,000 points per view)

Every view stays under the limit using the full data:
- The largest are figure 5 with "every inspection" ticked (4,613 dots) and the explorer (4,663 rows read, at most 85 rows drawn).
- No view needs a sample, and nothing is lost.
- Figure 5 leaves out 50 dots: the scores below 70, which also sit off the axis in the static figure. They are counted in each row label and still used in every box.

## Why each view is interactive

One sentence per view. **Flagged** marks a view where the same thing could be shown about as well without the interaction.

| View | Reason for the interaction | Flag |
|---|---|---|
| Figure 1 | Hovering gives the exact count and the "at or below" share for any of the 28 scores, which the static figure gives only for 100 and the summary numbers. | **Flagged:** the manager needs the shape, the median and the share at 100, and the static figure and caption already give these. |
| Figure 2 | Hovering and the A-to-Z order let the manager find a named neighborhood among 85 and read its exact counts, which bar lengths alone do not give. | Not flagged |
| Figure 3 | Hovering gives each bar's count and the share with that many or more violations. | **Flagged:** with only 9 bars, the static figure can print every count and share on the bars. |
| Figure 5 | Hovering shows which restaurant and inspection each dot is, and whether a neighborhood's low scores come from one restaurant or several. | Not flagged |
| Figure 6 | Hovering and the name pick identify any of the 85 points, while the static figure can label only 10 without overlap. | Not flagged |
| Figure 7 | Sorting by any risk level shows the ranking for Level 1 or Level 3, which a stacked bar sorted by Level 2 + 3 hides. Hovering gives the counts of the middle segment, which is hard to measure by eye. | Not flagged |
| Figure 8 | Hovering gives each group's count and cumulative share at any score. | **Flagged:** the static figure already prints every count on its bars, and the notes give the key cut (98 and above). |
| Figure 9 | Hovering shows the yearly "k of n" behind each of 188 dots, and the year filter separates four overlapping colors that are hard to tell apart on one row. | Not flagged |
| Figure 10 | The tick box shows the 53 small neighborhoods one by one, which the static figure pools into one row. | **Flagged for hover only:** the static figure already prints both counts and the gap in columns. The tick box is what justifies the interaction. |
| Explorer | The manager can see whether the same neighborhoods stay at the top when the year or the size cut-off changes, which no single static figure can show. | Not flagged |

## Check that no report figure is missing

- **No LaTeX source to check against yet.** `report/static/` is empty: there are no `.tex` files and no `\includegraphics` lines. I checked the plan against the finished figures in `output/figures/` instead.
- **Covered:** every figure `08_figures.R` saves, figures 1 to 10, has a row above.
- **Two other images:**
  - `style_sample.png` is a style test, not a report figure.
  - `corr_heatmap.png` (from `06_explore.R`) is in the report, static (analyst's decision, 2026-12-07). It must also be in the LaTeX report, since the page shows the same visualizations.
- **When the LaTeX source exists,** compare its `\includegraphics` lines with this table again.
