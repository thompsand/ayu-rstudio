# Builds rstheme/ayu-{mirage,dark,light}.rstheme from one template and the
# ayu palette. Edit the palette here or the template in src/ayu.rstheme.tmpl,
# then run from the repository root:
#
#   Rscript build_themes.R
#
# Base R only. Colours are from the official ayu palette, ayu 9.1.0
# (https://github.com/ayu-theme/ayu-colors), npm package `ayu`.

ayu_version <- "9.1.0"

palettes <- list(
  mirage = list(
    name = "ayu mirage", is_dark = TRUE,
    # surfaces
    bg = "#242936", fg = "#CCCAC2", line = "#1A1F29",
    ui_bg = "#1F2430", ui_line = "#171B24", popup_bg = "#1C212C",
    chunk_bg = "#1F2430",
    selection = "#409FFF40", selection_inactive = "#409FFF21",
    find = "#736950", find_inactive = "#73695066",
    gutter_fg = "#707A8C80", gutter_active = "#707A8C",
    guide = "#707A8C3B", guide_active = "#707A8C70",
    accent = "#FFCC66", error = "#FF6666",
    # syntax
    tag = "#5CCFE6", func = "#FFCD66", entity = "#73D0FF", string = "#D5FF80",
    regexp = "#95E6CB", markup = "#F28779", keyword = "#FFA659",
    special = "#D9BE98", comment = "#6E7C8F", constant = "#DFBFFF",
    operator = "#F29E74",
    # ANSI 0-15: black red green yellow blue magenta cyan white, then bright
    terminal = c("#0A0000", "#F06B5C", "#BFE76D", "#E6B752", "#3BBBF4", "#D09FFD", "#84CEB5", "#D2D6DC",
                 # ayu's bright black is #0A0000, which hides grey console text; use ayu gray instead
                 "#6E7C8F", "#F39184", "#D5FF80", "#FFCD66", "#73D0FF", "#DFBFFF", "#95E6CB", "#E3E6EA")
  ),
  dark = list(
    name = "ayu dark", is_dark = TRUE,
    bg = "#10141C", fg = "#BFBDB6", line = "#161A24",
    ui_bg = "#0D1017", ui_line = "#1B1F29", popup_bg = "#0F131A",
    chunk_bg = "#141821",
    selection = "#3388FF40", selection_inactive = "#80B5FF26",
    find = "#4C4126", find_inactive = "#4C412680",
    gutter_fg = "#5A6378A6", gutter_active = "#5A6378",
    guide = "#5A637842", guide_active = "#5A6378A1",
    accent = "#E6B450", error = "#D95757",
    tag = "#39BAE6", func = "#FFB454", entity = "#59C2FF", string = "#AAD94C",
    regexp = "#95E6CB", markup = "#F07178", keyword = "#FF8F40",
    special = "#E6C08A", comment = "#5A6673", constant = "#D2A6FF",
    operator = "#F29668",
    terminal = c("#0A0000", "#E6495A", "#97C142", "#E89D37", "#17ACF2", "#C385FE", "#84CEB5", "#FFFFFF",
                 "#667381", "#F07178", "#AAD94C", "#FFB454", "#59C2FF", "#D2A6FF", "#95E6CB", "#FFFFFF")
  ),
  light = list(
    name = "ayu light", is_dark = FALSE,
    bg = "#FCFCFC", fg = "#5C6166", line = "#828E9F1A",
    ui_bg = "#F8F9FA", ui_line = "#6B7D8F1F", popup_bg = "#FFFFFF",
    chunk_bg = "#F3F4F5",
    selection = "#035BD626", selection_inactive = "#035BD612",
    find = "#FFE294", find_inactive = "#FFE29480",
    gutter_fg = "#828E9F66", gutter_active = "#828E9FCC",
    guide = "#828E9F2E", guide_active = "#828E9F59",
    accent = "#F29718", error = "#E65050",
    tag = "#55B4D4", func = "#EBA400", entity = "#22A4E6", string = "#86B300",
    regexp = "#4CBF99", markup = "#F07171", keyword = "#FA8532",
    special = "#E59645", comment = "#ADAEB1", constant = "#A37ACC",
    operator = "#F2A191",
    terminal = c("#86878C", "#F07171", "#86B300", "#EBA400", "#22A4E6", "#A37ACC", "#4CBF99", "#ADAEB1",
                 "#939498", "#F07171", "#86B300", "#EBA400", "#22A4E6", "#A37ACC", "#4CBF99", "#C5C5C8")
  )
)

# "#RRGGBB" stays as is; "#RRGGBBAA" becomes rgba() so older RStudio builds read it.
css_colour <- function(hex) {
  if (nchar(hex) == 7) return(toupper(hex))
  stopifnot(grepl("^#[0-9A-Fa-f]{8}$", hex))
  v <- strtoi(substring(hex, c(2, 4, 6, 8), c(3, 5, 7, 9)), 16L)
  sprintf("rgba(%d, %d, %d, %s)", v[1], v[2], v[3], format(round(v[4] / 255, 3), nsmall = 0))
}

# A colour at a given opacity, as rgba().
with_alpha <- function(hex, alpha) {
  v <- strtoi(substring(hex, c(2, 4, 6), c(3, 5, 7)), 16L)
  sprintf("rgba(%d, %d, %d, %s)", v[1], v[2], v[3], format(alpha))
}

# The 256 xterm colours: 0-15 from the theme, 16-231 the colour cube, 232-255 greys.
xterm_colours <- function(ansi16) {
  levels <- c(0, 95, 135, 175, 215, 255)
  cube <- expand.grid(b = levels, g = levels, r = levels)
  cube <- sprintf("#%02x%02x%02x", cube$r, cube$g, cube$b)
  greys <- sprintf("#%02x%02x%02x", 8 + 10 * 0:23, 8 + 10 * 0:23, 8 + 10 * 0:23)
  cols <- c(tolower(ansi16), cube, greys)
  stopifnot(length(cols) == 256)
  paste0(
    sprintf(".xtermColor%d { color: %s !important; }\n.xtermBgColor%d { background-color: %s; }",
            0:255, cols, 0:255, cols),
    collapse = "\n"
  )
}

fill_template <- function(template, values) {
  out <- template
  for (key in names(values)) {
    out <- gsub(paste0("{{", key, "}}"), values[[key]], out, fixed = TRUE)
  }
  left <- regmatches(out, gregexpr("\\{\\{[a-z_]+\\}\\}", out))[[1]]
  if (length(left)) stop("Template keys with no value: ", paste(unique(left), collapse = ", "))
  out
}

build_theme <- function(variant, template, out_dir = "rstheme") {
  p <- palettes[[variant]]
  values <- list(
    name = p$name,
    is_dark = if (p$is_dark) "TRUE" else "FALSE",
    ayu_version = ayu_version,
    punctuation = with_alpha(p$fg, 0.65),
    bracket_bg = with_alpha(p$accent, 0.3),
    error_bg = with_alpha(p$error, 0.12),
    xterm_colors = xterm_colours(p$terminal)
  )
  colour_keys <- setdiff(names(p), c("name", "is_dark", "terminal"))
  values <- c(values, lapply(p[colour_keys], css_colour))

  path <- file.path(out_dir, paste0("ayu-", variant, ".rstheme"))
  writeLines(fill_template(template, values), path, useBytes = TRUE)
  message("Wrote ", path)
  invisible(path)
}

template <- paste(readLines("src/ayu.rstheme.tmpl", warn = FALSE), collapse = "\n")
dir.create("rstheme", showWarnings = FALSE)
for (variant in names(palettes)) build_theme(variant, template)

# To try a theme straight away in RStudio:
#   rstudioapi::addTheme("rstheme/ayu-mirage.rstheme", apply = TRUE, force = TRUE)
