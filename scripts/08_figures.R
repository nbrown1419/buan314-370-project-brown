# 08_figures.R
# The finished figures, one per sub-question in documentation/eda_plan.md,
# numbered to match (fig01 = sub-question 1, ...). Each is saved to
# output/figures as PNG and PDF, 6.5 inches wide (the LaTeX text width),
# and the table behind it is saved to output/tables.
#
# Reads:  data/processed/restaurant_inspections.rds (processed data only)
#         documentation/codebook.md (axis labels and units)
# Loads:  scripts/figure_style.R (project style and colors)

source("scripts/figure_style.R")
suppressPackageStartupMessages(library(dplyr))

dat <- readRDS(file.path("data", "processed", "restaurant_inspections.rds"))
n_rows <- nrow(dat)

# Size. The project style uses 18 pt text on a 10-inch figure. At 6.5 inches
# the same proportion is 18 x 6.5 / 10 = about 12 pt, so the text keeps the
# same size relative to the figure when it fills a slide.
FIG_WIDTH <- 6.5
FIG_BASE  <- 12
fmt <- function(x) format(x, big.mark = ",", trim = TRUE)

# ---- Labels and units from the codebook -------------------------------------
cb_lines <- readLines(file.path("documentation", "codebook.md"), warn = FALSE)
cb_main  <- cb_lines[seq_len(min(c(grep("^## ", cb_lines), length(cb_lines) + 1)) - 1)]
cb_rows  <- grep("^\\| `[a-z0-9_]+` \\|", cb_main, value = TRUE)
cb_cells <- lapply(cb_rows, function(r) trimws(strsplit(gsub("^\\||\\|$", "", r), "\\|")[[1]]))
cb_names <- gsub("`", "", vapply(cb_cells, `[`, "", 1))
cb_label <- setNames(vapply(cb_cells, `[`, "", 2), cb_names)
cb_units <- setNames(vapply(cb_cells, `[`, "", 4), cb_names)
axis_title <- function(v) {
  if (!v %in% cb_names) stop("Variable not in the codebook: ", v)
  l <- if (nzchar(cb_label[[v]])) cb_label[[v]] else paste0(v, " (no label yet)")
  u <- cb_units[[v]]
  if (nzchar(u) && u != "none") paste0(l, " (", tolower(u), ")") else l
}

SOURCE_NOTE <- paste0(
  "Source: City of Minneapolis, Food Inspections, Open Data portal ",
  "(downloaded 2 December 2026).\n",
  "Routine restaurant inspections, 2023-2026 (2026 partial): ",
  fmt(n_rows), " rows, one per inspection."
)

# ---- fig01: sub-question 1, how inspection scores are distributed -----------
# Histogram, one bar per score (1-point bins). The bar at 100 is in the
# "Perfect score (100)" color, every other score in the "Below 100" color.
fig01_bins <- dat %>%
  count(score, name = "inspections") %>%
  mutate(group = fig_label("score_100", ifelse(score == 100, "100", "below 100")),
         share_pct = round(100 * inspections / n_rows, 2))
stopifnot(sum(fig01_bins$inspections) == n_rows)
write.csv(fig01_bins, file.path("output", "tables", "fig01_score_distribution_bins.csv"),
          row.names = FALSE)

q <- quantile(dat$score, c(0.25, 0.5, 0.75), type = 7)   # same as QUARTILE.INC
n100 <- sum(dat$score == 100)
fig01_summary <- data.frame(
  measure = c("Inspections (n)",
              "Scoring 100 (n)", "Scoring 100 (% of n)",
              "Scoring below 100 (n)", "Scoring below 100 (% of n)",
              "Mean score", "Median score", "First quartile", "Third quartile",
              "Minimum", "Maximum", "Distinct scores (bars)"),
  value = c(n_rows,
            n100, round(100 * n100 / n_rows, 1),
            n_rows - n100, round(100 * (n_rows - n100) / n_rows, 1),
            round(mean(dat$score), 2), q[[2]], q[[1]], q[[3]],
            min(dat$score), max(dat$score), nrow(fig01_bins))
)
# Tail: scores below 70 hold too few inspections to show as bars at this
# scale, so they are marked with dots on the baseline and summed in a label.
TAIL_CUT  <- 70
tail_bins <- fig01_bins %>% filter(score < TAIL_CUT)
n_tail    <- sum(tail_bins$inspections)
fig01_summary <- rbind(fig01_summary, data.frame(
  measure = c(paste0("Scoring below ", TAIL_CUT, " (n)"),
              paste0("Scoring below ", TAIL_CUT, " (% of n)")),
  value = c(n_tail, round(100 * n_tail / n_rows, 1))))
write.csv(fig01_summary, file.path("output", "tables", "fig01_score_distribution_summary.csv"),
          row.names = FALSE)

pct <- function(n) round(100 * n / n_rows, 1)
mean_score <- mean(dat$score)
label_size <- FIG_BASE * 0.8 / .pt
y_top <- max(fig01_bins$share_pct)
fig01 <- ggplot(fig01_bins, aes(x = score, y = share_pct, fill = group)) +
  # Middle half of the scores (first to third quartile), shaded behind the bars
  annotate("rect", xmin = q[[1]] - 0.5, xmax = q[[3]] + 0.5,
           ymin = -Inf, ymax = Inf, fill = "#F2F2F2") +
  annotate("text", x = q[[1]] - 1, y = y_top * 0.42, hjust = 1,
           label = paste0("Middle half of scores:\n", q[[1]], " to ", q[[3]]),
           size = label_size, colour = fig_ink[["text_muted"]], lineheight = 0.95) +
  geom_col(width = 0.85) +
  # Mean (dashed) and median (solid)
  annotate("segment", x = mean_score, xend = mean_score, y = 0, yend = y_top * 0.86,
           colour = fig_ink[["text"]], linewidth = 0.5, linetype = "22") +
  annotate("segment", x = q[[2]], xend = q[[2]], y = 0, yend = y_top * 0.86,
           colour = fig_ink[["text"]], linewidth = 0.5) +
  annotate("text", x = mean_score - 0.6, y = y_top * 0.80, hjust = 1,
           label = paste0("Mean ", round(mean_score, 2), " (dashed)\nMedian ",
                          q[[2]], " (solid)"),
           size = label_size, colour = fig_ink[["text"]], lineheight = 0.95) +
  # The comparison: 100 against everything below 100
  annotate("text", x = 100.4, y = y_top * 1.07, hjust = 1,
           label = paste0("100: ", pct(n100), "% (", fmt(n100), ")"),
           size = label_size, colour = fig_ink[["text"]], fontface = "bold") +
  annotate("text", x = 85, y = y_top * 1.07, hjust = 1,
           label = paste0("Below 100: ", pct(n_rows - n100), "% (",
                          fmt(n_rows - n100), ")"),
           size = label_size, colour = fig_ink[["text"]], fontface = "bold") +
  # Tail below 70: dots on the baseline where a score occurs, plus a count
  geom_point(data = tail_bins, aes(x = score, y = 0), inherit.aes = FALSE,
             shape = 21, size = 2.2, stroke = 0.4, colour = "white",
             fill = fig_colors("score_100")[["Below 100"]]) +
  annotate("segment", x = min(dat$score), xend = TAIL_CUT - 2,
           y = y_top * 0.09, yend = y_top * 0.09,
           colour = fig_ink[["text_muted"]], linewidth = 0.4) +
  annotate("text", x = min(dat$score), y = y_top * 0.13, hjust = 0, vjust = 0,
           label = paste0("Scores ", min(dat$score), " (minimum) to ",
                          max(tail_bins$score), ": ", fmt(n_tail), " of ",
                          fmt(n_rows), " (", pct(n_tail), "%)"),
           size = label_size, colour = fig_ink[["text_muted"]]) +
  scale_fill_project("score_100") +
  scale_x_continuous(breaks = seq(30, 100, 10),
                     limits = c(min(dat$score) - 1, 101), expand = c(0, 0)) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.12)),
                     labels = function(x) paste0(x, "%")) +
  labs(title = "Mean inspection score - 93.08; median inspection score 94.",
       x = axis_title("score"),
       y = paste0("Share of inspections (% of ", fmt(n_rows), ")"),
       caption = paste0(SOURCE_NOTE, "\nOne bar per score (1-point bins). ",
                        "Dots mark scores below ", TAIL_CUT,
                        ", too rare to show as bars.")) +
  theme_project(base_size = FIG_BASE) +
  theme(panel.grid.major.x = element_blank())
save_figure(fig01, "fig01_score_distribution", width = FIG_WIDTH, height = 4.5,
            formats = c("png", "pdf"), dpi = 300)

cat("\nTable behind fig01 (output/tables/fig01_score_distribution_summary.csv):\n")
print(transform(fig01_summary, value = format(value, big.mark = ",", drop0trailing = TRUE)),
      row.names = FALSE)
