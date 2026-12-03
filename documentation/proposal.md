# Project Proposal

## Problem statements

| # | Type | Statement |
|---|---|---|
| 1 | Descriptive | A City of Minneapolis Health Department environmental health operations manager needs to see how routine restaurant inspection scores vary across Minneapolis neighborhoods, to understand whether certain neighborhoods pose a higher health risk than others. |
| 2 | Predictive | At the moment a routine inspection of a Minneapolis restaurant is scheduled, using only information known beforehand, the manager needs two estimates per inspection. That information is neighborhood, ward, risk level, month, and the facility's previous routine inspection score and Priority 1 result. Each row is one inspection, and 2026 inspections are the training history, with 2023–2025 used only to supply each facility's prior result. The regression target is the inspection score (0 to 100), and the classification target is whether the inspection finds no Priority 1 violation (1 = yes, 0 = no). |
| 3 | Prescriptive | Each week of next year, the county environmental health operations manager decides how many routine Minneapolis restaurant inspections to schedule in each neighborhood, using the predicted failure probabilities (1 minus the predicted pass probability) from Statement 2. The objective is to maximize the expected number of routine inspections per week that find a Priority 1 violation (the sum of predicted failure probabilities over scheduled inspections). This is subject to a weekly inspection cap, a minimum inspection frequency for each risk level, and a revisit-lag limit for follow-ups, so that limited inspector time goes to the neighborhoods where violations are most likely. |

## Viability scorecard

| Criterion | Score (pass / concern / fail) | Evidence | What would resolve a concern |
|---|---|---|---|
