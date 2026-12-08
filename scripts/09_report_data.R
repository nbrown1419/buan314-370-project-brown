# 09_report_data.R
# Fills the two generated blocks of the hand-written HTML report
# (docs/index.html) so the report draws from the processed data, not from
# numbers typed by hand:
#   - COLORS: the :root color block from docs/figure_colors.css (07_figure_style.R)
#   - DATA fig05: the numbers behind figure 5 (score by neighborhood): one entry
#     per neighborhood row, in the same order and with the same statistics as
#     the static figure (output/tables/fig05_score_by_neighborhood.csv, written
#     by 08_figures.R), plus every inspection's score, restaurant (facility_id),
#     date, Priority 1 count and risk level, so the reader can hover a dot.
# Everything else in docs/index.html is hand-written. Nothing in the data is
# changed; InspectorComments is not in the processed data.
#
# Reads:  data/processed/restaurant_inspections.rds
#         output/tables/fig05_score_by_neighborhood.csv
#         docs/figure_colors.css, docs/index.html
# Writes: docs/index.html (only between the START/END markers)

suppressPackageStartupMessages(library(dplyr))

dat <- readRDS(file.path("data", "processed", "restaurant_inspections.rds"))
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

# ---- figure 5 data -----------------------------------------------------------
X_MIN5  <- 70
NO_NBHD <- "(no neighborhood)"
NO_NBHD_LABEL <- "No neighborhood recorded"
stats <- read.csv(file.path("output", "tables", "fig05_score_by_neighborhood.csv"),
                  check.names = FALSE, stringsAsFactors = FALSE)

d5 <- dat %>%
  mutate(neighborhood = ifelse(is.na(neighborhood), NO_NBHD, as.character(neighborhood))) %>%
  arrange(inspection_date, inspection_id)
facilities <- sort(unique(d5$facility_id))

# Whiskers as ggplot draws them: the most extreme scores within 1.5 x the box
# length of the box.
whisk <- d5 %>% group_by(neighborhood) %>%
  summarise(q1 = quantile(score, 0.25, type = 7), q3 = quantile(score, 0.75, type = 7),
            wlo = min(score[score >= q1 - 1.5 * (q3 - q1)]),
            whi = max(score[score <= q3 + 1.5 * (q3 - q1)]),
            below = sum(score < X_MIN5), .groups = "drop") %>%
  select(neighborhood, wlo, whi, below)

rows <- stats %>%
  left_join(whisk, by = "neighborhood") %>%
  mutate(no_nbhd = neighborhood == NO_NBHD,
         panel = ifelse(inspections >= 30, 0L, 1L),
         sort_key = ifelse(no_nbhd, Inf, seq_len(n())),
         name = ifelse(no_nbhd, NO_NBHD_LABEL, neighborhood),
         label = paste0(name, " (", format(inspections, big.mark = ",", trim = TRUE),
                        ifelse(below > 0, paste0("; ", below, " below ", X_MIN5), ""), ")")) %>%
  arrange(panel, sort_key)
stopifnot(sum(rows$inspections) == nrow(dat))

row_list <- lapply(seq_len(nrow(rows)), function(k) {
  r <- rows[k, ]
  ins <- filter(d5, neighborhood == r$neighborhood)
  list(name = r$name, label = r$label, panel = r$panel, no_nbhd = r$no_nbhd,
       n = r$inspections, median = r$median, mean = r$mean, q1 = r$q1, q3 = r$q3,
       min = r$min, max = r$max, wlo = r$wlo, whi = r$whi,
       rank = if (is.na(r$rank)) NULL else r$rank,
       # one entry per inspection: score, restaurant index, date, Priority 1 count, risk level
       insp = lapply(seq_len(nrow(ins)), function(i)
         list(ins$score[i], match(ins$facility_id[i], facilities) - 1L,
              format(ins$inspection_date[i]), ins$n_priority1[i],
              as.integer(as.character(ins$risk_level[i])))))
})
row_list <- lapply(row_list, function(x) { if (is.null(x$rank)) x["rank"] <- list(NULL); x })

data5 <- list(
  x_min = X_MIN5,
  x_title = "Inspection score (points)",   # codebook label and unit of `score`
  n_rows = nrow(dat),
  city_median = median(dat$score),
  n_below = sum(dat$score < X_MIN5),
  n_no_nbhd = sum(is.na(dat$neighborhood)),
  n_big = sum(rows$panel == 0 & !rows$no_nbhd),
  n_small = sum(rows$panel == 1),
  n_ranked = sum(!rows$no_nbhd),
  facilities = facilities,
  rows = row_list)

json <- jsonlite::toJSON(data5, auto_unbox = TRUE, null = "null", digits = NA)
json <- gsub("</", "<\\/", json, fixed = TRUE)   # cannot end the <script> early
html <- replace_block(html, "<!-- DATA fig05 START -->", "<!-- DATA fig05 END -->",
                      c('<script id="fig05-data" type="application/json">', json, "</script>"))

writeLines(html, html_path, useBytes = TRUE)

cat("docs/index.html: figure 5 data written for", nrow(dat), "inspections,",
    nrow(rows), "neighborhood rows (", data5$n_big, "with 30 or more,", data5$n_small,
    "with fewer, 1 with no neighborhood ),", length(facilities), "restaurants.\n")
cat("Size of docs/index.html:", round(file.size(html_path) / 1024), "KB\n")
