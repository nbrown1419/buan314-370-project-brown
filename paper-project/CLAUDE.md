# Standing rules for the research paper (paper-project/)

These rules apply to every step of work on the paper. They add to the project
rules in the top-level CLAUDE.md, which still apply (R only, no data changes
without approval, documentation, models, results, git and safety).

## The paper
- Title: BUAN 314 / 370 PROJECT F26 - Nyla Brown
- Research question: Do routine restaurant inspection scores vary across Minneapolis neighborhoods, to understand whether certain neighborhoods pose a higher health risk than others?
- Reader: a City of Minneapolis Health Department environmental health operations manager.
- Length: about 10-14 pages, before the references and appendices.
- Data: documented in documentation/data_provenance.md (https://github.com/nbrown1419/buan314-370-project-brown/blob/main/documentation/data_provenance.md).
- Analysis code: R, in scripts/ (https://github.com/nbrown1419/buan314-370-project-brown/tree/main/scripts).

## Folder layout (keep it exactly)
```
paper-project/
├── main.tex             the paper; it must sit at the top level
├── references.bib       every source cited, each with a DOI or web address
├── sections/            one file per section of the paper
├── replication/
│   ├── README.md        how to rerun everything, with a table of the scripts
│   ├── code/            numbered scripts and one master script
│   ├── data/            raw and processed data, or a script that downloads them
│   └── output/          the figures and tables; the paper reads them from here
└── README.md            what this project is; how to compile it and replicate it
```

## LaTeX
- The paper is LaTeX, written to compile with pdfLaTeX on Overleaf.
- One main file (main.tex) pulls in one file per section, in this order: abstract, introduction, literature review, data, methods, results, discussion and limitations, conclusion, and an appendix describing the replication package.
- Use only packages found in a standard LaTeX installation.
- Citations are author and year (natbib, authoryear), drawn only from references.bib. Every entry in references.bib has a DOI or a web address.
- All mathematics is typeset in math mode, with numbered display equations, and a math font that matches the text font (Latin Modern for both).
- Figures and tables are read from replication/output and are never typed by hand.

## Safety
- Ask before deleting or overwriting any of the analyst's files.
