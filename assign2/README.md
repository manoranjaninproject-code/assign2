# BDA400 Assignment 2: Technical Analysis Using R, Preliminary Stage

Student: Mengisteab Gebru Gebreyohannes
Course: BDA400 / Data Science Tools and Techniques
Repository: https://github.com/manoranjaninproject-code/assign2

## Contents

- `portfolio.txt` - stock symbols (AAPL, MSFT, GOOGL, TSLA), one per line
- `scripts/01_setup_packages.R` - checks and installs quantmod, TTR and ggplot2
- `scripts/02_load_stock_data.R` - `load_stock_data()` reads `portfolio.txt` and imports data with quantmod
- `scripts/03_compute_statistics.R` - `calculate_statistics()` computes the 20-day moving average, mean, mode, median and standard deviation
- `scripts/04_display_output.R` - display utilities and plotting functions
- `scripts/run_analysis.R` - master script that runs the complete analysis
- `data/` - daily stock data CSV files and `statistics_summary.csv`
- `plots/` - generated price, volume and statistics charts
- `screenshots/` - step-by-step screenshots used in the report
- `report/` - Word report and PDF (`Gebreyohannes_Mengisteab_CA_BDA400_A02.docx` / `.pdf`)

## How to run

Open R or RStudio in this folder and run:

```r
Rscript scripts/run_analysis.R
```

The script installs missing packages, loads the portfolio, imports the data,
computes the statistics, displays the data frames and statistics, and writes
the charts and `data/statistics_summary.csv`.

`load_stock_data()` uses the CSV files in `data/` when they are present. If a
CSV file is missing, the data is downloaded from Yahoo Finance with
`quantmod::getSymbols()` and then saved. Therefore the analysis also works
without an internet connection.

## Data period

1 January 2024 to 31 December 2024, daily closing prices (252 trading days
per symbol).

## Statistics summary

| Symbol | Mean close | Mode close | Median close | Standard deviation | Latest 20-day MA |
| --- | ---: | ---: | ---: | ---: | ---: |
| AAPL | 207.21 | 169.30 | 214.26 | 25.50 | 249.81 |
| MSFT | 420.31 | 406.32 | 418.60 | 17.75 | 439.83 |
| GOOGL | 163.81 | 162.29 | 164.72 | 15.39 | 187.54 |
| TSLA | 230.61 | 207.83 | 210.69 | 70.99 | 418.91 |

The mode is calculated from closing prices rounded to two decimal places,
because exact prices rarely repeat.
