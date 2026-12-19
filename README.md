# Ayu RStudio
> RStudio themes in the three [ayu](https://github.com/ayu-theme/ayu-colors) colour schemes: mirage, dark and light. Based on [@dempfi](https://github.com/dempfi)'s [ayu theme](https://github.com/dempfi/ayu), and forked from [davidgibsonp/ayu-rstudio](https://github.com/davidgibsonp/ayu-rstudio).

The themes use the current ayu palette (ayu 9.1.0) and colour code by what each piece does:

- keywords, function calls, operators, strings, numbers and `TRUE`/`NULL`/`NA` each have their own colour
- brackets are muted, or nest in colour when rainbow parentheses are on
- section headers (`# Plot ----`) are bold and red; comments are italic
- R Markdown and Quarto headings, lists, links, emphasis and chunk fences are coloured
- the terminal and coloured console output (cli, testthat) use ayu's ANSI colours

The window chrome (pane tabs and toolbars) is not themed yet.

### Install
*Run in RStudio*

1. Install `rstudioapi`

```R
install.packages("rstudioapi")
```

2. Install the themes you want. **mirage** is the softest of the three.

```R
library(rstudioapi)

# mirage
addTheme("https://raw.githubusercontent.com/thompsand/ayu-rstudio/master/rstheme/ayu-mirage.rstheme",
         apply = TRUE, force = TRUE)

# dark
addTheme("https://raw.githubusercontent.com/thompsand/ayu-rstudio/master/rstheme/ayu-dark.rstheme",
         apply = TRUE, force = TRUE)

# light
addTheme("https://raw.githubusercontent.com/thompsand/ayu-rstudio/master/rstheme/ayu-light.rstheme",
         apply = TRUE, force = TRUE)
```

3. For the full effect, turn on these two settings in **Tools > Global Options > Code > Display**:
   - **Highlight R function calls**, so function names get their own colour
   - **Use rainbow parentheses**, so nested brackets are coloured by depth (RStudio 2023.03 or later)

### Change the themes

All three `.rstheme` files are generated. Don't edit them by hand.

- Colours for each variant are in `build_themes.R`.
- Which colour goes on which part of the editor is in `src/ayu.rstheme.tmpl`, shared by all three variants.

After a change, rebuild from the repository root:

```bash
Rscript build_themes.R
```

### Screenshots
These were rendered from the theme files in Ace, the code editor RStudio is built on. Function calls and nested brackets were coloured to match RStudio with **Highlight R function calls** and **Use rainbow parentheses** turned on.

#### Mirage
![Mirage](assets/ayu-mirage.png)

#### Dark
![Dark](assets/ayu-dark.png)

#### Light
![Light](assets/ayu-light.png)
