# figure_style.R
# The project's figure style: one look for every figure, and one fixed color
# for every category we color by. Every figure script loads it with
#   source("scripts/figure_style.R")
# It reads no data and changes no data. scripts/07_figure_style.R checks the
# colors, writes them for the HTML report and draws a sample figure.

library(ggplot2)
if (!interactive()) pdf(NULL)   # draw off-screen: no stray Rplots.pdf

# ---- 1. Fixed colors --------------------------------------------------------
# One row per category. `value` is the value stored in the processed data
# ("NA" = missing), `label` is what readers see, `hex` is its color.
# Change a color here and nowhere else.
# - pass_no_p1 / prev_pass_no_p1: blue = no Priority 1 violation,
#   orange = at least one, grey = no earlier routine inspection. The previous
#   result reuses the same blue and orange so the meaning stays the same.
# - risk_level and year are ordered, so each uses one hue, stepping in
#   lightness. year runs light (2023) to dark (2026). risk_level runs dark
#   (Level 1) to light (Level 3): the city's dictionary describes Level 1 as
#   typically full-service restaurants and Level 3 as very limited food
#   handling, so the darkest color goes with the most food preparation.
# - score_100 is not a column in the data: it groups `score` into a perfect
#   100 against everything below 100, for figures that pick out the 100s
#   (figure 1). Blue = 100 (a score of 100 has no violations, so no Priority 1
#   violation either), slate = below 100.
# - nbhd_count is not a column either: it names the two counts drawn for each
#   neighborhood in figure 2. Restaurants are always a subset of inspections,
#   so they are drawn as a light bar inside the dark inspections bar (one
#   blue, light to dark).
fig_palette <- data.frame(
  variable = c(rep("pass_no_p1", 2), rep("prev_pass_no_p1", 3),
               rep("risk_level", 3), rep("year", 4), rep("score_100", 2),
               rep("nbhd_count", 2)),
  value = c("1", "0",
            "1", "0", "NA",
            "1", "2", "3",
            "2023", "2024", "2025", "2026",
            "100", "below 100",
            "restaurants", "inspections"),
  label = c("No Priority 1 violation", "At least one Priority 1 violation",
            "Previous: no Priority 1 violation",
            "Previous: at least one Priority 1 violation",
            "No earlier routine inspection",
            "Risk Level 1", "Risk Level 2", "Risk Level 3",
            "2023", "2024", "2025", "2026 (partial year)",
            "Perfect score (100)", "Below 100",
            "Distinct restaurants", "Routine inspections"),
  hex = c("#2B6CB0", "#D3600F",
          "#2B6CB0", "#D3600F", "#8C8C8C",
          "#4B2390", "#8B5FCF", "#C4A8E8",
          "#7FBFB1", "#3E9C8C", "#1A6F63", "#073F37",
          "#2B6CB0", "#7F95AC",
          "#91B3DC", "#2B6CB0"),
  kind = c(rep("categorical", 5), rep("ordered", 7), rep("categorical", 2),
           rep("ordered", 2)),
  stringsAsFactors = FALSE
)

# Neutral colors shared by every figure (text, grid, background).
fig_ink <- c(
  background = "#FFFFFF",
  text       = "#1A1A1A",   # titles, labels, values
  text_muted = "#555555",   # axis text, captions
  grid       = "#E6E6E6",   # light gridlines
  axis       = "#BDBDBD",   # baseline
  single     = "#2B6CB0",    # the one color for a figure with no categories
  box_fill   = "#C9D9EE"    # fill of box plots (blue tint); white = small group
)

# Sequential ramps for numeric fills (heatmaps), light = low to dark = high.
# Each ends in the matching category color, so blue still means "better
# score / no Priority 1 violation" and orange "Priority 1 violation".
# 07_figure_style.R checks that each ramp steps one way in lightness.
fig_sequential <- list(
  score_blue = c("#F1F5FA", "#B7CDE8", "#5F8FC8", "#2B6CB0", "#173F6E"),
  p1_orange  = c("#FDF3EA", "#F6C49C", "#E98B4C", "#D3600F", "#7E3505")
)

# ---- 2. Helpers -------------------------------------------------------------
# Turn a column into a factor with readable labels in the fixed order,
# e.g. fig_label("risk_level", df$risk_level).
fig_label <- function(variable, x) {
  p <- fig_palette[fig_palette$variable == variable, ]
  if (nrow(p) == 0) stop("No colors defined for '", variable, "'.")
  key <- ifelse(is.na(x), "NA", as.character(x))
  bad <- setdiff(unique(key), p$value)
  if (length(bad) > 0) {
    stop("Values of '", variable, "' with no color: ", paste(bad, collapse = ", "))
  }
  factor(p$label[match(key, p$value)], levels = p$label)
}

# Named color vector (label -> hex) for one variable.
fig_colors <- function(variable) {
  p <- fig_palette[fig_palette$variable == variable, ]
  setNames(p$hex, p$label)
}

# Fill and line scales. `limits` keeps every category in the legend and on its
# own color even when a figure shows only some of them.
scale_fill_project <- function(variable, ...) {
  v <- fig_colors(variable)
  scale_fill_manual(values = v, limits = names(v), breaks = names(v), ...)
}
scale_colour_project <- function(variable, ...) {
  v <- fig_colors(variable)
  scale_colour_manual(values = v, limits = names(v), breaks = names(v), ...)
}

# ---- 3. Theme ---------------------------------------------------------------
# White background, light gridlines, text sized for a slide.
# Figures are saved at 10 x 6.25 inches, so 18 pt base text reads at the back
# of a room and in the LaTeX report.
theme_project <- function(base_size = 18) {
  theme_minimal(base_size = base_size, base_family = "sans") %+replace%
    theme(
      plot.background  = element_rect(fill = fig_ink[["background"]], colour = NA),
      panel.background = element_rect(fill = fig_ink[["background"]], colour = NA),
      panel.grid.major = element_line(colour = fig_ink[["grid"]], linewidth = 0.5),
      panel.grid.minor = element_blank(),
      axis.line.x      = element_line(colour = fig_ink[["axis"]], linewidth = 0.5),
      axis.ticks       = element_blank(),
      text             = element_text(colour = fig_ink[["text"]]),
      axis.text        = element_text(colour = fig_ink[["text_muted"]],
                                      size = rel(0.85)),
      axis.title       = element_text(colour = fig_ink[["text"]], size = rel(0.9)),
      plot.title       = element_text(face = "bold", size = rel(1.15), hjust = 0,
                                      margin = margin(b = 6)),
      plot.subtitle    = element_text(colour = fig_ink[["text_muted"]],
                                      size = rel(0.85), hjust = 0,
                                      margin = margin(b = 12)),
      plot.caption     = element_text(colour = fig_ink[["text_muted"]],
                                      size = rel(0.65), hjust = 0,
                                      margin = margin(t = 10)),
      plot.title.position   = "plot",
      plot.caption.position = "plot",
      legend.position  = "top",
      legend.justification = "left",
      legend.title     = element_blank(),
      legend.text      = element_text(size = rel(0.8)),
      strip.text       = element_text(face = "bold", size = rel(0.85), hjust = 0),
      plot.margin      = margin(16, 20, 12, 16)
    )
}

# Save a figure the same way every time: white background, 200 dpi PNG,
# 10 x 6.25 in by default (16:10, fits a slide and a LaTeX page).
# formats = c("png", "pdf") also writes a PDF (R's standard PDF device, which
# uses the Helvetica font every PDF reader and Overleaf already has).
save_figure <- function(plot, name, width = 10, height = 6.25,
                        formats = "png", dpi = 200) {
  paths <- character(0)
  for (ext in formats) {
    path <- file.path("output", "figures", paste0(name, ".", ext))
    if (ext == "pdf") {
      ggsave(path, plot, width = width, height = height, bg = "white",
             device = grDevices::pdf, useDingbats = FALSE)
    } else {
      ggsave(path, plot, width = width, height = height, dpi = dpi, bg = "white")
    }
    message("Saved ", path)
    paths <- c(paths, path)
  }
  invisible(paths)
}

# ---- 4. Color-vision check --------------------------------------------------
# Simulates the three common forms of color-vision deficiency with the
# Machado, Oliveira & Fernandes (2009) model at full severity (protanopia,
# deuteranopia, tritanopia) and measures how far apart two colors look as a
# distance in the OKLab color space (x 100). Used by 07_figure_style.R.
.cvd_mats <- list(
  protan = matrix(c(0.152286, 1.052583, -0.204868,
                    0.114503, 0.786281,  0.099216,
                   -0.003882, -0.048116, 1.051998), 3, byrow = TRUE),
  deutan = matrix(c(0.367322, 0.860646, -0.227968,
                    0.280085, 0.672501,  0.047413,
                   -0.011820, 0.042940,  0.968881), 3, byrow = TRUE),
  tritan = matrix(c(1.255528, -0.076749, -0.178779,
                   -0.078411,  0.930809,  0.147602,
                    0.004733,  0.691367,  0.303900), 3, byrow = TRUE)
)
.lin_rgb <- function(hex) {
  v <- t(grDevices::col2rgb(hex)) / 255
  ifelse(v <= 0.04045, v / 12.92, ((v + 0.055) / 1.055)^2.4)
}
.oklab <- function(lin) {
  m1 <- matrix(c(0.4122214708, 0.5363325363, 0.0514459929,
                 0.2119034982, 0.6806995451, 0.1073969566,
                 0.0883024619, 0.2817188376, 0.6299787005), 3, byrow = TRUE)
  m2 <- matrix(c(0.2104542553,  0.7936177850, -0.0040720468,
                 1.9779984951, -2.4285922050,  0.4505937099,
                 0.0259040371,  0.7827717662, -0.8086757660), 3, byrow = TRUE)
  lms <- lin %*% t(m1)
  (sign(lms) * abs(lms)^(1 / 3)) %*% t(m2)
}
fig_color_distance <- function(hex1, hex2, vision = "normal") {
  a <- .lin_rgb(c(hex1, hex2))
  if (vision != "normal") a <- pmin(pmax(a %*% t(.cvd_mats[[vision]]), 0), 1)
  lab <- .oklab(a)
  100 * sqrt(sum((lab[1, ] - lab[2, ])^2))
}
fig_lightness <- function(hex) .oklab(.lin_rgb(hex))[, 1]
fig_contrast_on_white <- function(hex) {
  lum <- drop(.lin_rgb(hex) %*% c(0.2126, 0.7152, 0.0722))
  1.05 / (lum + 0.05)
}
