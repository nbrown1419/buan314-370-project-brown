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
# Share of each neighborhood's inspections with pass_no_p1 = 0 (at least one
# Priority 1 violation). The table is ranked from the highest share (ties:
# more inspections first, then name, as in the q06 table); the figure is a
# scatter plot of that share against the number of inspections (see below).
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
                        " (", fmt(inspections), ")"),
         panel = factor(ifelse(big, panel6[1], panel6[2]), levels = panel6),
         sort_key = ifelse(neighborhood == NO_NBHD, Inf, seq_len(n()))) %>%
  arrange(panel, sort_key)
# rank within each panel, counting only real neighborhoods
fig06_order <- fig06_order %>% group_by(panel) %>%
  mutate(rank_in_panel = ifelse(neighborhood == NO_NBHD, NA_integer_,
                                cumsum(neighborhood != NO_NBHD))) %>% ungroup()
fig06_order$label <- factor(fig06_order$label, levels = rev(fig06_order$label))
write.csv(select(fig06_order, panel, rank_in_panel, neighborhood, inspections, with_p1,
                 share_pct, fewer_than_30),
          file.path("output", "tables", "fig06_priority1_share_by_neighborhood.csv"),
          row.names = FALSE)
nbhd_row6 <- filter(fig06_order, neighborhood == NO_NBHD)
p1_col <- fig_colors("pass_no_p1")[["At least one Priority 1 violation"]]

# Scatter plot (revised after the review): share with a Priority 1 violation
# (vertical) against the number of inspections (horizontal, log scale), one
# point per neighborhood, all 84 in one panel. The ten neighborhoods named in
# the title are filled orange and labelled "k of n"; the rest are hollow grey.
# Horizontal line: the share for all inspections. Dashed vertical line: 30
# inspections, the cut used in figures 2 and 5.
top_share <- head(filter(fig06_stats, neighborhood != NO_NBHD), 5)
top_n <- head(arrange(filter(fig06_stats, neighborhood != NO_NBHD), desc(inspections)), 5)
named6 <- c(top_share$neighborhood, top_n$neighborhood)
fig06_pts <- fig06_stats %>%
  mutate(named = neighborhood %in% named6)
# Neighborhoods drawn at exactly the same place (same n and same count)
dup6 <- fig06_pts %>% filter(neighborhood != NO_NBHD) %>%
  group_by(inspections, with_p1) %>% filter(n() > 1) %>%
  summarise(names = paste(neighborhood, collapse = " and "), .groups = "drop") %>%
  mutate(txt = paste0(names, " (", with_p1, " of ", inspections, ")"))

# Label positions, placed by hand so no label covers a point or a line:
# lx, ly = where the label's anchor sits; hj = 0 left-aligned, 1 right, 0.5 centred.
lab6_pos <- data.frame(
  neighborhood = c("Camden Industrial", "Folwell", "Lind - Bohanon", "Cleveland", "South Uptown",
                   "Prospect Park - East River Road", "North Loop", "Whittier", "Marcy Holmes",
                   "Downtown West", NO_NBHD),
  lx = c(4.3, 8, 14, 7.8, 50, 300, 240, 420, 200, 700, 200),
  ly = c(100, 95, 100, 88.9, 86.4, 81, 72.5, 64, 55.5, 47, 32),
  hj = c(1, 0.5, 0, 1, 0, 0.5, 0, 0, 0, 0.5, 0.5),
  one_line = c(TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE))
lab6 <- fig06_pts %>% filter(named | neighborhood == NO_NBHD) %>%
  inner_join(lab6_pos, by = "neighborhood") %>%
  mutate(text = paste0(ifelse(neighborhood == NO_NBHD, NO_NBHD_LABEL, neighborhood),
                       ifelse(one_line, ", ", "\n"), with_p1, " of ", inspections))
stopifnot(nrow(lab6) == 11)

fig06 <- ggplot(filter(fig06_pts, neighborhood != NO_NBHD), aes(x = inspections, y = share_pct)) +
  geom_vline(xintercept = 30, colour = fig_ink[["axis"]], linewidth = 0.4, linetype = "dashed") +
  geom_hline(yintercept = city_share6, colour = fig_ink[["text_muted"]], linewidth = 0.4) +
  annotate("text", x = 0.85, y = city_share6 - 1.5, hjust = 0, vjust = 1, size = 2.7,
           colour = fig_ink[["text_muted"]], lineheight = 0.9,
           label = paste0("All ", fmt(n_rows), " inspections:\n", fmt(sum(dat$pass_no_p1 == 0)),
                          " (", sprintf("%.1f", city_share6), "%)")) +
  annotate("text", x = 31, y = 3, hjust = 0, vjust = 0, size = 3, colour = fig_ink[["text_muted"]],
           label = "30 inspections") +
  geom_point(data = function(d) filter(d, !named), shape = 21, size = 1.9, stroke = 0.5,
             colour = "#8C8C8C", fill = "white") +
  geom_point(data = nbhd_row6, shape = 24, size = 2.2, colour = fig_ink[["text"]],
             fill = "white") +
  geom_point(data = function(d) filter(d, named), shape = 21, size = 2.6, stroke = 0.4,
             colour = "white", fill = p1_col) +
  geom_segment(data = lab6, aes(xend = lx, yend = ly), colour = "#8C8C8C", linewidth = 0.3) +
  geom_label(data = lab6, aes(x = lx, y = ly, label = text, hjust = hj,
                              fontface = ifelse(neighborhood == NO_NBHD, "italic", "plain"),
                              colour = neighborhood == NO_NBHD),
             size = 2.7, lineheight = 0.9, fill = "white", linewidth = 0,
             label.padding = unit(0.08, "lines"), show.legend = FALSE) +
  scale_colour_manual(values = c(`FALSE` = fig_ink[["text"]], `TRUE` = fig_ink[["text_muted"]]),
                      guide = "none") +
  scale_x_log10(breaks = c(1, 3, 10, 30, 100, 300, 1000), labels = fmt,
                limits = c(0.8, 1100)) +
  scale_y_continuous(limits = c(0, 104), breaks = seq(0, 100, 25),
                     labels = function(x) paste0(x, "%"), expand = c(0.01, 0)) +
  coord_cartesian(clip = "off") +
  labs(title = paste0("Top 5 by share: Lind - Bohanon (12), Folwell (8), Camden Industrial (5), ",
                      "Cleveland (9),\nSouth Uptown (44). All of them, except for South Uptown, ",
                      "have fewer than 30 rows.\nTop 5 overall: Downtown West (748), Whittier (318), ",
                      "North Loop (222), Marcy Holmes (179),\nProspect Park - East River Road (136)."),
       subtitle = paste0("One point per neighborhood (", nrow(real6), "). Orange: the ten named ",
                         "in the title, labelled\n\"inspections with a Priority 1 violation of ",
                         "all inspections\". Grey: the other ", nrow(real6) - length(named6), "."),
       x = paste0("Routine inspections in the neighborhood (log scale)"),
       y = "Inspections with at least one\nPriority 1 violation (%)",
       caption = paste0(SOURCE_NOTE, "\n",
                        "Vertical position: % of the neighborhood's inspections with pass_no_p1 = 0. ",
                        "Triangle: ", fmt(nbhd_row6$inspections),
                        " inspections\nwith no neighborhood recorded. One point each for ",
                        paste(dup6$txt, collapse = "; "), ".\n",
                        "Counts for every neighborhood: ",
                        "output/tables/fig06_priority1_share_by_neighborhood.csv.")) +
  theme_project(base_size = FIG_BASE) +
  theme(axis.text = element_text(size = rel(0.68)),
        axis.title = element_text(size = rel(0.75)),
        panel.grid.minor = element_blank(),
        plot.title = element_text(size = rel(0.85)),
        plot.subtitle = element_text(size = rel(0.72)),
        plot.caption = element_text(size = rel(0.6)))
save_figure(fig06, "fig06_priority1_share_by_neighborhood", width = FIG_WIDTH, height = 6.5,
            formats = c("png", "pdf"), dpi = 300)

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

# ---- fig07: sub-question 7, mix of facility risk levels by neighborhood -----
# 100% stacked bar chart: one horizontal bar per neighborhood, split into the
# share of its inspections at Risk Level 1, 2 and 3 (darkest = Level 1, as in
# figure 4). Bars are ranked by the share at Levels 2 and 3 combined, highest
# first (ties: more inspections first, then name). Neighborhoods with 30 or
# more inspections are in the left panel; those with fewer than 30 are in the
# right panel, drawn as thin bars. Both panels start with a bar for all
# inspections on a grey band; the left one also has the inspections with no
# neighborhood on a grey band, not ranked. Right of each bar: the counts at
# Level 2 + Level 3. Dashed line: the Level 1 share for all inspections.
fig07_stats <- dat %>%
  mutate(neighborhood = ifelse(is.na(neighborhood), NO_NBHD, as.character(neighborhood))) %>%
  group_by(neighborhood) %>%
  summarise(inspections = n(),
            level1 = sum(risk_level == "1"), level2 = sum(risk_level == "2"),
            level3 = sum(risk_level == "3"), .groups = "drop") %>%
  mutate(level1_pct = round(100 * level1 / inspections, 1),
         level2_pct = round(100 * level2 / inspections, 1),
         level3_pct = round(100 * level3 / inspections, 1),
         level23 = level2 + level3,
         level23_pct = round(100 * level23 / inspections, 1),
         fewer_than_30 = ifelse(inspections < 30, "yes", "")) %>%
  arrange(desc(level23_pct), desc(inspections), neighborhood)
stopifnot(sum(fig07_stats$inspections) == n_rows,
          all(fig07_stats$level1 + fig07_stats$level23 == fig07_stats$inspections))

# Same numbers as the sub-question 7 table from 06_explore.R?
q07 <- read.csv(file.path("output", "tables", "q07_risk_level_by_neighborhood.csv"),
                check.names = FALSE)
q07_check <- merge(fig07_stats,
                   setNames(q07[, 1:8], c("neighborhood", "n7", "l1", "p1", "l2", "p2", "l3", "p3")),
                   by = "neighborhood")
stopifnot(nrow(q07_check) == nrow(fig07_stats),
          all(q07_check$inspections == q07_check$n7),
          all(q07_check$level1 == q07_check$l1), all(q07_check$level2 == q07_check$l2),
          all(q07_check$level3 == q07_check$l3),
          all(q07_check$level1_pct == q07_check$p1), all(q07_check$level2_pct == q07_check$p2),
          all(q07_check$level3_pct == q07_check$p3))

city_l1_7 <- round(100 * sum(dat$risk_level == "1") / n_rows, 1)
real7 <- filter(fig07_stats, neighborhood != NO_NBHD)
panel7 <- c(paste0("30 or more inspections (", sum(real7$inspections >= 30), ")"),
            paste0("Fewer than 30 (", sum(real7$inspections < 30), ")"))
fig07_order <- fig07_stats %>%
  mutate(big = inspections >= 30,
         label = paste0(ifelse(neighborhood == NO_NBHD, NO_NBHD_LABEL, neighborhood),
                        " (", fmt(inspections), ")"),
         panel = factor(ifelse(big, panel7[1], panel7[2]), levels = panel7),
         sort_key = ifelse(neighborhood == NO_NBHD, Inf, seq_len(n()))) %>%
  arrange(panel, sort_key) %>%
  group_by(panel) %>%
  mutate(rank_in_panel = ifelse(neighborhood == NO_NBHD, NA_integer_,
                                cumsum(neighborhood != NO_NBHD))) %>%
  ungroup()
fig07_order$label <- factor(fig07_order$label, levels = rev(fig07_order$label))
write.csv(select(fig07_order, panel, rank_in_panel, neighborhood, inspections,
                 level1, level1_pct, level2, level2_pct, level3, level3_pct,
                 level23, level23_pct, fewer_than_30),
          file.path("output", "tables", "fig07_risk_level_by_neighborhood.csv"),
          row.names = FALSE)

# Rows of the figure, top to bottom in each panel. Both panels get the same
# number of rows (blank rows pad the right panel), so bars line up across them.
CITY_LABEL <- paste0("All inspections (", fmt(n_rows), ")")
HEAD_LABEL <- " "
city7 <- dat %>% summarise(inspections = n(), level1 = sum(risk_level == "1"),
                           level2 = sum(risk_level == "2"), level3 = sum(risk_level == "3"))
rows7 <- bind_rows(
  lapply(panel7, function(pn) {
    ranked <- filter(fig07_order, panel == pn, neighborhood != NO_NBHD)
    nb <- if (pn == panel7[1]) {
      mutate(select(filter(fig07_order, neighborhood == NO_NBHD), inspections, level1, level2,
                    level3, label), label = as.character(label), kind = "reference")
    } else {
      data.frame(label = "\u00a0", kind = "pad")  # blank row opposite "No neighborhood"
    }
    bind_rows(
      mutate(city7, label = CITY_LABEL, kind = "reference"),
      nb,
      data.frame(label = HEAD_LABEL, kind = "header"),
      mutate(select(ranked, inspections, level1, level2, level3, label),
             label = as.character(label), kind = ifelse(pn == panel7[1], "big", "small"))) %>%
      mutate(panel = factor(pn, levels = panel7))
  }))
n_pad7 <- max(table(rows7$panel)) - min(table(rows7$panel))
short7 <- names(which.min(table(rows7$panel)))
rows7 <- bind_rows(rows7, data.frame(label = strrep(" ", seq_len(n_pad7) + 1), kind = "pad",
                                     panel = factor(short7, levels = panel7)))
stopifnot(length(unique(table(rows7$panel))) == 1)
# Row order: the two reference rows (or the blank opposite them), the header,
# then the ranked bars and the padding.
rows7$label <- factor(rows7$label,
                      levels = rev(unique(c(rows7$label[rows7$kind == "reference"], "\u00a0",
                                            rows7$label))))

# Long form: one row per bar and level, with unrounded shares so every bar
# adds to exactly 100%. Level 1 is drawn at the left of each bar.
bars7 <- filter(rows7, kind %in% c("reference", "big", "small"))
fig07_long <- bind_rows(
  transmute(bars7, label, panel, kind, level = "1", share = 100 * level1 / inspections),
  transmute(bars7, label, panel, kind, level = "2", share = 100 * level2 / inspections),
  transmute(bars7, label, panel, kind, level = "3", share = 100 * level3 / inspections)) %>%
  mutate(level = fig_label("risk_level", level),
         level = factor(level, levels = rev(levels(level))),  # stack 1 at the left
         bar_w = ifelse(kind == "small", 0.4, 0.8))
counts7 <- mutate(bars7, text = paste0(level2, " + ", level3))
bands7 <- filter(rows7, kind == "reference")
heads7 <- filter(rows7, kind == "header")
X_END7 <- 133

fig07 <- ggplot(fig07_long, aes(x = share, y = label)) +
  # first layer: every row, padding included, so the row order is set here
  geom_blank(data = rows7, aes(y = label), inherit.aes = FALSE) +
  geom_tile(data = bands7, aes(x = X_END7 / 2, y = label), width = X_END7, height = 1,
            fill = "#F0F0F0", inherit.aes = FALSE) +
  geom_col(aes(fill = level, width = bar_w), colour = "white", linewidth = 0.15) +
  geom_vline(xintercept = city_l1_7, colour = "#8C8C8C", linewidth = 0.4,
             linetype = "dashed") +
  geom_text(data = counts7, aes(x = 103, y = label, label = text), inherit.aes = FALSE,
            hjust = 0, size = 2.15, colour = fig_ink[["text"]]) +
  geom_text(data = heads7, aes(x = 103, y = label), label = "Level 2 + 3", inherit.aes = FALSE,
            hjust = 0, size = 2.15, fontface = "bold", colour = fig_ink[["text"]]) +
  geom_text(data = heads7, aes(x = city_l1_7 - 3, y = label),
            label = paste0("Level 1, all: ", sprintf("%.1f", city_l1_7), "%"),
            inherit.aes = FALSE, hjust = 1, size = 2.15, colour = fig_ink[["text_muted"]]) +
  facet_wrap(~ panel, ncol = 2, scales = "free_y") +
  scale_fill_project("risk_level", name = NULL) +
  scale_x_continuous(limits = c(0, X_END7), breaks = seq(0, 100, 25), expand = c(0, 0),
                     labels = function(x) paste0(x, "%")) +
  scale_y_discrete(expand = expansion(add = 0.7)) +
  coord_cartesian(clip = "off") +
  labs(title = "Neighborhoods show noticeably different risk-level mixes.",
       subtitle = paste0("Share of each neighborhood's inspections at each facility risk level, ",
                         "ranked by the share at\nLevels 2 and 3 (highest first). Inspections in ",
                         "brackets; right of each bar, the number at Level 2 + Level 3.\n",
                         "Dashed line: Level 1 share for all ", fmt(n_rows), " inspections (",
                         fmt(city7$level1), ", ", sprintf("%.1f", city_l1_7), "%)."),
       x = paste0(axis_title("risk_level"), ": % of the neighborhood's inspections"),
       y = paste0(axis_title("neighborhood"), " (inspections)"),
       caption = paste0(SOURCE_NOTE, "\n",
                        "Thin bars: neighborhoods with fewer than 30 inspections. Grey bands: all ",
                        "inspections, and the ", fmt(sum(is.na(dat$neighborhood))),
                        "\ninspections with no neighborhood recorded (not ranked). ",
                        "Counts for every bar: output/tables/fig07_risk_level_by_neighborhood.csv.")) +
  theme_project(base_size = FIG_BASE) +
  theme(axis.text.y = element_text(size = rel(0.58)),
        axis.text.x = element_text(size = rel(0.68)),
        axis.title.x = element_text(size = rel(0.75), hjust = 0.4),
        axis.title.y = element_text(size = rel(0.75)),
        legend.text = element_text(size = rel(0.7)),
        legend.key.size = unit(0.8, "lines"),
        legend.margin = margin(0, 0, 0, 0),
        panel.grid.major.y = element_blank(),
        panel.spacing.x = unit(0.8, "lines"),
        strip.text = element_text(size = rel(0.68), face = "bold", hjust = 0),
        plot.title = element_text(size = rel(0.85)),
        plot.subtitle = element_text(size = rel(0.72)),
        plot.caption = element_text(size = rel(0.6)))
save_figure(fig07, "fig07_risk_level_by_neighborhood", width = FIG_WIDTH, height = 9.5,
            formats = c("png", "pdf"), dpi = 300)

big7 <- filter(real7, inspections >= 30)
nb7 <- filter(fig07_stats, neighborhood == NO_NBHD)
row7 <- function(d) paste0(d$neighborhood, ": ", d$level23, " of ", d$inspections,
                           " at Level 2 or 3 (", sprintf("%.1f", d$level23_pct), "%)")
fig07_summary <- data.frame(
  measure = c("Inspections (rows)",
              "Risk Level 1: n (% of all)", "Risk Level 2: n (% of all)",
              "Risk Level 3: n (% of all)",
              "Neighborhoods: 30 or more inspections / fewer than 30",
              "Inspections with no neighborhood: Level 1 / 2 / 3",
              paste0("30 or more: highest share at Levels 2 and 3, ", 1:5),
              paste0("30 or more: lowest share at Levels 2 and 3, ", 1:5),
              "Neighborhoods with every inspection at Level 1 (n)",
              "Neighborhoods with any Level 3 inspection (n)"),
  value = c(fmt(n_rows),
            paste0(fmt(sum(dat$risk_level == "1")), " (", sprintf("%.1f", city_l1_7), "%)"),
            paste0(fmt(sum(dat$risk_level == "2")), " (", pct(sum(dat$risk_level == "2")), "%)"),
            paste0(fmt(sum(dat$risk_level == "3")), " (", pct(sum(dat$risk_level == "3")), "%)"),
            paste0(nrow(big7), " / ", sum(real7$inspections < 30)),
            paste0(nb7$level1, " / ", nb7$level2, " / ", nb7$level3, " of ", nb7$inspections),
            row7(head(big7, 5)), row7(tail(big7, 5)),
            paste0(sum(real7$level23 == 0), ": ",
                   paste(real7$neighborhood[real7$level23 == 0], collapse = ", ")),
            paste0(sum(real7$level3 > 0), " of ", nrow(real7)))
)
write.csv(fig07_summary, file.path("output", "tables", "fig07_risk_level_by_neighborhood_summary.csv"),
          row.names = FALSE)
cat("\nTable behind fig07 (output/tables/fig07_risk_level_by_neighborhood_summary.csv):\n")
print(fig07_summary, row.names = FALSE, right = FALSE)

# ---- fig08: sub-question 8, inspection score by Priority 1 result -----------
# Back-to-back bar chart (revised after the review): one row per score, the
# number of inspections with no Priority 1 violation (pass_no_p1 = 1) as a
# blue bar to the left of the centre and the number with at least one
# (pass_no_p1 = 0) as an orange bar to the right. Every score in the data is
# even, so rows run 70, 72, ..., 100; the few scores below 70 share one row at
# the bottom. Each group's median row is labelled and its mean is a dashed
# line; a line between 96 and 98 marks the highest score of the orange group.
fig08_stats <- dat %>%
  group_by(pass_no_p1) %>%
  summarise(inspections = n(), mean = round(mean(score), 2), median = median(score),
            q1 = unname(quantile(score, 0.25)), q3 = unname(quantile(score, 0.75)),
            min = min(score), max = max(score), .groups = "drop") %>%
  arrange(desc(pass_no_p1))
stopifnot(sum(fig08_stats$inspections) == n_rows)

# Same numbers as the sub-question 8 table from 06_explore.R?
q08 <- read.csv(file.path("output", "tables", "q08_score_by_priority1_result.csv"),
                check.names = FALSE)
q08$pass_no_p1 <- as.integer(substr(q08[[1]], 1, 1))
q08_check <- merge(fig08_stats, q08, by = "pass_no_p1")
stopifnot(nrow(q08_check) == 2,
          all(q08_check$inspections == q08_check[["Inspections (n)"]]),
          all(q08_check$mean == q08_check[["Inspection score - mean"]]),
          all(q08_check$median == q08_check[["Inspection score - median"]]),
          all(q08_check$q1 == q08_check[["Inspection score - first quartile"]]),
          all(q08_check$q3 == q08_check[["Inspection score - third quartile"]]),
          all(q08_check$min == q08_check[["Inspection score - minimum"]]),
          all(q08_check$max == q08_check[["Inspection score - maximum"]]))

grp8 <- fig_label("pass_no_p1", c("1", "0"))
fig08_stats <- mutate(fig08_stats,
                      group = fig_label("pass_no_p1", as.character(pass_no_p1)),
                      group = factor(group, levels = levels(grp8)),
                      x_label = paste0(group, "\n(", fmt(inspections), " inspections, ",
                                       pct(inspections), "%)"))
write.csv(select(fig08_stats, pass_no_p1, group, inspections, mean, median, q1, q3, min, max),
          file.path("output", "tables", "fig08_score_by_priority1_result.csv"), row.names = FALSE)
no8 <- filter(fig08_stats, pass_no_p1 == 1); yes8 <- filter(fig08_stats, pass_no_p1 == 0)
stopifnot(all(dat$score %% 2 == 0))  # every score is even, so one row per even score

# Rows: each even score from 70 to 100, and one row for all scores below 70
LOW8 <- 70; LOW_Y8 <- 66
counts8 <- dat %>%
  mutate(row_y = ifelse(score < LOW8, LOW_Y8, score)) %>%
  count(pass_no_p1, row_y, name = "inspections") %>%
  tidyr::complete(pass_no_p1, row_y = c(LOW_Y8, seq(LOW8, 100, 2)),
                  fill = list(inspections = 0L)) %>%
  mutate(row = ifelse(row_y == LOW_Y8, paste0("Below ", LOW8), as.character(row_y)),
         side = ifelse(pass_no_p1 == 1, -1, 1),
         group = fig_label("pass_no_p1", as.character(pass_no_p1)))
stopifnot(sum(counts8$inspections) == n_rows)
write.csv(arrange(counts8, desc(row_y), desc(pass_no_p1)) %>%
            transmute(score_row = row, pass_no_p1, inspections),
          file.path("output", "tables", "fig08_score_by_priority1_result_counts.csv"),
          row.names = FALSE)
low8 <- filter(dat, score < LOW8)
top_n8 <- sum(dat$score > yes8$max)            # inspections above the orange maximum
stopifnot(all(dat$pass_no_p1[dat$score > yes8$max] == 1))
inside8 <- sum(dat$pass_no_p1 == 1 & dat$score <= yes8$max)

blue8 <- fig_colors("pass_no_p1")[["No Priority 1 violation"]]
orng8 <- fig_colors("pass_no_p1")[["At least one Priority 1 violation"]]
X_LEFT8 <- -1250; X_RIGHT8 <- 1050
bar_txt8 <- filter(counts8, inspections > 0 | (pass_no_p1 == 0 & row_y > yes8$max)) %>%
  mutate(x = side * (inspections + 18), hj = ifelse(side < 0, 1, 0),
         text = paste0(fmt(inspections),
                       ifelse(row_y == ifelse(pass_no_p1 == 1, no8$median, yes8$median),
                              ifelse(side < 0, "  median ", "  median"), "")),
         text = ifelse(side < 0 & grepl("median", text), paste0("median  ", fmt(inspections)),
                       text))
means8 <- data.frame(side = c(-1, 1), y = c(no8$mean, yes8$mean),
                     col = c(blue8, orng8),
                     text = c(paste0("mean ", sprintf("%.1f", no8$mean)),
                              paste0("mean ", sprintf("%.1f", yes8$mean))))
y_breaks8 <- c(LOW_Y8, seq(LOW8, 100, 2))
y_labels8 <- c(paste0("Below ", LOW8, "\n(", min(low8$score), " to ", max(low8$score), ")"),
               seq(LOW8, 100, 2))

fig08 <- ggplot(counts8) +
  geom_rect(aes(xmin = 0, xmax = side * inspections, ymin = row_y - 0.8, ymax = row_y + 0.8,
                fill = group)) +
  geom_vline(xintercept = 0, colour = fig_ink[["text"]], linewidth = 0.4) +
  # mean of each group: a dashed line across its own side
  geom_segment(data = means8, aes(x = 0, xend = side * 900, y = y, yend = y),
               colour = fig_ink[["text"]], linewidth = 0.4, linetype = "dashed") +
  geom_text(data = means8, aes(x = side * 905, y = y, label = text,
                               hjust = ifelse(side < 0, 1, 0)),
            vjust = 0.5, size = 2.6, colour = fig_ink[["text"]]) +
  # highest score with a Priority 1 violation
  annotate("segment", x = X_LEFT8 * 0.98, xend = X_RIGHT8, y = yes8$max + 1, yend = yes8$max + 1,
           colour = fig_ink[["text_muted"]], linewidth = 0.4) +
  annotate("text", x = 80, y = 99, hjust = 0, vjust = 0.5, size = 2.6, lineheight = 0.95,
           colour = fig_ink[["text"]],
           label = paste0("No inspection with a Priority 1 violation\nscored above ", yes8$max,
                          ". All ", fmt(top_n8), " that scored\n98 or 100 had none.")) +
  annotate("text", x = 240, y = LOW8 + 4, hjust = 0, vjust = 0.5, size = 2.6, lineheight = 0.95,
           colour = fig_ink[["text"]],
           label = paste0("At ", yes8$max, " and below, both groups:\n", fmt(inside8), " of ",
                          fmt(no8$inspections), " inspections with no Priority 1\nviolation (",
                          sprintf("%.1f", 100 * inside8 / no8$inspections),
                          "%) and all ", fmt(yes8$inspections), " with one.")) +
  # white behind the count labels so the dashed mean lines pass behind them
  geom_label(data = bar_txt8, aes(x = x, y = row_y, label = text, hjust = hj),
             size = 2.4, colour = fig_ink[["text"]], fill = "white", linewidth = 0,
             label.padding = unit(0.06, "lines")) +
  annotate("text", x = -30, y = 104.2, hjust = 1, size = 3, fontface = "bold", colour = blue8,
           label = paste0("No Priority 1 violation (", fmt(no8$inspections), ")")) +
  annotate("text", x = 30, y = 104.2, hjust = 0, size = 3, fontface = "bold", colour = orng8,
           label = paste0("At least one Priority 1 violation (", fmt(yes8$inspections), ")")) +
  scale_fill_project("pass_no_p1", guide = "none") +
  scale_x_continuous(limits = c(X_LEFT8, X_RIGHT8), breaks = seq(-1000, 1000, 250),
                     labels = function(x) fmt(abs(x)), expand = c(0, 0)) +
  scale_y_continuous(breaks = y_breaks8, labels = y_labels8, limits = c(LOW_Y8 - 1, 105.2),
                     expand = c(0, 0)) +
  coord_cartesian(clip = "off") +
  labs(title = paste0("Inspections with no Priority 1 violation have a higher median and ",
                      "tighter\nupper distribution, while those with at least one Priority 1 ",
                      "violation\nscore lower on average with a wider spread."),
       subtitle = paste0("Number of inspections at each score: no Priority 1 violation to the ",
                         "left, at least one\nto the right. Every score is even. Dashed lines: ",
                         "each group's mean."),
       x = "Inspections (number)",
       y = axis_title("score"),
       caption = paste0(SOURCE_NOTE, "\n", "Bottom row: the ", nrow(low8),
                        " inspections scoring below ", LOW8, " (",
                        sum(low8$pass_no_p1 == 1), " with no Priority 1 violation, ",
                        sum(low8$pass_no_p1 == 0), " with one).")) +
  theme_project(base_size = FIG_BASE) +
  theme(axis.text.x = element_text(size = rel(0.68)),
        axis.text.y = element_text(size = rel(0.62), lineheight = 0.85),
        axis.title = element_text(size = rel(0.75)),
        panel.grid.major.y = element_blank(),
        panel.grid.minor = element_blank(),
        plot.title = element_text(size = rel(0.85)),
        plot.subtitle = element_text(size = rel(0.72)),
        plot.caption = element_text(size = rel(0.6)))
save_figure(fig08, "fig08_score_by_priority1_result", width = FIG_WIDTH, height = 6.5,
            formats = c("png", "pdf"), dpi = 300)

fig08_summary <- data.frame(
  measure = c("Inspections (rows)",
              "No Priority 1 violation: n (% of all)",
              "At least one Priority 1 violation: n (% of all)",
              "Median score: no / at least one", "Middle half (Q1 to Q3): no / at least one",
              "Mean score: no / at least one", "Range (min to max): no / at least one",
              "No-violation inspections scoring 100: n (% of group)",
              "At-least-one inspections scoring 97 or more: n (% of group)",
              "No-violation inspections scoring within the other group's range (32 to 96): n (%)"),
  value = c(fmt(n_rows),
            paste0(fmt(no8$inspections), " (", pct(no8$inspections), "%)"),
            paste0(fmt(yes8$inspections), " (", pct(yes8$inspections), "%)"),
            paste0(no8$median, " / ", yes8$median),
            paste0(no8$q1, " to ", no8$q3, " / ", yes8$q1, " to ", yes8$q3),
            paste0(sprintf("%.2f", no8$mean), " / ", sprintf("%.2f", yes8$mean)),
            paste0(no8$min, " to ", no8$max, " / ", yes8$min, " to ", yes8$max),
            {k <- sum(dat$pass_no_p1 == 1 & dat$score == 100)
             paste0(fmt(k), " (", sprintf("%.1f", 100 * k / no8$inspections), "%)")},
            {k <- sum(dat$pass_no_p1 == 0 & dat$score >= 97)
             paste0(fmt(k), " (", sprintf("%.1f", 100 * k / yes8$inspections), "%)")},
            {k <- sum(dat$pass_no_p1 == 1 & dat$score >= yes8$min & dat$score <= yes8$max)
             paste0(fmt(k), " (", sprintf("%.1f", 100 * k / no8$inspections), "%)")})
)
write.csv(fig08_summary, file.path("output", "tables", "fig08_score_by_priority1_result_summary.csv"),
          row.names = FALSE)
cat("\nTable behind fig08 (output/tables/fig08_score_by_priority1_result_summary.csv):\n")
print(fig08_summary, row.names = FALSE, right = FALSE)

# ---- fig09: sub-question 9, neighborhoods by year --------------------------
# Dot plot (revised after the review): one row per neighborhood with 30 or
# more inspections over all years, ranked by its all-years share with at least
# one Priority 1 violation (pass_no_p1 = 0). Each row has four dots, one per
# year, in the project's year colors, placed at that year's share minus the
# city's share that year (percentage points), so the centre line is "the same
# as the city that year". Rows whose dots sit on the same side of the city in
# every year are tinted (orange: above in all years; blue: below). The
# neighborhoods with fewer than 30 inspections, and the inspections with no
# neighborhood, are in the cell table but not drawn.
fig09_cells <- dat %>%
  mutate(neighborhood = ifelse(is.na(neighborhood), NO_NBHD, as.character(neighborhood))) %>%
  group_by(neighborhood, year) %>%
  summarise(inspections = n(), median = median(score), with_p1 = sum(pass_no_p1 == 0),
            .groups = "drop") %>%
  mutate(share_pct = round(100 * with_p1 / inspections, 1))
stopifnot(sum(fig09_cells$inspections) == n_rows)

# Same numbers as the sub-question 9 table from 06_explore.R?
q09 <- read.csv(file.path("output", "tables", "q09_neighborhood_by_year.csv"), check.names = FALSE)
q09_check <- merge(fig09_cells,
                   setNames(q09[, c(1, 2, 4:7)], c("neighborhood", "year", "n9", "m9", "k9", "p9")),
                   by = c("neighborhood", "year"))
stopifnot(nrow(q09_check) == nrow(fig09_cells), nrow(q09) == nrow(fig09_cells),
          all(q09_check$inspections == q09_check$n9), all(q09_check$median == q09_check$m9),
          all(q09_check$with_p1 == q09_check$k9), all(q09_check$share_pct == q09_check$p9))

city9 <- dat %>% group_by(year) %>%
  summarise(city_n = n(), city_k = sum(pass_no_p1 == 0), city_median = median(score),
            .groups = "drop") %>%
  mutate(city_share = 100 * city_k / city_n)

fig09_rows <- fig09_cells %>%
  group_by(neighborhood) %>%
  summarise(n_all = sum(inspections), k_all = sum(with_p1), .groups = "drop") %>%
  mutate(share_all = 100 * k_all / n_all) %>%
  arrange(desc(share_all), desc(n_all), neighborhood)
fig09_cells <- fig09_cells %>%
  left_join(city9, by = "year") %>%
  mutate(diff_pp = 100 * with_p1 / inspections - city_share,
         side = ifelse(diff_pp > 0, "above", ifelse(diff_pp < 0, "below", "equal")))
write.csv(fig09_cells %>%
            left_join(select(fig09_rows, neighborhood, n_all, share_all), by = "neighborhood") %>%
            arrange(desc(share_all), desc(n_all), neighborhood, year) %>%
            transmute(neighborhood, all_years_inspections = n_all, year, inspections,
                      median_score = median, with_p1, share_pct,
                      city_share_pct = round(city_share, 1), diff_from_city_pp = round(diff_pp, 1),
                      drawn = ifelse(neighborhood != NO_NBHD & n_all >= 30, "yes", "")),
          file.path("output", "tables", "fig09_neighborhood_by_year.csv"), row.names = FALSE)

big9 <- filter(fig09_rows, neighborhood != NO_NBHD, n_all >= 30)
plot9 <- fig09_cells %>% filter(neighborhood %in% big9$neighborhood)
stopifnot(all(table(plot9$neighborhood) == 4))  # every drawn neighborhood has all 4 years
pattern9 <- plot9 %>% group_by(neighborhood) %>%
  summarise(above = sum(side == "above"), below = sum(side == "below"),
            med_all = NA_real_, .groups = "drop") %>%
  mutate(pattern = case_when(above == 4 ~ "above", below == 4 ~ "below", TRUE ~ "mixed"))
med9 <- dat %>% filter(neighborhood %in% big9$neighborhood) %>%
  group_by(neighborhood = as.character(neighborhood)) %>%
  summarise(med_all = median(score), .groups = "drop")
rows9 <- big9 %>% left_join(select(pattern9, -med_all), by = "neighborhood") %>%
  left_join(med9, by = "neighborhood") %>%
  mutate(rank = row_number(),
         label = paste0(neighborhood, " (", k_all, " of ", fmt(n_all), "; median ", med_all, ")"),
         right = ifelse(pattern == "mixed", paste0(above, " of 4 above"),
                        ifelse(pattern == "above", "4 of 4 above", "4 of 4 below")))
plot9 <- plot9 %>% left_join(select(rows9, neighborhood, rank, label), by = "neighborhood") %>%
  mutate(y = rank + (year - 2024.5) * 0.17,   # 2023 at the top of each row, 2026 at the bottom
         year_f = fig_label("year", as.character(year)))
X_LIM9 <- c(-65, 60)  # lowest difference is -61.5 (Northeast Park 2023, 0 of 7)
bands9 <- filter(rows9, pattern != "mixed")
tint9 <- c(above = fig_sequential$p1_orange[1], below = fig_sequential$score_blue[1])
city_lab9 <- paste0(city9$year, ": ", sprintf("%.1f", city9$city_share), "%", collapse = ", ")

fig09 <- ggplot(plot9) +
  geom_rect(data = bands9, aes(xmin = X_LIM9[1], xmax = X_LIM9[2] + 32, ymin = rank - 0.5,
                               ymax = rank + 0.5, fill = pattern), inherit.aes = FALSE) +
  scale_fill_manual(values = tint9, guide = "none") +
  geom_vline(xintercept = 0, colour = fig_ink[["text"]], linewidth = 0.45) +
  geom_segment(data = rows9, aes(x = X_LIM9[1], xend = X_LIM9[2], y = rank, yend = rank),
               colour = fig_ink[["grid"]], linewidth = 0.3, inherit.aes = FALSE) +
  geom_point(aes(x = pmin(pmax(diff_pp, X_LIM9[1]), X_LIM9[2]), y = y, colour = year_f),
             size = 1.5) +
  scale_colour_project("year", name = NULL) +
  geom_text(data = rows9, aes(x = X_LIM9[2] + 3, y = rank, label = right,
                              fontface = ifelse(pattern == "mixed", "plain", "bold")),
            hjust = 0, size = 2.3, colour = fig_ink[["text"]], inherit.aes = FALSE) +
  annotate("text", x = 2, y = 0.1, hjust = 0, vjust = 0, size = 2.3,
           colour = fig_ink[["text_muted"]], label = "Above the city ->") +
  annotate("text", x = -2, y = 0.1, hjust = 1, vjust = 0, size = 2.3,
           colour = fig_ink[["text_muted"]], label = "<- Below the city") +
  scale_x_continuous(limits = c(X_LIM9[1], X_LIM9[2] + 32), breaks = seq(-60, 60, 20),
                     labels = function(x) ifelse(x > 0, paste0("+", x), as.character(x)),
                     expand = c(0, 0)) +
  scale_y_reverse(breaks = rows9$rank, labels = rows9$label, expand = c(0, 0),
                  limits = c(nrow(rows9) + 0.6, -0.6)) +
  coord_cartesian(clip = "off") +
  labs(title = "A few chronically high- or lower-performing neighborhoods reoccur each year.",
       subtitle = paste0("Share of each neighborhood's inspections with at least one Priority 1 ",
                         "violation, minus the city's share that\nyear (",
                         city_lab9, "). One dot per year. Shaded rows: on the same side of\n",
                         "the city in all four years (orange above, blue below). Ranked by the ",
                         "all-years share, highest first."),
       x = "Difference from the city's share that year (percentage points)",
       y = paste0(axis_title("neighborhood"),
                  "\n(inspections with a Priority 1 violation of all; median score)"),
       caption = paste0(SOURCE_NOTE, "\n", nrow(rows9), " neighborhoods with 30 or more ",
                        "inspections over all years (", fmt(sum(rows9$n_all)), " inspections; ",
                        "each year has ", min(plot9$inspections), " to ", max(plot9$inspections),
                        "). Not drawn: ", sum(fig09_rows$neighborhood != NO_NBHD & fig09_rows$n_all < 30),
                        " neighborhoods with fewer\nthan 30 (",
                        fmt(sum(fig09_rows$n_all[fig09_rows$neighborhood != NO_NBHD & fig09_rows$n_all < 30])),
                        " inspections) and ", fmt(sum(is.na(dat$neighborhood))),
                        " with no neighborhood; all are in output/tables/fig09_neighborhood_by_year.csv.")) +
  theme_project(base_size = FIG_BASE) +
  theme(axis.text.y = element_text(size = rel(0.55)),
        axis.text.x = element_text(size = rel(0.65)),
        axis.title = element_text(size = rel(0.7)),
        panel.grid.major.y = element_blank(),
        panel.grid.minor = element_blank(),
        legend.text = element_text(size = rel(0.65)),
        legend.key.size = unit(0.7, "lines"),
        legend.margin = margin(0, 0, 0, 0),
        plot.title = element_text(size = rel(0.85)),
        plot.subtitle = element_text(size = rel(0.68)),
        plot.caption = element_text(size = rel(0.55)))
save_figure(fig09, "fig09_neighborhood_by_year", width = FIG_WIDTH, height = 9.5,
            formats = c("png", "pdf"), dpi = 300)

# Summary: the city each year, and which neighborhoods (30 or more inspections)
# rank in the top or bottom 5 by share each year and sit on one side of the
# city in all four years.
ranked9 <- plot9 %>% group_by(year) %>% arrange(desc(share_pct), desc(inspections), neighborhood,
                                                .by_group = TRUE)
top9 <- ranked9 %>% slice_head(n = 5)
bot9 <- ranked9 %>% arrange(share_pct, desc(inspections), neighborhood, .by_group = TRUE) %>%
  slice_head(n = 5)
repeat9 <- function(d) {
  r <- d %>% ungroup() %>% count(neighborhood, name = "years") %>% filter(years >= 2) %>%
    arrange(desc(years), neighborhood)
  if (nrow(r) == 0) "none" else paste0(r$neighborhood, " (", r$years, ")", collapse = ", ")
}
cell9 <- function(d) paste0(d$neighborhood, " ", d$with_p1, "/", d$inspections, collapse = "; ")
side_list9 <- function(pt) {
  r <- filter(rows9, pattern == pt)
  paste0(nrow(r), ": ", if (nrow(r) == 0) "none" else
    paste0(r$neighborhood, " (", r$k_all, " of ", r$n_all, ")", collapse = ", "))
}
fig09_summary <- data.frame(
  measure = c("Inspections (rows)",
              "Neighborhoods drawn (30 or more inspections) / their inspections",
              "Not drawn: neighborhoods with fewer than 30 / no neighborhood (inspections)",
              paste0("City ", city9$year, ": inspections, median score, with a Priority 1 violation"),
              "Above the city's share in all 4 years",
              "Below the city's share in all 4 years",
              paste0("Top 5 by share, ", 2023:2026, ": with/inspections"),
              "In the top 5 in 2 or more years (years)",
              paste0("Bottom 5 by share, ", 2023:2026, ": with/inspections"),
              "In the bottom 5 in 2 or more years (years)"),
  value = c(fmt(n_rows),
            paste0(nrow(rows9), " / ", fmt(sum(rows9$n_all))),
            paste0(sum(fig09_rows$neighborhood != NO_NBHD & fig09_rows$n_all < 30), " (",
                   fmt(sum(fig09_rows$n_all[fig09_rows$neighborhood != NO_NBHD &
                                              fig09_rows$n_all < 30])), ") / ",
                   fmt(sum(is.na(dat$neighborhood)))),
            paste0(fmt(city9$city_n), ", ", city9$city_median, ", ", fmt(city9$city_k), " (",
                   sprintf("%.1f", city9$city_share), "%)"),
            side_list9("above"), side_list9("below"),
            sapply(2023:2026, function(yr) cell9(filter(top9, year == yr))),
            repeat9(top9),
            sapply(2023:2026, function(yr) cell9(filter(bot9, year == yr))),
            repeat9(bot9))
)
stopifnot(sum(rows9$n_all) + sum(fig09_rows$n_all[fig09_rows$n_all < 30 &
                                                    fig09_rows$neighborhood != NO_NBHD]) +
            sum(is.na(dat$neighborhood)) == n_rows)
write.csv(fig09_summary, file.path("output", "tables", "fig09_neighborhood_by_year_summary.csv"),
          row.names = FALSE)
cat("\nTable behind fig09 (output/tables/fig09_neighborhood_by_year_summary.csv):\n")
print(fig09_summary, row.names = FALSE, right = FALSE)

# ---- fig10: sub-question 10, Priority 1 result by the previous result -------
# Paired dot plot (revised after the review): one row for each neighborhood
# with 30 or more inspections that have a previous result, ranked by the gap
# between its two dots, largest first. On each row: the share of inspections
# with at least one Priority 1 violation (pass_no_p1 = 0) after a previous
# violation (prev_pass_no_p1 = 0, orange, drawn just above the row line) and
# after none (prev_pass_no_p1 = 1, blue, just below), joined by a grey line,
# and a grey dot for inspections with no earlier routine inspection in the data
# (prev_pass_no_p1 missing). Reference rows on a grey band at the top: all
# neighborhoods, the 53 neighborhoods with fewer than 30 such inspections
# pooled into one row, and the inspections with no neighborhood. A column at
# the right gives the counts behind the orange and blue dots and the gap.
# Shares count inspections, not restaurants.
prev_lab10 <- c("0" = "Previous: at least one Priority 1 violation",
                "1" = "Previous: no Priority 1 violation")
fig10_cells <- dat %>%
  filter(!is.na(prev_pass_no_p1)) %>%
  mutate(neighborhood = ifelse(is.na(neighborhood), NO_NBHD, as.character(neighborhood))) %>%
  group_by(neighborhood, prev_pass_no_p1) %>%
  summarise(inspections = n(), with_p1 = sum(pass_no_p1 == 0), .groups = "drop") %>%
  mutate(share_pct = round(100 * with_p1 / inspections, 1))
no_prev10 <- filter(dat, is.na(prev_pass_no_p1))
first10 <- no_prev10 %>%
  mutate(neighborhood = ifelse(is.na(neighborhood), NO_NBHD, as.character(neighborhood))) %>%
  group_by(neighborhood) %>%
  summarise(inspections_first = n(), with_p1_first = sum(pass_no_p1 == 0), .groups = "drop")
stopifnot(sum(fig10_cells$inspections) + nrow(no_prev10) == n_rows)

# Same numbers as the sub-question 10 table from 06_explore.R?
q10 <- read.csv(file.path("output", "tables", "q10_priority1_by_previous_result.csv"),
                check.names = FALSE)
q10 <- setNames(q10[, 1:5], c("neighborhood", "prev", "n10", "k10", "p10"))
q10 <- filter(q10, !grepl("^None", prev)) %>%
  mutate(prev_pass_no_p1 = as.integer(sub("^Previous ([01]).*", "\\1", prev)))
q10_check <- merge(fig10_cells, q10, by = c("neighborhood", "prev_pass_no_p1"))
stopifnot(nrow(q10_check) == nrow(fig10_cells), nrow(q10) == nrow(fig10_cells),
          all(q10_check$inspections == q10_check$n10), all(q10_check$with_p1 == q10_check$k10),
          all(q10_check$share_pct == q10_check$p10))

all10 <- dat %>% filter(!is.na(prev_pass_no_p1)) %>% group_by(prev_pass_no_p1) %>%
  summarise(inspections = n(), with_p1 = sum(pass_no_p1 == 0), .groups = "drop") %>%
  mutate(share_pct = round(100 * with_p1 / inspections, 1), neighborhood = "(all)")
wide10 <- bind_rows(fig10_cells, all10) %>%
  tidyr::pivot_wider(id_cols = neighborhood, names_from = prev_pass_no_p1,
                     values_from = c(inspections, with_p1, share_pct)) %>%
  mutate(across(starts_with("inspections_"), ~ tidyr::replace_na(.x, 0L)),
         n_prev = inspections_0 + inspections_1,
         gap_pp = share_pct_0 - share_pct_1,
         kind = case_when(neighborhood == "(all)" ~ "all",
                          neighborhood == NO_NBHD ~ "none",
                          n_prev >= 30 ~ "big", TRUE ~ "small")) %>%
  arrange(is.na(gap_pp), desc(gap_pp), desc(n_prev), neighborhood)
panel10 <- c(paste0("30 or more inspections (", sum(wide10$kind == "big"), ")"),
             paste0("Fewer than 30 (", sum(wide10$kind == "small"), ")"))
ALL_LABEL10 <- paste0("All neighborhoods (", fmt(all10$inspections[all10$prev_pass_no_p1 == 0]),
                      " / ", fmt(all10$inspections[all10$prev_pass_no_p1 == 1]), ")")
wide10 <- mutate(wide10,
                 label = ifelse(kind == "all", ALL_LABEL10,
                                paste0(ifelse(kind == "none", NO_NBHD_LABEL, neighborhood), " (",
                                       inspections_0, " / ", inspections_1, ")")))
write.csv(filter(wide10, kind != "all") %>%
            transmute(panel = ifelse(kind == "big", panel10[1],
                                     ifelse(kind == "small", panel10[2], "Not ranked")),
                      neighborhood,
                      after_p1_inspections = inspections_0, after_p1_with_p1 = with_p1_0,
                      after_p1_share_pct = share_pct_0,
                      after_none_inspections = inspections_1, after_none_with_p1 = with_p1_1,
                      after_none_share_pct = share_pct_1, gap_pp = round(gap_pp, 1)) %>%
            left_join(first10, by = "neighborhood") %>%
            rename(no_earlier_inspections = inspections_first,
                   no_earlier_with_p1 = with_p1_first),
          file.path("output", "tables", "fig10_priority1_by_previous_result.csv"),
          row.names = FALSE, na = "")

# Rows of the figure, top to bottom: three reference rows on a grey band, a
# blank row, then the neighborhoods with 30 or more inspections that have a
# previous result, ranked by the gap. The 53 smaller neighborhoods are pooled.
small10 <- filter(wide10, kind == "small")
pool10 <- dat %>%
  filter(!is.na(prev_pass_no_p1), as.character(neighborhood) %in% small10$neighborhood) %>%
  group_by(prev_pass_no_p1) %>%
  summarise(inspections = n(), with_p1 = sum(pass_no_p1 == 0), .groups = "drop")
POOL_LABEL10 <- paste0(nrow(small10), " neighborhoods with fewer than 30, pooled")
pool_row10 <- data.frame(
  neighborhood = "(pooled)", kind = "pooled",
  inspections_0 = pool10$inspections[pool10$prev_pass_no_p1 == 0],
  with_p1_0 = pool10$with_p1[pool10$prev_pass_no_p1 == 0],
  inspections_1 = pool10$inspections[pool10$prev_pass_no_p1 == 1],
  with_p1_1 = pool10$with_p1[pool10$prev_pass_no_p1 == 1]) %>%
  mutate(share_pct_0 = round(100 * with_p1_0 / inspections_0, 1),
         share_pct_1 = round(100 * with_p1_1 / inspections_1, 1),
         gap_pp = share_pct_0 - share_pct_1)
first_pool10 <- filter(first10, neighborhood %in% small10$neighborhood) %>%
  summarise(neighborhood = "(pooled)", inspections_first = sum(inspections_first),
            with_p1_first = sum(with_p1_first))
first_all10 <- data.frame(neighborhood = "(all)", inspections_first = nrow(no_prev10),
                          with_p1_first = sum(no_prev10$pass_no_p1 == 0))
rows10 <- bind_rows(filter(wide10, kind == "all"), pool_row10, filter(wide10, kind == "none"),
                    data.frame(neighborhood = "(blank)", kind = "blank"),
                    filter(wide10, kind == "big")) %>%
  left_join(bind_rows(first10, first_pool10, first_all10), by = "neighborhood") %>%
  mutate(row = row_number(),
         label = case_when(kind == "all" ~ "All neighborhoods",
                           kind == "pooled" ~ POOL_LABEL10,
                           kind == "none" ~ NO_NBHD_LABEL,
                           kind == "blank" ~ "",
                           TRUE ~ neighborhood),
         share_first = round(100 * with_p1_first / inspections_first, 1),
         counts = ifelse(kind == "blank", NA,
                         paste0(fmt(with_p1_0), "/", fmt(inspections_0))),
         counts1 = ifelse(kind == "blank", NA, paste0(fmt(with_p1_1), "/", fmt(inspections_1))),
         gap_txt = ifelse(kind == "blank", NA,
                          paste0(ifelse(gap_pp > 0, "+", ""), sprintf("%.1f", gap_pp))))
stopifnot(sum(rows10$inspections_0 + rows10$inspections_1, na.rm = TRUE) ==
            2 * sum(all10$inspections))  # the all row plus every other row
OFF10 <- 0.17  # orange just above the row line, blue just below, so equal shares stay visible
dots10 <- bind_rows(
  transmute(filter(rows10, kind != "blank"), row, y = row - OFF10, x = share_pct_0, inspections = inspections_0,
            group = prev_lab10[["0"]]),
  transmute(filter(rows10, kind != "blank"), row, y = row + OFF10, x = share_pct_1, inspections = inspections_1,
            group = prev_lab10[["1"]]),
  transmute(filter(rows10, kind != "blank"), row, y = row, x = share_first,
            inspections = inspections_first, group = "No earlier routine inspection")) %>%
  filter(!is.na(x)) %>%
  mutate(group = factor(group, levels = c(prev_lab10, "No earlier routine inspection")))
cols10 <- fig_colors("prev_pass_no_p1")
cols10 <- setNames(cols10[c(prev_lab10, "No earlier routine inspection")],
                   c(prev_lab10, "No earlier routine inspection"))
n_rows10 <- nrow(rows10)
X_COL10 <- c(counts = 121, counts1 = 140, gap = 157)

fig10 <- ggplot(rows10) +
  geom_tile(data = filter(rows10, kind %in% c("all", "pooled", "none")),
            aes(x = 80, y = row), width = 160, height = 1, fill = "#F0F0F0") +
  geom_vline(xintercept = c(rows10$share_pct_0[1], rows10$share_pct_1[1]),
             colour = cols10[prev_lab10], linewidth = 0.3, linetype = "dashed", alpha = 0.7) +
  geom_segment(data = filter(rows10, kind != "blank"),
               aes(x = share_pct_1, xend = share_pct_0, y = row + OFF10, yend = row - OFF10),
               colour = "#9E9E9E", linewidth = 0.5) +
  geom_point(data = filter(dots10, group == "No earlier routine inspection"),
             aes(x = x, y = y, colour = group), size = 1.7, shape = 18) +
  geom_point(data = filter(dots10, group != "No earlier routine inspection"),
             aes(x = x, y = y, colour = group), size = 2) +
  scale_colour_manual(values = cols10, name = NULL, breaks = names(cols10),
                      labels = c("After a Priority 1 violation", "After no Priority 1 violation",
                                 "No earlier routine inspection")) +
  guides(colour = guide_legend(override.aes = list(shape = c(16, 16, 18), size = 2.4))) +
  geom_text(data = filter(rows10, kind != "blank"), aes(x = X_COL10[["counts"]], y = row, label = counts),
            hjust = 1, size = 2.3, colour = cols10[[1]]) +
  geom_text(data = filter(rows10, kind != "blank"), aes(x = X_COL10[["counts1"]], y = row, label = counts1),
            hjust = 1, size = 2.3, colour = cols10[[2]]) +
  geom_text(data = filter(rows10, kind != "blank"), aes(x = X_COL10[["gap"]], y = row, label = gap_txt),
            hjust = 1, size = 2.3, colour = fig_ink[["text"]]) +
  annotate("text", x = X_COL10, y = 4, hjust = 1, size = 2.2, fontface = "bold",
           colour = c(cols10[[1]], cols10[[2]], fig_ink[["text"]]),
           label = c("After\nviolation", "After\nnone", "Gap\n(points)"), lineheight = 0.85) +
  scale_x_continuous(limits = c(0, 160), breaks = seq(0, 100, 25), expand = c(0, 0),
                     labels = function(x) paste0(x, "%")) +
  scale_y_reverse(breaks = rows10$row[rows10$kind != "blank"],
                  labels = rows10$label[rows10$kind != "blank"],
                  expand = expansion(add = 0.6)) +
  coord_cartesian(clip = "off") +
  labs(title = paste0("Restaurants with a previous Priority 1 violation will show a higher rate\n",
                      "of a repeat Priority 1 violations than those without one."),
       subtitle = paste0("Share of inspections with at least one Priority 1 violation, by the ",
                         "result of the same restaurant's\nprevious routine inspection. Shares ",
                         "count inspections: ", fmt(sum(all10$inspections)),
                         " inspections of ", fmt(n_distinct(dat$facility_id[!is.na(dat$prev_pass_no_p1)])),
                         " restaurants have a previous result.\nRows: the ",
                         sum(wide10$kind == "big"), " neighborhoods with 30 or more such ",
                         "inspections, ranked by the gap, largest first."),
       x = "Inspections with at least one Priority 1 violation (% of the group's inspections)",
       y = NULL,
       caption = paste0(SOURCE_NOTE, "\n",
                        "Right columns: inspections with a violation / all inspections in each ",
                        "group, and the gap between the two shares.\nDashed lines: all ",
                        "neighborhoods. Grey diamond: inspections with no earlier routine ",
                        "inspection of the restaurant (", fmt(nrow(no_prev10)), " in all).\n",
                        "Per-neighborhood counts, the pooled neighborhoods included: ",
                        "output/tables/fig10_priority1_by_previous_result.csv.")) +
  theme_project(base_size = FIG_BASE) +
  theme(axis.text.y = element_text(size = rel(0.6)),
        axis.text.x = element_text(size = rel(0.62)),
        axis.title.x = element_text(size = rel(0.68), hjust = 0.3),
        panel.grid.major.y = element_blank(),
        panel.grid.minor = element_blank(),
        legend.text = element_text(size = rel(0.62)),
        legend.margin = margin(0, 0, 0, 0),
        plot.title = element_text(size = rel(0.85)),
        plot.subtitle = element_text(size = rel(0.66)),
        plot.caption = element_text(size = rel(0.55)))
save_figure(fig10, "fig10_priority1_by_previous_result", width = FIG_WIDTH, height = 8,
            formats = c("png", "pdf"), dpi = 300)

real10 <- filter(wide10, kind %in% c("big", "small"))
both10 <- filter(real10, !is.na(gap_pp))
big10 <- filter(both10, kind == "big")
gap_row10 <- function(d) paste0(d$neighborhood, ": ", d$with_p1_0, "/", d$inspections_0, " vs ",
                                d$with_p1_1, "/", d$inspections_1, " (",
                                ifelse(d$gap_pp > 0, "+", ""), sprintf("%.1f", d$gap_pp), ")")
a0 <- filter(all10, prev_pass_no_p1 == 0); a1 <- filter(all10, prev_pass_no_p1 == 1)
fig10_summary <- data.frame(
  measure = c("Inspections (rows)",
              "With a previous routine inspection / without one",
              "Restaurants behind the inspections with a previous result",
              "Pooled row (neighborhoods with fewer than 30): after a violation / after none",
              "After a Priority 1 violation: with one again (%)",
              "After no Priority 1 violation: with one (%)",
              "No earlier inspection: with a Priority 1 violation (%)",
              "Neighborhoods: 30 or more with a previous result / fewer than 30",
              "Neighborhoods with both groups / with only one",
              "Neighborhoods where the after-violation share is higher / lower / equal",
              "Same, 30 or more only",
              paste0("30 or more: largest gaps, ", 1:3),
              paste0("30 or more: smallest gaps, ", 1:3)),
  value = c(fmt(n_rows),
            paste0(fmt(sum(all10$inspections)), " / ", fmt(nrow(no_prev10))),
            fmt(n_distinct(dat$facility_id[!is.na(dat$prev_pass_no_p1)])),
            paste0(pool_row10$with_p1_0, " of ", pool_row10$inspections_0, " (",
                   sprintf("%.1f", pool_row10$share_pct_0), "%) / ", pool_row10$with_p1_1, " of ",
                   pool_row10$inspections_1, " (", sprintf("%.1f", pool_row10$share_pct_1), "%)"),
            paste0(fmt(a0$with_p1), " of ", fmt(a0$inspections), " (", sprintf("%.1f", a0$share_pct), "%)"),
            paste0(fmt(a1$with_p1), " of ", fmt(a1$inspections), " (", sprintf("%.1f", a1$share_pct), "%)"),
            paste0(fmt(sum(no_prev10$pass_no_p1 == 0)), " of ", fmt(nrow(no_prev10)), " (",
                   sprintf("%.1f", 100 * mean(no_prev10$pass_no_p1 == 0)), "%)"),
            paste0(sum(real10$kind == "big"), " / ", sum(real10$kind == "small")),
            paste0(nrow(both10), " / ", nrow(real10) - nrow(both10)),
            paste0(sum(both10$gap_pp > 0), " / ", sum(both10$gap_pp < 0), " / ", sum(both10$gap_pp == 0)),
            paste0(sum(big10$gap_pp > 0), " / ", sum(big10$gap_pp < 0), " / ", sum(big10$gap_pp == 0)),
            gap_row10(head(big10, 3)), gap_row10(tail(big10, 3)))
)
write.csv(fig10_summary, file.path("output", "tables", "fig10_priority1_by_previous_result_summary.csv"),
          row.names = FALSE)
cat("\nTable behind fig10 (output/tables/fig10_priority1_by_previous_result_summary.csv):\n")
print(fig10_summary, row.names = FALSE, right = FALSE)
