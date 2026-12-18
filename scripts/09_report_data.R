# 09_report_data.R
# Fills the colors block of the hand-written HTML report (docs/index.html) with
# the project colors, so the page uses the same colors as the R figures:
#   - COLORS: the :root color block from docs/figure_colors.css (07_figure_style.R)
# The page's data (every figure's data and every number in its text) are written
# by scripts/17_interactive_data.R into the PAGE DATA block. Everything else in
# docs/index.html is hand-written.
#
# Reads:  docs/figure_colors.css, docs/index.html
# Writes: docs/index.html (only between the COLORS START/END markers)

html_path <- file.path("docs", "index.html")
html <- readLines(html_path, warn = FALSE, encoding = "UTF-8")

replace_block <- function(lines, start, end, new) {
  i <- grep(start, lines, fixed = TRUE); j <- grep(end, lines, fixed = TRUE)
  stopifnot(length(i) == 1, length(j) == 1, i < j)
  c(lines[seq_len(i)], new, lines[j:length(lines)])
}

# ---- colors ------------------------------------------------------------------
css <- readLines(file.path("docs", "figure_colors.css"), warn = FALSE)
css <- css[grep("^:root", css):length(css)]
html <- replace_block(html, "/* COLORS START */", "/* COLORS END */", css)

writeLines(html, html_path, useBytes = TRUE)

cat("docs/index.html: colors written from docs/figure_colors.css.\n")
