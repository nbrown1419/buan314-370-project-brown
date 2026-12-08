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
# `blank` is used only while the codebook Label cell is empty; it must be
# taken from the codebook's own definition of the variable. Once a label is
# written in the codebook, the label wins.
axis_title <- function(v, blank = NULL) {
  if (!v %in% cb_names) stop("Variable not in the codebook: ", v)
  l <- if (nzchar(cb_label[[v]])) cb_label[[v]] else
    if (!is.null(blank)) blank else paste0(v, " (no label yet)")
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
write.csv(fig01_summary, file.path("output", "tables", "fig01_score_distribution_summary.csv"),
          row.names = FALSE)

# Review fixes (prompt-log row 49):
#  1. The mean and median named in the title are marked on the axis.
#  2. The vertical axis is the share of all inspections, and the two groups
#     being compared are labelled with their shares and counts.
#  3. The low scores, too rare to see as bars, get a dot at each score that
#     occurs and a label with their count.
label_size <- FIG_BASE * 0.8 / .pt
pct  <- function(n) format(round(100 * n / n_rows, 1), nsmall = 1)
mean_score <- mean(dat$score)
y_top <- max(fig01_bins$share_pct)
TAIL_CUT <- 70                                   # scores below this are the "low scores"
tail_bins <- filter(fig01_bins, score < TAIL_CUT)
n_tail <- sum(tail_bins$inspections)
bar_fill <- fig_colors("score_100")

fig01 <- ggplot(fig01_bins, aes(x = score, y = share_pct, fill = group)) +
  # Middle half of the scores (first to third quartile), shaded behind the bars
  annotate("rect", xmin = q[[1]] - 0.5, xmax = q[[3]] + 0.5,
           ymin = -Inf, ymax = Inf, fill = "#F2F2F2") +
  geom_col(width = 0.85) +
  # Fix 1: median (solid) and mean (dashed), labelled at the top
  annotate("segment", x = q[[2]], xend = q[[2]], y = 0, yend = y_top,
           colour = fig_ink[["text"]], linewidth = 0.5) +
  annotate("segment", x = mean_score, xend = mean_score, y = 0, yend = y_top,
           colour = fig_ink[["text"]], linewidth = 0.5, linetype = "22") +
  annotate("text", x = mean_score - 0.6, y = y_top, hjust = 1, vjust = 1,
           label = paste0("Mean ", format(round(mean_score, 2), nsmall = 2),
                          " (dashed)\nMedian ", q[[2]], " (solid)\n",
                          "Middle half ", q[[1]], " to ", q[[3]], " (shaded)"),
           size = label_size, colour = fig_ink[["text"]], lineheight = 0.95) +
  # Fix 2: the two groups being compared, as shares of all inspections
  annotate("text", x = 100.6, y = y_top, hjust = 1, vjust = -0.4,
           label = paste0("100: ", pct(n100), "%\n(", fmt(n100), ")"),
           size = label_size, colour = fig_ink[["text"]],
           fontface = "bold", lineheight = 0.95) +
  annotate("text", x = 72, y = y_top * 0.55, hjust = 0.5,
           label = paste0("Below 100: ", pct(n_rows - n100), "%\n(",
                          fmt(n_rows - n100), " inspections)"),
           size = label_size, colour = fig_ink[["text"]], fontface = "bold",
           lineheight = 0.95) +
  # Fix 3: a dot at each low score that occurs, and their total
  geom_point(data = tail_bins, aes(x = score, y = 0), inherit.aes = FALSE,
             shape = 21, size = 2, fill = bar_fill[["Below 100"]],
             colour = "white", stroke = 0.4) +
  annotate("text", x = min(dat$score), y = y_top * 0.12, hjust = 0, vjust = 0,
           label = paste0("Scores ", min(dat$score), " to ", max(tail_bins$score),
                          ": ", fmt(n_tail), " inspections (", pct(n_tail), "%),\n",
                          "one dot per score; bars too short to see"),
           size = label_size, colour = fig_ink[["text_muted"]], lineheight = 0.95) +
  scale_fill_project("score_100") +
  scale_x_continuous(breaks = seq(30, 100, 10),
                     limits = c(min(dat$score) - 1, 101.5), expand = c(0, 0)) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.08)),
                     labels = function(x) paste0(x, "%")) +
  coord_cartesian(clip = "off") +
  labs(title = "Mean inspection score - 93.08; median inspection score 94.",
       x = axis_title("score"),
       y = paste0("Share of inspections (% of ", fmt(n_rows), ")"),
       caption = paste0(SOURCE_NOTE, "\nOne bar per score (1-point bins).")) +
  theme_project(base_size = FIG_BASE) +
  theme(panel.grid.major.x = element_blank())
save_figure(fig01, "fig01_score_distribution", width = FIG_WIDTH, height = 4.75,
            formats = c("png", "pdf"), dpi = 300)

cat("\nTable behind fig01 (output/tables/fig01_score_distribution_summary.csv):\n")
print(transform(fig01_summary, value = format(value, big.mark = ",", drop0trailing = TRUE)),
      row.names = FALSE)

# ---- fig02: sub-question 2, inspections and restaurants per neighborhood ----
# Horizontal bars: routine inspections per neighborhood, sorted from most to
# fewest. A dot on each bar: distinct restaurants (facility_id) inspected in
# that neighborhood. Inspections with no neighborhood are kept as their own
# row, "(no neighborhood)" (analyst's decision, eda_plan.md). The 85 rows are
# split into two side-by-side panels on the same scale so the names stay
# readable at 6.5 inches.
NO_NBHD <- "(no neighborhood)"
fig02_table <- dat %>%
  mutate(neighborhood = ifelse(is.na(neighborhood), NO_NBHD, as.character(neighborhood))) %>%
  group_by(neighborhood) %>%
  summarise(inspections = n(), restaurants = n_distinct(facility_id), .groups = "drop") %>%
  arrange(desc(inspections), neighborhood) %>%
  mutate(rank = row_number(),
         share_pct = round(100 * inspections / n_rows, 1),
         fewer_than_30 = ifelse(inspections < 30, "yes", ""))
stopifnot(sum(fig02_table$inspections) == n_rows)

# Same numbers as the sub-question 2 table from 06_explore.R?
q02 <- read.csv(file.path("output", "tables", "q02_inspections_per_neighborhood.csv"),
                check.names = FALSE)
q02_check <- merge(fig02_table, setNames(q02[, c(1, 2, 5)], c("neighborhood", "q02_insp", "q02_rest")),
                   by = "neighborhood")
stopifnot(nrow(q02_check) == nrow(fig02_table),
          all(q02_check$inspections == q02_check$q02_insp),
          all(q02_check$restaurants == q02_check$q02_rest))
write.csv(fig02_table, file.path("output", "tables", "fig02_inspections_per_neighborhood.csv"),
          row.names = FALSE)

# Review fixes (prompt-log row 53):
#  1. Restaurants are a light bar inside the dark inspections bar (always
#     fewer or equal), so neither hides the other, and both numbers are printed.
#  2. Every bar is labelled "inspections / restaurants", so the short bars in
#     the second panel can still be read; panel titles say the split is by rank.
#  3. "(no neighborhood)" is moved below a dashed line at the end of the list,
#     renamed "No neighborhood recorded", and not ranked with the neighborhoods.
#  4. A subtitle states what the bars measure and that the data have no
#     density or land-use variable (the title is the analyst's sentence).
#  5. Larger names and numbers; the axis title names both measures.
NO_NBHD_LABEL <- "No neighborhood recorded"
n_nbhd <- nrow(fig02_table)
real <- filter(fig02_table, neighborhood != NO_NBHD)
n_real <- nrow(real)
half <- ceiling(n_real / 2)
panel_names <- c(paste0("Ranks 1 to ", half),
                 paste0("Ranks ", half + 1, " to ", n_real, " (",
                        max(real$inspections[(half + 1):n_real]), " or fewer)"))
fig02_plot <- bind_rows(
    mutate(real, plot_rank = row_number()),
    fig02_table %>% filter(neighborhood == NO_NBHD) %>%
      mutate(neighborhood = NO_NBHD_LABEL, plot_rank = n_real + 1)) %>%
  mutate(panel = factor(ifelse(plot_rank <= half, panel_names[1], panel_names[2]),
                        levels = panel_names),
         # one level per row, most inspections at the top of each panel
         label = factor(neighborhood, levels = rev(neighborhood)),
         value_text = paste0(inspections, " / ", restaurants))
count_cols <- fig_colors("nbhd_count")
x_max <- max(fig02_plot$inspections)

fig02 <- ggplot(fig02_plot, aes(y = label)) +
  geom_col(aes(x = inspections, fill = "Routine inspections"), width = 0.78) +
  geom_col(aes(x = restaurants, fill = "Distinct restaurants"), width = 0.4) +
  # numbers beside each bar; inside the bar (in white) when the bar is long
  geom_text(data = function(d) filter(d, inspections <= x_max * 0.6),
            aes(x = inspections, label = value_text), hjust = 0, nudge_x = x_max * 0.015,
            size = FIG_BASE * 0.6 / .pt, colour = fig_ink[["text"]]) +
  geom_text(data = function(d) filter(d, inspections > x_max * 0.6),
            aes(x = inspections, label = value_text), hjust = 1, nudge_x = -x_max * 0.015,
            size = FIG_BASE * 0.6 / .pt, colour = "white", fontface = "bold") +
  # dashed line separating the no-neighborhood row from the ranked neighborhoods
  geom_hline(data = data.frame(panel = factor(panel_names[2], levels = panel_names)),
             aes(yintercept = 1.5), linetype = "22", colour = fig_ink[["text_muted"]],
             linewidth = 0.4) +
  facet_wrap(~ panel, ncol = 2, scales = "free_y") +
  scale_fill_manual(values = count_cols, limits = rev(names(count_cols)),
                    breaks = rev(names(count_cols))) +
  scale_x_continuous(limits = c(0, x_max * 1.3), expand = c(0, 0), labels = fmt,
                     breaks = seq(0, 750, 250)) +
  labs(title = paste0("Hundreds of inspections in heavily concentrated, high-density areas,\n",
                      "and significantly less inspections in residential areas."),
       subtitle = paste0("Routine inspections (dark bar) and distinct restaurants (light bar) ",
                         "in each neighborhood;\nnumbers show inspections / restaurants. ",
                         "The data contain no population-density or land-use variable."),
       x = "Number of routine inspections or distinct restaurants",
       y = axis_title("neighborhood"),
       caption = paste0(SOURCE_NOTE, "\n",
                        n_real, " neighborhoods, sorted by inspections and split in two ",
                        "panels on the same scale.\nBelow the dashed line: ",
                        fmt(sum(is.na(dat$neighborhood))), " inspections with no neighborhood ",
                        "recorded (not ranked). Restaurants: distinct ",
                        axis_title("facility_id"), ".")) +
  theme_project(base_size = FIG_BASE) +
  theme(axis.text.y = element_text(size = rel(0.68)),
        axis.text.x = element_text(size = rel(0.68)),
        panel.grid.major.y = element_blank(),
        panel.spacing.x = unit(1, "lines"),
        strip.text = element_text(size = rel(0.72), face = "bold", hjust = 0))
save_figure(fig02, "fig02_inspections_per_neighborhood", width = FIG_WIDTH, height = 9.5,
            formats = c("png", "pdf"), dpi = 300)

fig02_summary <- data.frame(
  measure = c("Inspections (rows)", "Neighborhoods drawn (incl. no neighborhood)",
              "Inspections with no neighborhood",
              "Most inspections: neighborhood", "Most inspections (n)",
              "Most inspections: distinct restaurants (n)",
              "Top 4 neighborhoods: inspections (n)", "Top 4 neighborhoods: % of all",
              "Median inspections per neighborhood",
              "Neighborhoods with fewer than 30 inspections (n)",
              "Fewest inspections (n)",
              "Distinct restaurants overall (n)",
              "Sum of distinct restaurants across neighborhoods (n)"),
  value = c(fmt(n_rows), n_nbhd, fmt(sum(is.na(dat$neighborhood))),
            fig02_table$neighborhood[1], fig02_table$inspections[1],
            fig02_table$restaurants[1],
            fmt(sum(fig02_table$inspections[1:4])),
            round(100 * sum(fig02_table$inspections[1:4]) / n_rows, 1),
            median(fig02_table$inspections),
            sum(fig02_table$inspections < 30),
            min(fig02_table$inspections),
            fmt(n_distinct(dat$facility_id)),
            fmt(sum(fig02_table$restaurants)))
)
write.csv(fig02_summary, file.path("output", "tables", "fig02_inspections_per_neighborhood_summary.csv"),
          row.names = FALSE)
cat("\nTable behind fig02 (output/tables/fig02_inspections_per_neighborhood_summary.csv):\n")
print(fig02_summary, row.names = FALSE)
cat("\nPer-neighborhood counts: output/tables/fig02_inspections_per_neighborhood.csv\n")

# ---- fig03: sub-question 3, Priority 1 violations per inspection ------------
# Bars: inspections at each number of Priority 1 violations (n_priority1,
# 0 to 8), one bar per value. Color: pass_no_p1, so the bar at 0 is the
# "No Priority 1 violation" group and the bars at 1 or more together make the
# "At least one Priority 1 violation" group. Each bar is labelled with its
# count and share of all inspections; a bracket over bars 1 to 8 gives that
# group's total.
fig03_table <- dat %>%
  count(n_priority1, pass_no_p1, name = "inspections") %>%
  mutate(share_pct = round(100 * inspections / n_rows, 1),
         group = fig_label("pass_no_p1", pass_no_p1),
         fewer_than_30 = ifelse(inspections < 30, "yes", ""))
stopifnot(sum(fig03_table$inspections) == n_rows,
          # pass_no_p1 = 1 exactly when n_priority1 = 0
          all((fig03_table$n_priority1 == 0) == (fig03_table$pass_no_p1 == 1)))

# Same numbers as the sub-question 3 tables from 06_explore.R?
q03b <- read.csv(file.path("output", "tables", "q03b_priority1_count.csv"), check.names = FALSE)
stopifnot(all(fig03_table$inspections == q03b[[2]][match(fig03_table$n_priority1, q03b[[1]])]))
write.csv(fig03_table, file.path("output", "tables", "fig03_priority1_count.csv"), row.names = FALSE)

# Review fixes (prompt-log row 56):
#  1. Left panel: the two groups as two bars, so the 59% and 41% are drawn at
#     their true size. Right panel: how the 59% splits by number of
#     Priority 1 violations (1 to 8).
#  2. Axis and group names come from the codebook's definitions while the
#     Label cells for n_priority1 and pass_no_p1 are blank.
#  3. Vertical axis in % of all inspections, the unit of the title.
#  4. Bars with fewer than 30 inspections are marked with an asterisk.
#  5. No bracket and no legend: every bar is labelled directly, and the
#     left-hand bars are named 0 (none) and 1 or more on the axis.
n_none <- sum(fig03_table$inspections[fig03_table$pass_no_p1 == 1])
n_some <- n_rows - n_none
max_p1 <- max(fig03_table$n_priority1)
p1_title <- axis_title("n_priority1", blank = "Priority 1 violations in the inspection")
panel3 <- c(paste0("All ", fmt(n_rows), " inspections"),
            paste0("The ", fmt(n_some), " with 1 or more, by number"))
grp <- fig_colors("pass_no_p1")
share_text <- function(p) ifelse(p < 0.1, "<0.1", format(p, nsmall = 1))
fig03_plot <- bind_rows(
    tibble(panel = panel3[1], x = c("0", "1 or more"), inspections = c(n_none, n_some),
           group = factor(names(grp), levels = names(grp))),
    fig03_table %>% filter(n_priority1 >= 1) %>%
      transmute(panel = panel3[2], x = as.character(n_priority1), inspections,
                group = factor(group, levels = names(grp)))) %>%
  mutate(panel = factor(panel, levels = panel3),
         x = factor(x, levels = c("0", "1 or more", as.character(1:max_p1))),
         share_pct = round(100 * inspections / n_rows, 1),
         small = inspections < 30,
         value_text = paste0(share_text(share_pct), "%", ifelse(small, "*", ""),
                             "\n(", fmt(inspections), ")"))
y_top3 <- max(fig03_plot$share_pct)

fig03 <- ggplot(fig03_plot, aes(x = x, y = share_pct, fill = group)) +
  geom_col(width = 0.72) +
  geom_text(aes(label = value_text), vjust = -0.2, lineheight = 0.9,
            size = FIG_BASE * 0.62 / .pt, colour = fig_ink[["text"]]) +
  scale_x_discrete(labels = c("0" = "0\n(none)", "1 or more" = "1 or\nmore")) +
  facet_grid(. ~ panel, scales = "free_x", space = "free_x") +
  scale_fill_manual(values = grp, guide = "none") +

  scale_y_continuous(limits = c(0, y_top3 * 1.2), expand = c(0, 0),
                     labels = function(x) paste0(x, "%")) +
  labs(title = paste0("2,751 inspections with at least one Priority 1 violation (59%) and\n",
                      "1,912 inspections with no Priority 1 violation (41%)"),
       x = p1_title,
       y = paste0("Share of inspections (% of ", fmt(n_rows), ")"),
       caption = paste0(SOURCE_NOTE, "\n",
                        "Labels: % of all ", fmt(n_rows), " inspections (count). ",
                        "* Fewer than 30 inspections.\n",
                        "The right-hand bars add up to the orange bar on the left.")) +
  theme_project(base_size = FIG_BASE) +
  theme(panel.grid.major.x = element_blank(),
        strip.text = element_text(size = rel(0.72), face = "bold", hjust = 0),
        panel.spacing.x = unit(1.5, "lines"))
save_figure(fig03, "fig03_priority1_count", width = FIG_WIDTH, height = 4.75,
            formats = c("png", "pdf"), dpi = 300)

fig03_summary <- data.frame(
  measure = c("Inspections (rows)",
              "No Priority 1 violation (n_priority1 = 0, pass_no_p1 = 1): n",
              "No Priority 1 violation: % of all",
              "At least one Priority 1 violation (n_priority1 >= 1, pass_no_p1 = 0): n",
              "At least one Priority 1 violation: % of all",
              "Exactly 1 Priority 1 violation: n", "2 or more: n", "2 or more: % of all",
              "Most Priority 1 violations in one inspection",
              "Mean Priority 1 violations per inspection",
              "Bars with fewer than 30 inspections"),
  value = c(fmt(n_rows), fmt(n_none), pct(n_none), fmt(n_some), pct(n_some),
            fmt(sum(dat$n_priority1 == 1)), fmt(sum(dat$n_priority1 >= 2)),
            pct(sum(dat$n_priority1 >= 2)), max_p1,
            format(round(mean(dat$n_priority1), 2), nsmall = 2),
            paste(fig03_table$n_priority1[fig03_table$inspections < 30], collapse = ", "))
)
write.csv(fig03_summary, file.path("output", "tables", "fig03_priority1_count_summary.csv"),
          row.names = FALSE)
cat("\nTable behind fig03 (output/tables/fig03_priority1_count_summary.csv):\n")
print(fig03_summary, row.names = FALSE)
cat("\nPer-bar counts (output/tables/fig03_priority1_count.csv):\n")
print(select(fig03_table, n_priority1, pass_no_p1, inspections, share_pct, fewer_than_30),
      row.names = FALSE)

# ---- fig04: sub-question 4, inspections by facility risk level --------------
# One bar per risk level (1, 2, 3), in order, each in its fixed color from the
# project palette (one purple, light to dark). Each bar is labelled with its
# count and share; a bracket over levels 2 and 3 gives their combined total,
# the comparison the analyst wants seen first (level 1 against 2 and 3).
fig04_table <- dat %>%
  count(risk_level, name = "inspections") %>%
  mutate(risk_level = as.character(risk_level),
         group = fig_label("risk_level", risk_level),
         share_pct = round(100 * inspections / n_rows, 1),
         fewer_than_30 = ifelse(inspections < 30, "yes", ""))
stopifnot(sum(fig04_table$inspections) == n_rows)

# Same numbers as the sub-question 4 table from 06_explore.R?
q04 <- read.csv(file.path("output", "tables", "q04_risk_level.csv"), check.names = FALSE)
stopifnot(all(fig04_table$inspections ==
              q04[[2]][match(fig04_table$risk_level, as.character(q04[[1]]))]))
write.csv(fig04_table, file.path("output", "tables", "fig04_risk_level.csv"), row.names = FALSE)

# Review fixes (prompt-log row 59):
#  1. Two bars: Risk Level 1 against Risk Levels 2 and 3 combined (stacked
#     Level 2 + Level 3), so the 82.5% against 17.5% comparison is drawn.
#  2. A subtitle gives the city's definition of the levels (dictionary p. 1,
#     as quoted in the codebook): set from food preparation, not from
#     inspection results.
#  3. Palette changed so Level 1 is the darkest (most food preparation);
#     the largest bar is no longer the palest.
#  4. Distinct restaurants are given beside the inspection counts.
#  5. The axis is in % (the title's unit) and the subtitle names the comparison.
fig04_table <- fig04_table %>%
  left_join(dat %>% mutate(risk_level = as.character(risk_level)) %>%
              group_by(risk_level) %>% summarise(restaurants = n_distinct(facility_id)),
            by = "risk_level")
n_l1  <- fig04_table$inspections[fig04_table$risk_level == "1"]
n_l23 <- n_rows - n_l1
r_l1  <- fig04_table$restaurants[fig04_table$risk_level == "1"]
r_l23 <- sum(fig04_table$restaurants[fig04_table$risk_level != "1"])
bars4 <- c("Risk Level 1", "Risk Levels 2 and 3")
fig04_plot <- fig04_table %>%
  mutate(bar = factor(ifelse(risk_level == "1", bars4[1], bars4[2]), levels = bars4),
         # Level 2 at the bottom of the stacked bar, Level 3 on top
         group = factor(group, levels = rev(levels(group))))
fig04_totals <- data.frame(bar = factor(bars4, levels = bars4),
                           share = c(100 * n_l1, 100 * n_l23) / n_rows,
                           label = c(paste0(pct(n_l1), "%\n", fmt(n_l1), " inspections\n",
                                            fmt(r_l1), " restaurants"),
                                     paste0(pct(n_l23), "%\n", fmt(n_l23), " inspections\n",
                                            fmt(r_l23), " restaurants")))
seg4 <- fig04_table %>% filter(risk_level != "1") %>%
  mutate(bar = factor(bars4[2], levels = bars4),
         y = ifelse(risk_level == "2", share_pct / 2,
                    fig04_table$share_pct[fig04_table$risk_level == "2"] + share_pct / 2),
         label = paste0("Level ", risk_level, ": ", sprintf("%.1f", share_pct), "% (",
                        fmt(inspections), " inspections, ", fmt(restaurants), " restaurants)"))

fig04 <- ggplot(fig04_plot, aes(x = bar, y = share_pct)) +
  geom_col(aes(fill = group), width = 0.55, colour = "white", linewidth = 0.6) +
  geom_text(data = fig04_totals, aes(x = bar, y = share, label = label), vjust = -0.15,
            lineheight = 0.9, size = FIG_BASE * 0.68 / .pt, colour = fig_ink[["text"]]) +
  # labels for the two parts of the stacked bar, to its right
  geom_segment(data = seg4, aes(x = 2.29, xend = 2.36, y = y, yend = c(y[1], y[2] + 3)),
               colour = fig_ink[["text_muted"]], linewidth = 0.3) +
  geom_text(data = seg4, aes(x = 2.38, y = c(y[1], y[2] + 3), label = label), hjust = 0,
            size = FIG_BASE * 0.6 / .pt, colour = fig_ink[["text"]]) +
  scale_fill_project("risk_level", guide = "none") +
  scale_x_discrete(expand = expansion(add = c(0.5, 1.6))) +
  scale_y_continuous(limits = c(0, 100), breaks = seq(0, 100, 25), expand = c(0, 0),
                     labels = function(x) paste0(x, "%")) +
  coord_cartesian(clip = "off") +
  labs(title = paste0("3,848 of inspections with a Facility Risk Level 1 (82.5%), 707 of\n",
                      "inspections with a Facility Risk Level 2 (15.2%), and 108 inspections\n",
                      "with a Facility Risk Level 3 (2.3%)."),
       subtitle = paste0("Level 1 against Levels 2 and 3 combined. The city sets the level from ",
                         "food preparation, not inspection results:\n",
                         "1 = typically full-service restaurants; 2 = do not prepare large ",
                         "amounts of food in advance;\n3 = very limited food handling, ",
                         "often pre-packaged items (data dictionary, RiskLevel)."),
       x = axis_title("risk_level"),
       y = paste0("Share of inspections (% of ", fmt(n_rows), ")"),
       caption = paste0(SOURCE_NOTE, "\n",
                        "Bars count inspections; restaurants are distinct ",
                        axis_title("facility_id"), " (each has one risk level).")) +
  theme_project(base_size = FIG_BASE) +
  theme(panel.grid.major.x = element_blank(),
        plot.title = element_text(size = rel(0.95)),
        plot.subtitle = element_text(size = rel(0.72)))
save_figure(fig04, "fig04_risk_level", width = FIG_WIDTH, height = 5.5,
            formats = c("png", "pdf"), dpi = 300)
write.csv(fig04_table, file.path("output", "tables", "fig04_risk_level.csv"), row.names = FALSE)

fig04_summary <- data.frame(
  measure = c("Inspections (rows)",
              "Risk Level 1: n", "Risk Level 1: % of all",
              "Risk Level 2: n", "Risk Level 2: % of all",
              "Risk Level 3: n", "Risk Level 3: % of all",
              "Levels 2 and 3 combined: n", "Levels 2 and 3 combined: % of all",
              "Levels with fewer than 30 inspections",
              "Risk Level 1: distinct restaurants", "Levels 2 and 3: distinct restaurants",
              "Risk Level 2: distinct restaurants", "Risk Level 3: distinct restaurants"),
  value = c(fmt(n_rows),
            fmt(n_l1), pct(n_l1),
            fmt(fig04_table$inspections[2]), pct(fig04_table$inspections[2]),
            fmt(fig04_table$inspections[3]), pct(fig04_table$inspections[3]),
            fmt(n_l23), pct(n_l23),
            ifelse(any(fig04_table$inspections < 30),
                   paste(fig04_table$risk_level[fig04_table$inspections < 30], collapse = ", "),
                   "none"),
            fmt(r_l1), fmt(r_l23),
            fmt(fig04_table$restaurants[2]), fmt(fig04_table$restaurants[3]))
)
write.csv(fig04_summary, file.path("output", "tables", "fig04_risk_level_summary.csv"),
          row.names = FALSE)
cat("\nTable behind fig04 (output/tables/fig04_risk_level_summary.csv):\n")
print(fig04_summary, row.names = FALSE)

# ---- fig05: sub-question 5, inspection scores by neighborhood ---------------
# One horizontal box plot of `score` per neighborhood, sorted by median score
# (ties: by mean, then name, the same order as the q05 table), with the
# number of inspections (n) beside each name. Box: first to third quartile;
# line in the box: median; whiskers: up to 1.5 x the box length; dots:
# inspections beyond the whiskers. Neighborhoods with fewer than 30
# inspections have a hollow box. The 84 neighborhoods are split into two
# panels on the same score scale; the inspections with no neighborhood are
# shown last, below a dashed line, and not ranked (as in figure 2).
fig05_stats <- dat %>%
  mutate(neighborhood = ifelse(is.na(neighborhood), NO_NBHD, as.character(neighborhood))) %>%
  group_by(neighborhood) %>%
  summarise(inspections = n(),
            median = median(score), mean = round(mean(score), 2),
            q1 = quantile(score, 0.25, type = 7), q3 = quantile(score, 0.75, type = 7),
            min = min(score), max = max(score), .groups = "drop") %>%
  arrange(desc(median), desc(mean), neighborhood) %>%
  mutate(fewer_than_30 = ifelse(inspections < 30, "yes", ""))
stopifnot(sum(fig05_stats$inspections) == n_rows)

# Same numbers as the sub-question 5 table from 06_explore.R?
q05 <- read.csv(file.path("output", "tables", "q05_score_by_neighborhood.csv"), check.names = FALSE)
q05_check <- merge(fig05_stats, setNames(q05[, 2:5], c("neighborhood", "n5", "med5", "mean5")),
                   by = "neighborhood")
stopifnot(nrow(q05_check) == nrow(fig05_stats),
          all(q05_check$inspections == q05_check$n5),
          all(q05_check$median == q05_check$med5),
          all(abs(q05_check$mean - q05_check$mean5) < 0.006))

real5 <- filter(fig05_stats, neighborhood != NO_NBHD) %>% mutate(rank = row_number())
n_real5 <- nrow(real5)
half5 <- ceiling(n_real5 / 2)
fig05_stats <- bind_rows(real5, filter(fig05_stats, neighborhood == NO_NBHD) %>%
                           mutate(rank = NA_integer_))
write.csv(fig05_stats, file.path("output", "tables", "fig05_score_by_neighborhood.csv"),
          row.names = FALSE)

# Review fixes (prompt-log row 62):
#  1. Neighborhoods with 30 or more inspections are ranked on their own (left
#     panel); those with fewer than 30 are listed apart (right panel), so the
#     smallest groups no longer sit at the top and bottom of one ranking.
#  2. The score axis shows 70 to 100, where the boxes are; the statistics
#     still use every score, and each row says how many scores fall below 70.
#  3. A subtitle says what is drawn (scores) and box height grows with the
#     number of inspections, so the title's point about counts can be seen.
#  4. Groups under 30 are drawn as a median dot and a min-to-max line, not a
#     box built from a handful of scores.
#  5. One ranked list per panel, larger text; the all-inspections median is a
#     solid line, and the no-neighborhood row sits on a grey band.
X_MIN5 <- 70
city_median <- median(dat$score)
panel5 <- c(paste0("30 or more inspections (", sum(real5$inspections >= 30), ")"),
            paste0("Fewer than 30 (", sum(real5$inspections < 30), ")"))
row_label <- function(name, n) paste0(name, " (", fmt(n), ")")
fig05_order <- fig05_stats %>%
  mutate(big = inspections >= 30,
         label = row_label(ifelse(neighborhood == NO_NBHD, NO_NBHD_LABEL, neighborhood),
                           inspections),
         panel = factor(ifelse(big, panel5[1], panel5[2]), levels = panel5),
         # within each panel: ranked by median (then mean, name); no neighborhood last
         sort_key = ifelse(neighborhood == NO_NBHD, Inf, seq_len(n())))
below5 <- dat %>%
  mutate(neighborhood = ifelse(is.na(neighborhood), NO_NBHD, as.character(neighborhood))) %>%
  group_by(neighborhood) %>% summarise(below = sum(score < X_MIN5), .groups = "drop")
fig05_order <- left_join(fig05_order, below5, by = "neighborhood") %>%
  arrange(panel, sort_key) %>%
  # scores below the axis are counted in the row name
  mutate(label = ifelse(below > 0,
                        paste0(sub("\\)$", "", label), "; ", below, " below ", X_MIN5, ")"),
                        label))
lab_levels <- rev(fig05_order$label)
fig05_order$label <- factor(fig05_order$label, levels = lab_levels)

fig05_plot <- dat %>%
  mutate(neighborhood = ifelse(is.na(neighborhood), NO_NBHD, as.character(neighborhood))) %>%
  inner_join(select(fig05_order, neighborhood, label, panel, big), by = "neighborhood")
nbhd_row <- filter(fig05_order, neighborhood == NO_NBHD)

fig05 <- ggplot() +
  # grey band behind the no-neighborhood row
  geom_tile(data = mutate(nbhd_row, x = (X_MIN5 + 100.5) / 2, w = 100.5 - X_MIN5),
            aes(x = x, y = label, width = w), height = 1, fill = "#F0F0F0") +
  geom_vline(xintercept = city_median, colour = fig_ink[["text_muted"]], linewidth = 0.4) +
  # 30 or more: box plots, height growing with the number of inspections
  geom_boxplot(data = filter(fig05_plot, big), aes(x = score, y = label),
               fill = fig_ink[["box_fill"]], colour = fig_ink[["single"]], varwidth = TRUE,
               linewidth = 0.35, outlier.size = 0.5, outlier.colour = fig_ink[["single"]],
               outlier.alpha = 0.7, median.linewidth = 0.9) +
  # fewer than 30: median dot and min-to-max line
  geom_segment(data = filter(fig05_order, !big),
               aes(x = pmax(min, X_MIN5), xend = max, y = label, yend = label),
               colour = fig_ink[["single"]], linewidth = 0.4) +
  geom_point(data = filter(fig05_order, !big), aes(x = median, y = label),
             colour = fig_ink[["single"]], size = 1.6) +
  facet_wrap(~ panel, ncol = 2, scales = "free_y") +
  scale_x_continuous(breaks = seq(X_MIN5, 100, 10), expand = c(0, 0)) +
  scale_y_discrete(expand = expansion(add = 0.7)) +
  coord_cartesian(xlim = c(X_MIN5, 100.5), clip = "on") +
  labs(title = paste0("Neighborhoods ranked in the top 5 and and bottom 8 have less inspections,\n",
                      "and everything between that shows consistent high inspection numbers,\n",
                      "with the exception of some outliers"),
       subtitle = paste0("Inspection scores by neighborhood, ranked by median score. ",
                         "Number of inspections in brackets;\n",
                         "on the left, a taller box means more inspections. ",
                         "Vertical line: median of all ", fmt(n_rows), " inspections (",
                         city_median, ")."),
       x = axis_title("score"),
       y = paste0(axis_title("neighborhood"), " (inspections)"),
       caption = paste0(SOURCE_NOTE, "\n",
                        "Left: box = middle half, line = median, dots = scores beyond 1.5 x ",
                        "the box length. Right: dot = median, line = lowest to highest.\n",
                        "Axis starts at ", X_MIN5, "; \"k below ", X_MIN5, "\" counts scores off the axis ",
                        "(", sum(dat$score < X_MIN5), " in all), still used in every box. ",
                        "Grey band: ", fmt(sum(is.na(dat$neighborhood))),
                        " inspections\nwith no neighborhood recorded (not ranked).")) +
  theme_project(base_size = FIG_BASE) +
  theme(axis.text.y = element_text(size = rel(0.58)),
        axis.text.x = element_text(size = rel(0.68)),
        panel.grid.major.y = element_blank(),
        panel.spacing.x = unit(1, "lines"),
        strip.text = element_text(size = rel(0.68), face = "bold", hjust = 0),
        plot.title = element_text(size = rel(0.95)),
        plot.subtitle = element_text(size = rel(0.72)))
# The right-hand panel has no boxes, so ggplot warns that it cannot size
# them there ("no non-missing arguments to max"); only that warning is muted.
withCallingHandlers(
  save_figure(fig05, "fig05_score_by_neighborhood", width = FIG_WIDTH, height = 9.5,
              formats = c("png", "pdf"), dpi = 300),
  warning = function(w) if (grepl("no non-missing arguments to max", conditionMessage(w)))
    invokeRestart("muffleWarning"))

fig05_summary <- data.frame(
  measure = c("Inspections (rows)", "Neighborhoods ranked", "Inspections with no neighborhood",
              "Median score, all inspections",
              "Highest median: neighborhood (n)", "Highest median",
              "Lowest median: neighborhood (n)", "Lowest median",
              "Neighborhoods with median 100", "Neighborhoods with median below 90",
              "Neighborhoods with fewer than 30 inspections",
              "Top 5 by median: inspections (n)", "Bottom 8 by median: inspections (n)",
              "Ranks 6 to 76: inspections (n)"),
  value = c(fmt(n_rows), n_real5, fmt(sum(is.na(dat$neighborhood))), city_median,
            row_label(real5$neighborhood[1], real5$inspections[1]), real5$median[1],
            row_label(real5$neighborhood[n_real5], real5$inspections[n_real5]),
            real5$median[n_real5],
            sum(real5$median == 100), sum(real5$median < 90),
            sum(real5$inspections < 30),
            fmt(sum(real5$inspections[1:5])),
            fmt(sum(real5$inspections[(n_real5 - 7):n_real5])),
            fmt(sum(real5$inspections[6:(n_real5 - 8)])))
)
write.csv(fig05_summary, file.path("output", "tables", "fig05_score_by_neighborhood_summary.csv"),
          row.names = FALSE)
cat("\nTable behind fig05 (output/tables/fig05_score_by_neighborhood_summary.csv):\n")
print(fig05_summary, row.names = FALSE)
cat("\nTop 5 and bottom 8 by median (all rows in output/tables/fig05_score_by_neighborhood.csv):\n")
print(as.data.frame(real5[c(1:5, (n_real5 - 7):n_real5),
                          c("rank", "neighborhood", "inspections", "median", "mean", "q1", "q3")]),
      row.names = FALSE)

# ---- fig06: sub-question 6, share of inspections with a Priority 1 violation
# Ranked dot plot: one dot per neighborhood at the share of its inspections
# with pass_no_p1 = 0 (at least one Priority 1 violation), ranked from the
# highest share (ties: more inspections first, then name, as in the q06
# table), with the number of inspections (n) beside each name. As in figure
# 5, neighborhoods with 30 or more inspections are ranked in the left panel
# and those with fewer than 30 in the right panel; the inspections with no
# neighborhood sit on a grey band, not ranked. Vertical line: the share for
# all inspections.
fig06_stats <- dat %>%
  mutate(neighborhood = ifelse(is.na(neighborhood), NO_NBHD, as.character(neighborhood))) %>%
  group_by(neighborhood) %>%
  summarise(inspections = n(), with_p1 = sum(pass_no_p1 == 0), .groups = "drop") %>%
  mutate(share_pct = round(100 * with_p1 / inspections, 1)) %>%
  arrange(desc(share_pct), desc(inspections), neighborhood) %>%
  mutate(fewer_than_30 = ifelse(inspections < 30, "yes", ""))
stopifnot(sum(fig06_stats$inspections) == n_rows)

# Same numbers as the sub-question 6 table from 06_explore.R?
q06 <- read.csv(file.path("output", "tables", "q06_priority1_share_by_neighborhood.csv"),
                check.names = FALSE)
q06_check <- merge(fig06_stats, setNames(q06[, 2:5], c("neighborhood", "n6", "k6", "p6")),
                   by = "neighborhood")
stopifnot(nrow(q06_check) == nrow(fig06_stats),
          all(q06_check$inspections == q06_check$n6),
          all(q06_check$with_p1 == q06_check$k6),
          all(q06_check$share_pct == q06_check$p6))

city_share6 <- round(100 * sum(dat$pass_no_p1 == 0) / n_rows, 1)
real6 <- filter(fig06_stats, neighborhood != NO_NBHD)
panel6 <- c(paste0("30 or more inspections (", sum(real6$inspections >= 30), ")"),
            paste0("Fewer than 30 (", sum(real6$inspections < 30), ")"))
fig06_order <- fig06_stats %>%
  mutate(big = inspections >= 30,
         rank_in_panel = ifelse(neighborhood == NO_NBHD, NA_integer_,
                                ave(seq_along(big), big, FUN = seq_along)),
         label = paste0(ifelse(neighborhood == NO_NBHD, NO_NBHD_LABEL, neighborhood),
                        " (", fmt(with_p1), " of ", fmt(inspections), ")"),
         panel = factor(ifelse(big, panel6[1], panel6[2]), levels = panel6),
         sort_key = ifelse(neighborhood == NO_NBHD, Inf, seq_len(n()))) %>%
  arrange(panel, sort_key)
# rank within each panel, counting only real neighborhoods
fig06_order <- fig06_order %>% group_by(panel) %>%
  mutate(rank_in_panel = ifelse(neighborhood == NO_NBHD, NA_integer_,
                                cumsum(neighborhood != NO_NBHD))) %>% ungroup()
# The right panel has fewer rows than the left; blank rows at its foot give
# both panels the same row height, so rows line up across the panels.
n_pad6 <- sum(fig06_order$panel == panel6[1]) - sum(fig06_order$panel == panel6[2])
pad6 <- data.frame(label = strrep(" ", seq_len(max(n_pad6, 0))), share_pct = 50,
                   panel = factor(panel6[2], levels = panel6))
fig06_order$label <- factor(fig06_order$label,
                            levels = rev(c(as.character(fig06_order$label), pad6$label)))
pad6$label <- factor(pad6$label, levels = levels(fig06_order$label))
write.csv(select(fig06_order, panel, rank_in_panel, neighborhood, inspections, with_p1,
                 share_pct, fewer_than_30),
          file.path("output", "tables", "fig06_priority1_share_by_neighborhood.csv"),
          row.names = FALSE)
nbhd_row6 <- filter(fig06_order, neighborhood == NO_NBHD)
p1_col <- fig_colors("pass_no_p1")[["At least one Priority 1 violation"]]

# Rows named in the title: the top 5 by share and the top 5 by number of
# inspections, each on a tinted band.
real_sorted6 <- filter(fig06_stats, neighborhood != NO_NBHD)
hl_levels6 <- c("Top 5 by share (first two lines of the title)",
                "Top 5 by number of inspections (last two lines)")
hl6 <- bind_rows(
  mutate(filter(fig06_order, neighborhood %in% head(real_sorted6$neighborhood, 5)),
         group = hl_levels6[1]),
  mutate(filter(fig06_order, neighborhood %in%
                  head(arrange(real_sorted6, desc(inspections)), 5)$neighborhood),
         group = hl_levels6[2])) %>%
  mutate(group = factor(group, levels = hl_levels6), x = 50, w = 100)
stopifnot(nrow(hl6) == 10)
city_lab6 <- data.frame(panel = factor(panel6, levels = panel6), x = city_share6,
                        label = paste0("All inspections: ", sprintf("%.1f", city_share6), "%"))

fig06 <- ggplot(fig06_order, aes(x = share_pct, y = label)) +
  # one blank layer with every row (and the padding) first, so the rows keep
  # their rank order; later layers only use rows already on the axis
  geom_blank(data = bind_rows(select(fig06_order, label, share_pct, panel), pad6)) +
  geom_tile(data = mutate(nbhd_row6, x = 50, w = 100), aes(x = x, y = label, width = w),
            height = 1, fill = "#F0F0F0") +
  geom_tile(data = hl6, aes(x = x, y = label, width = w, fill = group), height = 1) +
  geom_segment(aes(x = 0, xend = 100, yend = label), colour = fig_ink[["grid"]],
               linewidth = 0.3) +
  geom_vline(xintercept = city_share6, colour = fig_ink[["text_muted"]], linewidth = 0.4) +
  geom_text(data = city_lab6, aes(x = x, y = I(1), label = label), inherit.aes = FALSE,
            hjust = 1.04, vjust = 1.6, size = 2.6, colour = fig_ink[["text_muted"]]) +
  geom_point(aes(size = inspections), colour = p1_col) +
  facet_wrap(~ panel, ncol = 2, scales = "free_y") +
  scale_fill_manual(values = setNames(c(fig_ink[["tint_p1"]], fig_ink[["box_fill"]]),
                                      hl_levels6), name = NULL) +
  scale_size(range = c(0.6, 3.2), limits = c(1, max(fig06_order$inspections)),
             breaks = c(5, 30, 100, 300, 700), name = "Inspections (dot area)") +
  scale_x_continuous(limits = c(0, 100), breaks = seq(0, 100, 25), expand = c(0, 0),
                     labels = function(x) paste0(x, "%")) +
  scale_y_discrete(expand = expansion(add = c(0.7, 2.2))) +
  coord_cartesian(clip = "off") +
  guides(fill = guide_legend(order = 1, ncol = 1),
         size = guide_legend(order = 2, nrow = 1)) +
  labs(title = paste0("Top 5 by share: Lind - Bohanon (12), Folwell (8), Camden Industrial (5), ",
                      "Cleveland (9),\nSouth Uptown (44). All of them, except for South Uptown, ",
                      "have fewer than 30 rows.\nTop 5 overall: Downtown West (748), Whittier (318), ",
                      "North Loop (222), Marcy Holmes (179),\nProspect Park - East River Road (136)."),
       subtitle = paste0("Share of each neighborhood's inspections with at least one Priority 1 ",
                         "violation, ranked highest first.\nBrackets: inspections with a violation ",
                         "of all inspections. Vertical line: all ", fmt(n_rows),
                         " inspections (", fmt(sum(dat$pass_no_p1 == 0)), ", ",
                         sprintf("%.1f", city_share6), "%)."),
       x = paste0("Inspections with at least one Priority 1 violation\n",
                  "(% of the neighborhood's inspections)"),
       y = axis_title("neighborhood"),
       caption = paste0(SOURCE_NOTE, "\n",
                        "Dot: % of the neighborhood's inspections with ",
                        axis_title("pass_no_p1", blank = "pass_no_p1"), " = 0 ",
                        "(at least one Priority 1 violation); dot area grows with inspections.\n",
                        "Grey band: ", fmt(sum(is.na(dat$neighborhood))),
                        " inspections with no neighborhood recorded (not ranked).")) +
  theme_project(base_size = FIG_BASE) +
  theme(axis.text.y = element_text(size = rel(0.58)),
        axis.text.x = element_text(size = rel(0.68)),
        axis.title.x = element_text(size = rel(0.72)),
        axis.title.y = element_text(size = rel(0.66), angle = 90,
                                    colour = fig_ink[["text_muted"]]),
        panel.grid.major.y = element_blank(),
        panel.spacing.x = unit(1.2, "lines"),
        legend.box = "vertical",
        legend.box.just = "left",
        legend.title = element_text(size = rel(0.62), colour = fig_ink[["text_muted"]]),
        legend.text = element_text(size = rel(0.62)),
        legend.key.height = unit(0.8, "lines"),
        legend.margin = margin(0, 0, 0, 0),
        legend.spacing.y = unit(2, "pt"),
        strip.text = element_text(size = rel(0.68), face = "bold", hjust = 0,
                                  margin = margin(b = 8)),
        plot.title = element_text(size = rel(0.85)),
        plot.subtitle = element_text(size = rel(0.72)))
save_figure(fig06, "fig06_priority1_share_by_neighborhood", width = FIG_WIDTH, height = 10,
            formats = c("png", "pdf"), dpi = 300)

top_share <- head(filter(fig06_stats, neighborhood != NO_NBHD), 5)
top_n <- head(arrange(filter(fig06_stats, neighborhood != NO_NBHD), desc(inspections)), 5)
big6 <- filter(fig06_order, big, neighborhood != NO_NBHD)
fig06_summary <- data.frame(
  measure = c("Inspections (rows)", "With at least one Priority 1 violation: n (% of all)",
              "Neighborhoods: 30 or more inspections / fewer than 30",
              "Inspections with no neighborhood: n (% with a Priority 1 violation)",
              paste0("Top 5 by share, ", 1:5),
              paste0("Top 5 by inspections, ", 1:5),
              "Highest share among neighborhoods with 30 or more",
              "Lowest share among neighborhoods with 30 or more",
              "Neighborhoods at 100%", "Neighborhoods at 0%"),
  value = c(fmt(n_rows),
            paste0(fmt(sum(dat$pass_no_p1 == 0)), " (", sprintf("%.1f", city_share6), "%)"),
            paste0(nrow(big6), " / ", sum(real6$inspections < 30)),
            paste0(nbhd_row6$inspections, " (", nbhd_row6$share_pct, "%)"),
            paste0(top_share$neighborhood, ": ", top_share$with_p1, " of ", top_share$inspections,
                   " (", top_share$share_pct, "%)"),
            paste0(top_n$neighborhood, ": ", top_n$with_p1, " of ", top_n$inspections,
                   " (", top_n$share_pct, "%)"),
            paste0(big6$neighborhood[1], ": ", big6$with_p1[1], " of ", big6$inspections[1],
                   " (", big6$share_pct[1], "%)"),
            paste0(big6$neighborhood[nrow(big6)], ": ", big6$with_p1[nrow(big6)], " of ",
                   big6$inspections[nrow(big6)], " (", big6$share_pct[nrow(big6)], "%)"),
            paste(real6$neighborhood[real6$share_pct == 100], collapse = ", "),
            ifelse(any(real6$share_pct == 0),
                   paste(real6$neighborhood[real6$share_pct == 0], collapse = ", "), "none"))
)
write.csv(fig06_summary,
          file.path("output", "tables", "fig06_priority1_share_by_neighborhood_summary.csv"),
          row.names = FALSE)
cat("\nTable behind fig06 (output/tables/fig06_priority1_share_by_neighborhood_summary.csv):\n")
print(fig06_summary, row.names = FALSE, right = FALSE)
