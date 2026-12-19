# Postmortem evidence

Counts taken from the record only: `documentation/prompt_log.md` (129 entries when these counts were made, then numbered 1–109 and 113–132; on 2026-12-19 rows 113–132 were renumbered 110–129 so the numbers run in order, and this file uses the new numbers), `documentation/wrangling_log.md` and the commit history (158 commits to 2026-12-19). "Row" means a prompt-log row number. Every row is followed by its log date. Compiled 2026-12-19; no rating and no explanation.

## How each column was counted

- **Prompts:** prompt-log rows assigned to the task (assignment list at the end). Each row counts once, under one task.
- **Asked again or corrected:** rows whose prompt repeats an earlier prompt (the log says "asked again", "second attempt", "redone after a rewind" or similar), or asks to fix, undo or remove something Claude produced.
- **Checkpoints failed on the first try:** rows where the log records a check, test, run, review or build that did not pass the first time (a script stopping, a test failing, a review listing problems, a compile error, an end-of-day check finding gaps).
- **Errors of yours that I caught:** errors in Claude's earlier output that the analyst reported in a prompt, or that a check the analyst asked for in that prompt found. Each is quoted from its log row. Errors the log shows Claude finding on its own, or where it does not say who found them, are listed under "Not counted" below the table.
- **Sent back to an earlier part:** rows in which the task's work changed the files of a task done earlier in the project (by date), as named in the row's text.
- **"no record":** the task has no prompt-log row and no commit.

## Evidence table

| Task | Prompts | Asked again or corrected | Checkpoints failed on the first try | Errors of yours that I caught (log entry quoted) | Sent back to an earlier part |
|---|---|---|---|---|---|
| Brainstorming research questions | no record | no record | no record | no record | no record |
| Refining the problem statements | 1: row 5 (2026-12-02) | 0 | 0 | 0 | 0 |
| Searching for data | no record | no record | no record | no record | no record |
| Checking data viability | 5: rows 15, 16, 17, 18 (2026-12-03); 88 (2026-12-13) | 2: row 17 (2026-12-03), "Keep reset version"; row 18 (2026-12-03), scorecard prompt asked again | 0 | 0 | 0 |
| Collecting data and recording provenance | 6: rows 6, 7, 8, 9, 10, 11 (2026-12-02) | 1: row 7 (2026-12-02), "asked again after going back in the conversation" | 0 | 0 | 0 |
| Cleaning and preprocessing | 6: rows 19, 20 (2026-12-03); 21, 22, 25, 26 (2026-12-06) | 2: row 22 (2026-12-06), "Yes, update and run" (corrected counts); row 26 (2026-12-06), "Use the 84 names" (after the failed test) | 2: row 21 (2026-12-06), cleaning script stopped at step 16; row 25 (2026-12-06), validation 21 of 22 tests passed | 3: row 21 (2026-12-06): "Steps 1–15 matched; it stopped at step 16 (4,663 inspections, not 4,664, because step 13 dropped one inspection) and wrote nothing. Also found the plan's step 19B count of 3 should be 2." (two errors in the cleaning plan's predicted counts); row 25 (2026-12-06): "22 tests, 21 passed, 1 failed — `neighborhood`, because the codebook lists no allowed neighborhood values." | 1: row 26 (2026-12-06), the codebook script (built in rows 23–24) given the 84 neighborhood names |
| Building the codebook | 2: rows 23, 24 (2026-12-06) | 1: row 24 (2026-12-06), "asked again after going back in the conversation; row 23 was the earlier attempt" | 0 | 0 | 0 |
| Exploratory analysis | 15: rows 27–41 (all 2026-12-06) | 0 | 1: row 41 (2026-12-06), "a first run wrongly copied the new table's text into 5 blank labels" | 0 | 1: row 41 (2026-12-06), codebook and validation scripts changed (04_write_codebook.R, 05_validate_data.R) |
| Prototyping the visualizations | 37: rows 43, 44, 45, 46, 47, 49, 51–81 (all 2026-12-07) | 7 (all 2026-12-07): row 44, "Second attempt; the first was rewound"; row 45, stray Rplots.pdf from the discarded first attempt deleted; row 47, "Second attempt"; row 49, "Third attempt"; row 66, replaces row 65 from "a turn the user rewound"; row 71, "redone after a rewind"; row 80, "Redone after a rewind" | 10 (all 2026-12-07): critical reviews that each listed five problems with the figure: rows 46 (fig. 1), 52 (fig. 2), 55 (fig. 3), 58 (fig. 4), 61 (fig. 5), 64 (fig. 6), 68 (fig. 7), 72 (fig. 8), 75 (fig. 9), 78 (fig. 10) | 0 | 0 |
| The interactive HTML report | 20: rows 48, 82, 83, 84 (2026-12-07); 112–124 (2026-12-18); 125, 128, 129 (2026-12-19) | 2: row 114 (2026-12-18), "Yes, fix it" (invalid CSS color name); row 125 (2026-12-19), "Fix both" | 2: row 114 (2026-12-18), invalid CSS color name "--score-100-below 100"; row 124 (2026-12-18), audit found one mismatched number and unlabeled axes | 2: row 124 (2026-12-18): "one mismatch: SPrevT shows 11.49, but the refitted t value is 11.495258, which rounds to 11.50 (16_report_static.R rounds the stored 11.495)"; row 124 (2026-12-18): "Also noted: Figure 13 axis labels read "(no label yet)"." | 5: row 114 (2026-12-18), figure style script 07_figure_style.R; row 118 (2026-12-18), model script 12_model_score.R; row 119 (2026-12-18), model script 13_model_pass.R; row 121 (2026-12-18), static-report script 16_report_static.R; row 125 (2026-12-19), model scripts 12, 13 and 14 and the codebook |
| Regression models | 10: rows 86, 87 (2026-12-08); 89–96 (2026-12-13) | 0 | 0 | 0 | 3: row 88 (2026-12-13), viability scorecard in proposal.md rewritten with training-row correlations; row 90 (2026-12-13), validation script 05_validate_data.R changed; row 93 (2026-12-13), codebook script 04_write_codebook.R changed |
| Version control and GitHub | 10: rows 4, 12, 13, 14 (2026-12-02); 42 (2026-12-06); 50, 85 (2026-12-07); 97 (2026-12-13); 104 (2026-12-14); 109 (2026-12-17) | 2: row 50 (2026-12-07), "Yes, commit deletion" (preview settings from a rewound turn); row 109 (2026-12-17), "Yes, restore them" (files deleted on disk by a rewind) | 3: end-of-day checks that found gaps: row 14 (2026-12-02); row 42 (2026-12-06); row 97 (2026-12-13) | 4: row 14 (2026-12-02): "added the two missing prompt-log rows (12, 13) and this one"; row 42 (2026-12-06): "Fixed the prompt log's duplicate row number 30 by renumbering the later rows (31-41) and added this row."; row 97 (2026-12-13): "Fixed three gaps: model_plan.md still said nothing was fitted and the comparison ward was undecided (now: both models fitted, Ward 1); the codebook did not record how the models code the predictors" (two errors) | 2: row 14 (2026-12-02), notes added to the wrangling log and codebook; row 97 (2026-12-13), model_plan.md and codebook script changed |
| The replication package | 8: rows 98–103, 105 (2026-12-14); 127 (2026-12-19) | 1: row 103 (2026-12-14), "Yes, Option 1" (after the fresh copy could not reproduce the results) | 1: row 101 (2026-12-14), fresh-copy run "step 3 stopped as designed ... steps 4-15 did not run" | 0 | 2: row 98 (2026-12-14), "Fixed a stale note in the 11_model_data.R header"; row 103 (2026-12-14), data scripts 01, 02, 03 and 05 changed and wrangling-log step 24 added |
| The static report in LaTeX | 5: rows 106 (2026-12-14); 108, 110 (2026-12-17); 111 (2026-12-18); 126 (2026-12-19) | 2: row 108 (2026-12-17), the row 106 build prompt given again with a new draft ("delete the previous information in report/static and replace with the new one"); row 111 (2026-12-18), compile error to fix | 1: row 111 (2026-12-18), Overleaf compile failed | 1: row 111 (2026-12-18): "Overleaf failed to compile my report. The first error in its log is: Float too large for page by 58.13332pt on input line 27." | 0 |
| Preparing the presentation | no record | no record | no record | no record | no record |

Rows not assigned to any of the 15 tasks: 4. Rows 1, 2 and 3 (2026-12-02) are project setup (standing rules, folder layout, author name). Row 107 (2026-12-16) set up the research-paper folder.

## Not counted, as the record states them

- Row 41 (2026-12-06): the wrong labels were found by Claude in the same turn ("after a first run wrongly copied the new table's text into 5 blank labels (restored to blank)").
- Row 114 (2026-12-18): the log does not say who found the invalid CSS color name.
- Row 125 (2026-12-19): a second rounding error was found by Claude while fixing the first: "the pass equation's Ward 13 term -0.001 -> -0.000 (estimate -0.00048)".
- Row 98 (2026-12-14): the stale note in the 11_model_data.R header; the log does not say who found it.
- Commit 02b14a4 (2026-12-07), "Redo figure 1 with its own checked colors and the corrected title". The commit message refers to a corrected title; no prompt-log row says what was wrong.
- Commit aa3a227 (2026-12-07), "Correct the file list in prompt-log row 60". No prompt-log row; the commit does not say who found it.
- Row 127 (2026-12-19): the README links that pointed to "url" were the analyst's own edits on GitHub, not Claude's.

## What the record does not contain

- **Rows removed from the prompt log.** Commit 5dc73bc (2026-12-17, by the analyst's GitHub account) removed seven rows dated 2026-12-17 and renumbered two, which left a gap at 110–112; on 2026-12-19 the later rows were renumbered to close it. The removed rows covered:
  - a first copy of the LaTeX-build prompt;
  - a question about where files are;
  - the Word draft paper;
  - its shortening to 10–14 pages;
  - its appendices.
- **Commits with no prompt-log row.** These are prompts the analyst asked not to record, or rows removed as above:
  - Static report in LaTeX: 9f798de (2026-12-17, cite the city's page); 1ae49ee (2026-12-17, remove "DRAFT"); 9747ea4 and 316b4ef (2026-12-18, every figure in the report, then the extra figures moved to an appendix); 8e9e04b (2026-12-19, updated static report PDF).
  - Word draft paper (not one of the 15 tasks): f5554f2, 2fb61bb and e3fb7a1 (2026-12-17); d6bbf3b (2026-12-17, the logged question).
- **Commits made by the analyst on GitHub, with no prompt:**
  - Refining the problem statements: c626fe5 (2026-12-08), "Refine predictive statement in proposal document".
  - Exploratory analysis plan: b1f7c2f, c6ef5aa and 8c17c15 (2026-12-06); a92aa5d, 911f976, 1eb7d8b, d86c584, 3c4d82d and 3bbba3b (2026-12-07).
  - Replication package: 1b6fabe (2026-12-14, AI-use statement).
  - README links: 7c883f3, 6bc151b, e9470a9 and 6b5737b (2026-12-19).
- **The wrangling log** records data steps 1–40. It has no entry for a repeated, corrected or failed step; its counts are the final ones.

## Assignment of every prompt-log row

| Task | Rows (date) |
|---|---|
| Not one of the 15 tasks | 1, 2, 3 (2026-12-02); 107 (2026-12-16) |
| Refining the problem statements | 5 (2026-12-02) |
| Collecting data and recording provenance | 6, 7, 8, 9, 10, 11 (2026-12-02) |
| Version control and GitHub | 4, 12, 13, 14 (2026-12-02); 42 (2026-12-06); 50, 85 (2026-12-07); 97 (2026-12-13); 104 (2026-12-14); 109 (2026-12-17) |
| Checking data viability | 15, 16, 17, 18 (2026-12-03); 88 (2026-12-13) |
| Cleaning and preprocessing | 19, 20 (2026-12-03); 21, 22, 25, 26 (2026-12-06) |
| Building the codebook | 23, 24 (2026-12-06) |
| Exploratory analysis | 27–41 (2026-12-06) |
| Prototyping the visualizations | 43, 44, 45, 46, 47, 49, 51–81 (2026-12-07) |
| The interactive HTML report | 48, 82, 83, 84 (2026-12-07); 112–124 (2026-12-18); 125, 128, 129 (2026-12-19) |
| Regression models | 86, 87 (2026-12-08); 89–96 (2026-12-13) |
| The replication package | 98, 99, 100, 101, 102, 103, 105 (2026-12-14); 127 (2026-12-19) |
| The static report in LaTeX | 106 (2026-12-14); 108, 110 (2026-12-17); 111 (2026-12-18); 126 (2026-12-19) |
| Brainstorming research questions, Searching for data, Preparing the presentation | none |

Total: 129 rows.
