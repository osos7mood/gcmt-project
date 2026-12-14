# STAT 380 Final Project – Group 10 (Global CMT Catalogue)

Mohammed Alghamdi, Victor Deni, Ewan Durnan

## Files
- `report.qmd` – the full report; all analysis code is in hidden chunks
- `report.pdf` – the rendered report
- `01_get_data.R` – parses the raw catalogue (`data/jan76_dec20.ndk`) into `data/quakes.csv`
- `data/quakes.csv` – the tidy table (one row per earthquake, 56,832 rows), included so the report runs without the raw file

## How to reproduce
1. Open R (or RStudio) with this folder as the working directory.
2. Install packages once:
   `install.packages(c("tidyverse", "rpart", "ranger", "knitr", "maps", "mgcv"))`
3. Render the report: `quarto render report.qmd` (or click Render in RStudio).
   PDF output uses Quarto's built-in Typst engine, so no LaTeX is needed.

To rebuild `data/quakes.csv` from scratch, delete it, download `jan76_dec20.ndk` from
https://www.globalcmt.org (CMT Catalog Files) into `data/`, and render again:
the report runs `01_get_data.R` automatically. All random steps use `set.seed(380)`.
