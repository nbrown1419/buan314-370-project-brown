# Standing rules for Claude Code

## Project
- Course project for BUAN 314-370: exploratory data analysis of Minneapolis food inspections.
- I am the analyst and decision-maker. Claude writes and runs the code. I am not a programmer, so explain what was done in plain English.

## Tools
- Language: **R** for all data work, analysis, models and figures. Do not switch languages.
- Visualizations are prototyped with any R plotting library. The finished versions are saved by the numbered scripts to `output/figures/`, and those files are the ones used in the LaTeX report and in the slides. Quick trials go in `scratch/`; nothing there is part of the project.
- The HTML report (`docs/index.html`) shows the same visualizations, rebuilt in its own CSS and JavaScript. Do not paste image files into it.
- The static report is LaTeX, compiled in Overleaf (source in `report/static/`).
- The interactive report is one hand-written HTML file with its CSS and JavaScript inside it. No page generators, no notebooks exported to HTML, no libraries loaded from the web.
- Use paths relative to the project root. No absolute paths, no `setwd()`. Set a seed wherever anything is random.

## Data
- Never change, rename, move, overwrite or delete anything in `data/raw/`. Raw files are read-only.
- Every change to the data happens in a numbered R script in `scripts/` (`01_`, `02_`, ...), run in order by `scripts/00_run_all.R`, writing to `data/processed/`. Never by hand and never in a one-off command.
- Never drop rows, drop columns, fill in missing values or recode categories unless I have approved that specific step.
- Steps already approved:
  - Keep `InspectorComments` out of the working data and anything published (it contains staff first names and contact details).
  - The raw file has one row per violation, not per inspection; roll up by `InspectionIDNumber` and remove exact duplicate rows before counting violations.

## Documentation (do this without being asked)
- After any step that changes rows or columns, add a row to `documentation/wrangling_log.md`: step number, what changed, why, rows before, rows after, script name.
- Whenever a variable is created, renamed or recoded, update `documentation/codebook.md`.
- After each prompt, add an entry to `documentation/prompt_log.md`: date, my prompt as I wrote it, a one-line summary of what was done, the files changed.
- Take variable definitions from the city's data dictionary. If something is undocumented, write UNDOCUMENTED. Do not guess.

## Models
- Models are ordinary linear regressions only, fitted on all rows of the processed data. That includes the classification problem, which uses a linear probability model. Do not use any other kind of model. Do not split the data or choose variables automatically.

## Results
- Report numbers and where they were saved. Give the count behind every average and percentage.
- Write tables to `output/tables/` and figures to `output/figures/`.
- Do not interpret findings or write conclusions unless I ask.
- Never describe a correlation or association as causal.

## Git and safety
- Ask before installing software, deleting any file, or creating anything on GitHub.
- No passwords, keys or personal information in any file. Never commit `.env`/`.Renviron` files or any file over 50 MB.
- When a step is finished and checked, commit with a message that says what changed and why, then push. Never rewrite history.

## Research paper
- The research paper lives in `paper-project/`. Its standing rules are in `paper-project/CLAUDE.md`; follow them in every step of work on the paper.
