# Model plan (Statement 2)

**Status:** predictors chosen by the analyst on 2026-12-13. The expected directions below were written **before any model was fitted**. Both models were fitted later on 2026-12-13: `scripts/12_model_score.R` (score) and `scripts/13_model_pass.R` (pass_no_p1), with predictions for the analyst's three cases in `scripts/14_case_predictions.R`. Results are in `output/tables/model_*`.

**Models:** two ordinary linear regressions, as CLAUDE.md requires:
- **Regression model:** target `score` (inspection score, in points).
- **Classification model:** target `pass_no_p1` (1 = no Priority 1 violation). This is a linear probability model, so its fitted values are read as the chance of passing.

**Rows:** the S2 training history, the 2026 routine restaurant inspections that have a previous routine inspection: **1,087 rows** (1,084 restaurants) in `data/processed/model_training_2026.rds`, written by `scripts/11_model_data.R` (wrangling log steps 22 and 23). `prev_score` and `prev_pass_no_p1` come from the same restaurant's 2023-2025 inspections. Of the 1,242 inspections in 2026, the 155 with no previous inspection were dropped (analyst's decision, 2026-12-13).

**Evidence:** the evidence for every candidate is in `output/tables/predictor_candidates_evidence.csv` and `output/tables/corr_matrix_training_2026.csv`, both written by `scripts/10_predictor_candidates.R`.

## Predictors (the same for both models)

| Predictor | How it enters | Expected direction for `score` | Expected direction for `pass_no_p1` | Why I expect it to matter |
|---|---|---|---|---|
| `prev_score` | Number (points) | Positive | Positive | A restaurant's kitchen, staff and habits change slowly between routine inspections, so a restaurant that scored higher last time is expected to score higher and pass more often this time. |
| `prev_pass_no_p1` | 0/1 (1 = no Priority 1 violation last time) | Positive | Positive | A restaurant that avoided a Priority 1 violation at its last inspection is expected to be more likely to avoid one again, and to score higher, because the practices behind serious violations tend to persist. |
| `risk_level` | Category (1, 2, 3); Level 1 is the comparison group | Higher for Levels 2 and 3 than for Level 1 | Higher for Levels 2 and 3 than for Level 1 | The city puts full-service restaurants with the most food handling in Level 1 and very limited handling in Level 3 (data dictionary), and more handling gives more chances for violations, so scores and pass chances are expected to rise from Level 1 to Level 3. |
| `month` | Category (1 to 12); January is the comparison group | Small; if any, slightly lower in the summer months | Small; if any, slightly lower in the summer months | Busier summer trade and hot weather make cold-holding and temperature control harder, so summer inspections may score a little lower, but the 2026 evidence (r = -0.018 with score, -0.021 with pass, 1,242 rows) suggests the effect will be close to zero. |
| `ward` | Category (13 wards plus a "(no ward)" group for the 19 rows with no ward); compared with Ward 1 (the lowest ward number) | Differs by ward, with no single direction (wards have no order) | Differs by ward, with no single direction | Wards differ in the kind and density of restaurants they contain (for example, busy commercial and nightlife areas against residential ones), so average scores and pass chances are expected to differ between wards. |

## Left out by the analyst's choice

- **`neighborhood`:** it overlaps almost completely with `ward` (Cramer's V = 0.958, 1,242 rows), and only 17 of its 83 groups have 20 or more training rows.
- **Not known when the inspection is scheduled, or another version of a target:** `n_violations`, `n_priority1`, `n_priority2`, `n_priority3`, `same_day_pair`, `score_mismatch` and `low_inspection_id` (see `output/tables/predictor_candidates_excluded.csv`).

## Decisions still needed before fitting

1. ~~The 155 training rows with no previous inspection.~~ **Decided 2026-12-13: dropped** (step 23). The models are fitted on the 1,087 remaining rows. What is lost: the models say nothing about a restaurant's first routine inspection, which is 155 of the 1,242 inspections in 2026 (12.5%).
2. ~~The 19 training rows with no ward.~~ **Decided 2026-12-13: kept as their own group.** These are the same rows that have no neighborhood: 21 in 2026, 19 after step 23. When the models are fitted, missing `ward` will enter as one more ward group, "(no ward)". This happens in the fitting script only. `ward` in the data files stays as it is, missing where it was missing. The group's estimate rests on 19 rows.
3. **Statement 2's wording.** It lists neighborhood among the information known beforehand. That stays true, but the models will not use neighborhood. The analyst may want the statement to say so.
