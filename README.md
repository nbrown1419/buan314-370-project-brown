# BUAN-314-370-Minneapolis

**Author:** Nyla Brown
**Course:** BUAN 314-370
**Language:** R

An exploratory data analysis of City of Minneapolis food inspection records (2023–2026). It asks how routine restaurant inspection scores vary across neighborhoods, predicts each inspection's score and whether it finds a Priority 1 violation, and sets up a weekly inspection-scheduling problem.

## Deliverables

| Deliverable | Link |
|---|---|
| Interactive report (GitHub Pages) | [LINK TO INTERACTIVE REPORT] |
| Static report (PDF) | [LINK TO PDF IN report/static/] |
| Overleaf project | [LINK TO OVERLEAF PROJECT] |
| Presentation slides | [LINK TO SLIDES IN presentation/] |
| Video recording | [LINK TO VIDEO RECORDING] |
| Project proposal and viability scorecard | [documentation/proposal.md](documentation/proposal.md) |

## How to run it

1. Install R and RStudio.
2. Open `BUAN-314 Final Project.Rproj` in RStudio.
3. Run the master script: `source("scripts/00_run_all.R")` *(not written yet)*.
4. The master script downloads the raw data into `data/raw/`, runs the numbered scripts in order, and writes results to `data/processed/`, `output/tables/` and `output/figures/`.

## Folder guide

| Folder or file | What it holds |
|---|---|
| `CLAUDE.md` | Standing rules Claude Code reads at the start of every session |
| `data/raw/` | Files exactly as downloaded; never edited |
| `data/processed/` | Analysis-ready files written by the scripts |
| `documentation/` | Proposal, provenance, audit, codebook, wrangling log, prompt log, postmortem |
| `scripts/` | Numbered R scripts, run in order by one master script |
| `output/tables/` | Summary tables |
| `output/figures/` | Figures for the reports |
| `report/static/` | LaTeX source for Overleaf, and the compiled PDF |
| `presentation/` | Slides and the link to the recording |
| `docs/index.html` | The interactive report (served by GitHub Pages) |
| `scratch/` | Quick trials; ignored by Git |

## Data source

City of Minneapolis Health Department, *Food Inspections* bulk data: <https://www.minneapolismn.gov/business-services/business-assistance/run/food-safety/health-inspection-reports/bulk/>
