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

# Problem 3 (review of 7 Dec): scores below 70 hold too few inspections to
# show as bars at the full scale. They are shown again in an inset with its
# own, enlarged vertical scale, and counted in the summary table.
TAIL_CUT  <- 70
tail_bins <- fig01_bins %>% filter(score < TAIL_CUT)
n_tail    <- sum(tail_bins$inspections)
fig01_summary <- rbind(fig01_summary, data.frame(
  measure = c(paste0("Scoring below ", TAIL_CUT, " (n)"),
              paste0("Scoring below ", TAIL_CUT, " (% of n)")),
  value = c(n_tail, round(100 * n_tail / n_rows, 1))))
write.csv(fig01_summary, file.path("output", "tables", "fig01_score_distribution_summary.csv"),
          row.names = FALSE)

pct        <- function(n) round(100 * n / n_rows, 1)
mean_score <- mean(dat$score)
label_size <- FIG_BASE * 0.8 / .pt
y_top      <- max(fig01_bins$share_pct)   # the 100 bar, in % of inspections
bar_fill   <- fig_colors("score_100")

# Inset: scores below 70, vertical scale enlarged
fig01_inset <- ggplot(tail_bins, aes(x = score, y = share_pct)) +
  geom_col(width = 0.85, fill = bar_fill[["Below 100"]]) +
  geom_text(aes(label = inspections), vjust = -0.4, size = 6.5 / .pt,
            colour = fig_ink[["text_muted"]]) +
  scale_x_continuous(breaks = seq(30, 70, 10), limits = c(min(dat$score) - 1, TAIL_CUT),
                     expand = c(0, 0)) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.3))) +
  labs(title = paste0("Scores below ", TAIL_CUT, ", enlarged: ", fmt(n_tail),
                      " inspections (", pct(n_tail), "%)"),
       subtitle = "Number on each bar = inspections at that score",
       x = NULL, y = NULL) +
  theme_project(base_size = FIG_BASE * 0.55) +
  theme(plot.background = element_rect(fill = "white", colour = fig_ink[["axis"]],
                                       linewidth = 0.4),
        plot.margin = margin(5, 7, 4, 4),
        plot.title = element_text(face = "bold", size = 7.5, hjust = 0,
                                  margin = margin(b = 1)),
        plot.subtitle = element_text(size = 7, hjust = 0, margin = margin(b = 2),
                                     colour = fig_ink[["text_muted"]]),
        axis.text.x = element_text(size = 7, colour = fig_ink[["text_muted"]]),
        panel.grid.major = element_blank(), axis.text.y = element_blank())

fig01 <- ggplot(fig01_bins, aes(x = score, y = share_pct, fill = group)) +
  # Middle half of the scores (first to third quartile), shaded behind the bars
  annotate("rect", xmin = q[[1]] - 0.5, xmax = q[[3]] + 0.5,
           ymin = -Inf, ymax = y_top * 0.98, fill = "#F2F2F2") +
  annotate("text", x = q[[1]] - 1, y = y_top * 0.5, hjust = 1,
           label = paste0("Middle half of scores:\n", q[[1]], " to ", q[[3]],
                          " (shaded)"),
           size = label_size, colour = fig_ink[["text_muted"]], lineheight = 0.95) +
  geom_col(width = 0.85) +
  # Problem 1: the mean and median from the title, marked on the axis
  annotate("segment", x = mean_score, xend = mean_score, y = 0, yend = y_top * 0.88,
           colour = fig_ink[["text"]], linewidth = 0.6, linetype = "22") +
  annotate("segment", x = q[[2]], xend = q[[2]], y = 0, yend = y_top * 0.88,
           colour = fig_ink[["text"]], linewidth = 0.6) +
  annotate("text", x = q[[1]] - 1, y = y_top * 0.86, hjust = 1,
           label = paste0("Median ", q[[2]], " (solid line)\nMean ",
                          format(round(mean_score, 2), nsmall = 2), " (dashed line)"),
           size = label_size, colour = fig_ink[["text"]], lineheight = 0.95) +
  # Problem 2: the comparison as shares of all inspections
  # bracket over every bar below 100, with end ticks
  annotate("segment", x = c(min(dat$score) - 0.5, min(dat$score) - 0.5, 98.5),
           xend = c(98.5, min(dat$score) - 0.5, 98.5),
           y = c(y_top * 1.15, y_top * 1.15, y_top * 1.15),
           yend = c(y_top * 1.15, y_top * 1.10, y_top * 1.10),
           colour = bar_fill[["Below 100"]], linewidth = 0.8) +
  annotate("text", x = 65, y = y_top * 1.15, vjust = -0.5,
           label = paste0("Below 100: ", fmt(n_rows - n100), " (",
                          pct(n_rows - n100), "%)"),
           size = label_size, colour = fig_ink[["text"]], fontface = "bold") +
  # label directly over the 100 bar
  annotate("text", x = 100.5, y = y_top, hjust = 1, vjust = -0.6,
           label = paste0("100: ", fmt(n100), " (", pct(n100), "%)"),
           size = label_size, colour = fig_ink[["text"]], fontface = "bold") +
  # Problem 3: the low scores, enlarged
  annotation_custom(ggplotGrob(fig01_inset),
                    xmin = min(dat$score) - 0.5, xmax = 66,
                    ymin = y_top * 0.22, ymax = y_top * 0.92) +
  scale_fill_project("score_100") +
  scale_x_continuous(breaks = seq(30, 100, 10),
                     limits = c(min(dat$score) - 1, 101), expand = c(0, 0)) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.2)),
                     labels = function(x) paste0(x, "%")) +
  labs(title = "Mean inspection score - 93.08; median inspection score 94.",
       x = axis_title("score"),
       y = paste0("Share of inspections (% of ", fmt(n_rows), ")"),
       caption = paste0(SOURCE_NOTE, "\nOne bar per score (1-point bins). ",
                        "Inset: scores below ", TAIL_CUT, " on an enlarged scale.")) +
  theme_project(base_size = FIG_BASE) +
  theme(panel.grid.major.x = element_blank())
save_figure(fig01, "fig01_score_distribution", width = FIG_WIDTH, height = 5,
            formats = c("png", "pdf"), dpi = 300)

cat("\nTable behind fig01 (output/tables/fig01_score_distribution_summary.csv):\n")
print(transform(fig01_summary, value = format(value, big.mark = ",", drop0trailing = TRUE)),
      row.names = FALSE)
