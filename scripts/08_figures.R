# 08_figures.R
# The finished figures, one per sub-question in documentation/eda_plan.md,
# numbered to match (fig01 = sub-question 1, ...). Each is saved to
# output/figures as PNG and PDF, 6.5 inches wide (the LaTeX text width).
# The table behind each figure is saved to output/tables next to it.
#
# Reads:  data/processed/restaurant_inspections.rds, documentation/codebook.md
# Loads:  scripts/figure_style.R (project style and colors)

source("scripts/figure_style.R")
suppressPackageStartupMessages(library(dplyr))

dat <- readRDS(file.path("data", "processed", "restaurant_inspections.rds"))
n_rows <- nrow(dat)

# Text size: the project style uses 18 pt on a 10-inch figure. These figures
# are 6.5 inches wide, so the same proportion is 18 x 6.5 / 10 = about 12 pt;
# scaled up to fill a slide, the text comes out the same size as the style.
FIG_WIDTH <- 6.5
FIG_BASE  <- 12

save_both <- function(plot, name, height) {
  for (ext in c("png", "pdf")) {
    path <- file.path("output", "figures", paste0(name, ".", ext))
    if (ext == "png") {
      ggsave(path, plot, width = FIG_WIDTH, height = height, dpi = 300, bg = "white")
    } else {
      ggsave(path, plot, width = FIG_WIDTH, height = height, device = "pdf",
             bg = "white")
    }
    message("Saved ", path)
  }
}

# ---- Labels and units from the codebook ------------------------------------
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
  "Source: City of Minneapolis, Food Inspections (Open Data portal);\n",
  "routine inspections of restaurants, 2023-2026. ",
  "Processed data: ", format(n_rows, big.mark = ","), " inspections (rows)."
)

# ---- fig01: sub-question 1, distribution of inspection scores ---------------
# Histogram with 1-point bins (eda_plan.md). The bar at 100 is picked out in
# the highlight color; every other score is in the neutral color.
fig01_table <- dat %>%
  count(score, name = "inspections") %>%
  mutate(group = ifelse(score == 100, "Perfect 100", "Below 100"),
         share_pct = round(100 * inspections / n_rows, 2))
stopifnot(sum(fig01_table$inspections) == n_rows)
write.csv(fig01_table, file.path("output", "tables", "fig01_score_distribution_bins.csv"),
          row.names = FALSE)

fig01_groups <- fig01_table %>%
  group_by(group) %>%
  summarise(inspections = sum(inspections), .groups = "drop") %>%
  mutate(share_pct = round(100 * inspections / n_rows, 1))
q <- quantile(dat$score, c(0.25, 0.5, 0.75), type = 7)
fig01_summary <- data.frame(
  measure = c("Inspections (n)", "Scoring 100 (n)", "Scoring 100 (%)",
              "Below 100 (n)", "Below 100 (%)", "Mean", "Median",
              "First quartile", "Third quartile", "Minimum", "Maximum"),
  value = c(n_rows,
            fig01_groups$inspections[fig01_groups$group == "Perfect 100"],
            fig01_groups$share_pct[fig01_groups$group == "Perfect 100"],
            fig01_groups$inspections[fig01_groups$group == "Below 100"],
            fig01_groups$share_pct[fig01_groups$group == "Below 100"],
            round(mean(dat$score), 2), q[[2]], q[[1]], q[[3]],
            min(dat$score), max(dat$score))
)
write.csv(fig01_summary, file.path("output", "tables", "fig01_score_distribution_summary.csv"),
          row.names = FALSE)

n100   <- fig01_groups$inspections[fig01_groups$group == "Perfect 100"]
pct100 <- fig01_groups$share_pct[fig01_groups$group == "Perfect 100"]
fig01_colors <- c("Perfect 100" = fig_ink[["single"]], "Below 100" = fig_ink[["context"]])

fig01 <- ggplot(fig01_table, aes(x = score, y = inspections, fill = group)) +
  # Middle half of the scores (first to third quartile), drawn behind the bars
  annotate("rect", xmin = q[[1]] - 0.5, xmax = q[[3]] + 0.5, ymin = -Inf, ymax = Inf,
           fill = "#F2F2F2") +
  annotate("text", x = (q[[1]] + q[[3]]) / 2, y = n100 * 0.86,
           label = paste0("Middle half:\n", q[[1]], " to ", q[[3]]),
           size = FIG_BASE * 0.8 / .pt, colour = fig_ink[["text_muted"]],
           lineheight = 0.95) +
  geom_col(width = 0.85) +
  annotate("text", x = 99, y = n100 * 1.07,
           label = paste0("Perfect 100: ", format(n100, big.mark = ","), " of ",
                          format(n_rows, big.mark = ","), " (", pct100, "%)"),
           hjust = 1, size = FIG_BASE * 0.8 / .pt, colour = fig_ink[["text"]]) +
  scale_fill_manual(values = fig01_colors, breaks = c("Perfect 100", "Below 100")) +
  scale_x_continuous(breaks = seq(30, 100, 10), limits = c(min(dat$score) - 1, 101),
                     expand = c(0, 0)) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.12)),
                     labels = function(x) format(x, big.mark = ",")) +
  labs(title = "Mean inspection score - 93..08; median inspection score 94.",
       x = axis_title("score"),
       y = "Inspections (count)",
       caption = paste0(SOURCE_NOTE, "\nOne bar per score (1-point bins).")) +
  theme_project(base_size = FIG_BASE) +
  theme(panel.grid.major.x = element_blank())
save_both(fig01, "fig01_score_distribution", height = 4.5)

cat("\nTable behind fig01 (output/tables/fig01_score_distribution_summary.csv):\n")
print(fig01_summary, row.names = FALSE)
