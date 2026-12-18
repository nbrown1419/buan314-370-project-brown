# 07_figure_style.R
# Checks the project colors (scripts/figure_style.R) for color-vision
# deficiency, saves them for the HTML report, and draws a sample figure
# showing every category in its color. Reads no data.
#
# Writes:
#   output/tables/figure_palette.csv     every category and its color
#   output/tables/figure_palette_check.csv  the color-vision check, pair by pair
#   docs/figure_colors.css                the same colors as CSS variables,
#                                         to copy into docs/index.html's <style>
#   output/figures/style_sample.png       sample figure

source("scripts/figure_style.R")

# ---- 1. Color-vision check --------------------------------------------------
# Rules (thresholds from the Machado 2009 / OKLab method):
#   every pair within a variable, under protanopia and deuteranopia:
#     distance >= 8 (clearly different); tritanopia is reported too
#   categorical variables: normal-vision distance >= 15 for every pair
#   ordered variables: lightness steps one way (up or down) by at least 0.06
#   every color has contrast >= 3 against white, except the lightest step of
#   an ordered scale, which needs >= 2 and always gets a label or outline
checks <- list()
for (v in unique(fig_palette$variable)) {
  p <- fig_palette[fig_palette$variable == v, ]
  for (i in seq_len(nrow(p) - 1)) for (j in (i + 1):nrow(p)) {
    d <- sapply(c("normal", "protan", "deutan", "tritan"),
                function(k) fig_color_distance(p$hex[i], p$hex[j], k))
    checks[[length(checks) + 1]] <- data.frame(
      variable = v, category_1 = p$label[i], category_2 = p$label[j],
      normal = round(d[["normal"]], 1), protanopia = round(d[["protan"]], 1),
      deuteranopia = round(d[["deutan"]], 1), tritanopia = round(d[["tritan"]], 1),
      stringsAsFactors = FALSE)
  }
}
checks <- do.call(rbind, checks)
checks$worst_cvd <- pmin(checks$protanopia, checks$deuteranopia, checks$tritanopia)
checks$kind <- fig_palette$kind[match(checks$variable, fig_palette$variable)]
checks$pass <- checks$worst_cvd >= 8 &
  (checks$kind == "ordered" | checks$normal >= 15)

problems <- character(0)
if (!all(checks$pass)) {
  bad <- checks[!checks$pass, ]
  problems <- c(problems, paste0(bad$variable, ": ", bad$category_1, " vs ",
                                 bad$category_2, " too close"))
}
fig_palette$lightness <- round(fig_lightness(fig_palette$hex), 3)
fig_palette$contrast_on_white <- round(fig_contrast_on_white(fig_palette$hex), 2)
for (v in unique(fig_palette$variable[fig_palette$kind == "ordered"])) {
  p <- fig_palette[fig_palette$variable == v, ]
  steps <- diff(p$lightness)             # light-to-dark or dark-to-light
  if (!(all(steps <= -0.06) || all(steps >= 0.06))) {
    problems <- c(problems, paste0(v, ": lightness must step one way by at least 0.06"))
  }
  palest <- which.max(p$lightness)
  if (p$contrast_on_white[palest] < 2) problems <- c(problems, paste0(v, ": lightest step too pale"))
  if (any(p$contrast_on_white[-palest] < 3)) problems <- c(problems, paste0(v, ": a step under 3:1 contrast"))
}
cat_rows <- fig_palette$kind == "categorical"
if (any(fig_palette$contrast_on_white[cat_rows] < 3)) {
  problems <- c(problems, "a categorical color under 3:1 contrast on white")
}
if (length(problems) > 0) stop("Color check failed:\n", paste(problems, collapse = "\n"))

write.csv(fig_palette, "output/tables/figure_palette.csv", row.names = FALSE)
write.csv(checks, "output/tables/figure_palette_check.csv", row.names = FALSE)
message("Color check passed: ", nrow(checks), " pairs, smallest distance under ",
        "color-vision deficiency = ", min(checks$worst_cvd))

# ---- 2. Colors for the HTML report ------------------------------------------
# Sequential ramps: lightness must fall at every step (light = low).
for (r in names(fig_sequential)) {
  steps <- diff(fig_lightness(fig_sequential[[r]]))
  if (!all(steps <= -0.06)) stop("Ramp ", r, " does not darken by 0.06 at every step")
}
message("Sequential ramps pass: each step darkens by at least 0.06")

css_name <- function(v, value) {
  # A CSS variable name may hold only letters, digits and hyphens, so any other
  # character in a category value (for example the space in "below 100") becomes a hyphen.
  paste0("--", gsub("_", "-", v), "-", gsub("[^A-Za-z0-9-]+", "-", ifelse(value == "NA", "missing", value)))
}
css <- c(
  "/* figure_colors.css - written by scripts/07_figure_style.R. Do not edit by hand.",
  "   The same colors as the R figures. Copy this block into the <style> of",
  "   docs/index.html (the report is one self-contained file). */",
  ":root {",
  paste0("  --ink-", gsub("_", "-", names(fig_ink)), ": ", fig_ink, ";"),
  paste0("  ", css_name(fig_palette$variable, fig_palette$value), ": ",
         fig_palette$hex, ";  /* ", fig_palette$label, " */"),
  unlist(lapply(names(fig_sequential), function(r)
    paste0("  --seq-", gsub("_", "-", r), "-", seq_along(fig_sequential[[r]]), ": ",
           fig_sequential[[r]], ";  /* ramp, light (1) to dark */"))),
  "}"
)
bad_names <- grep("^  --", css, value = TRUE)
bad_names <- bad_names[!grepl("^  --[A-Za-z0-9-]+: ", bad_names)]
if (length(bad_names)) stop("Invalid CSS variable names: ", paste(trimws(bad_names), collapse = "; "), call. = FALSE)
writeLines(css, "docs/figure_colors.css")
message("Saved docs/figure_colors.css")

# ---- 3. Sample figure -------------------------------------------------------
# One swatch per category, grouped by variable. Not data.
sample <- fig_palette
sample$variable <- factor(sample$variable,
                          levels = c("pass_no_p1", "prev_pass_no_p1", "risk_level", "year", "score_100", "nbhd_count"))
sample$pos <- ave(seq_len(nrow(sample)), sample$variable, FUN = seq_along)
sample$text_col <- ifelse(sample$lightness > 0.7, fig_ink[["text"]], "#FFFFFF")

p <- ggplot(sample, aes(x = pos, y = 1)) +
  geom_tile(aes(fill = hex), width = 0.94, height = 0.9) +
  geom_text(aes(label = gsub(": ", ":\n", gsub("at least one ", "at least one\n", label)),
                colour = text_col),
            size = 4.2, lineheight = 0.95, fontface = "bold") +
  geom_text(aes(y = 0.42, label = hex), colour = fig_ink[["text_muted"]], size = 3.8) +
  scale_fill_identity() + scale_colour_identity() +
  scale_x_continuous(limits = c(0.5, 4.5), expand = c(0, 0)) +
  scale_y_continuous(limits = c(0.3, 1.5), expand = c(0, 0)) +
  facet_wrap(~ variable, ncol = 1) +
  labs(title = "Project figure colors: one fixed color per category",
       subtitle = "Checked under protanopia, deuteranopia and tritanopia (scripts/07_figure_style.R)",
       caption = "Sample of the style only; no data shown.",
       x = NULL, y = NULL) +
  theme_project() +
  theme(axis.text = element_blank(), panel.grid.major = element_blank(),
        axis.line.x = element_blank())
save_figure(p, "style_sample", width = 12, height = 13)
