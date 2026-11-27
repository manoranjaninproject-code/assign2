# BDA400 Assignment 6: Technical Analysis Using R, Visualization Phase

Student: Mengisteab Gebru Gebreyohannes  
Course: BDA400 / Data Science Tools and Techniques  
Repository: https://github.com/manoranjaninproject-code/assign2  
Assignment folder: `assign6/`

## Project description

This assignment implements an interactive **portfolio dashboard in R Shiny**. The
app fetches historical stock data from **Yahoo Finance** with `quantmod`, resamples
it to Daily / Weekly / Monthly frequency, and visualizes it with `ggplot2` using
line, candlestick and area charts. Technical indicator overlays (Moving Averages,
RSI and MACD) can be switched on and off independently, and their periods are
configurable. A moving-average crossover rule generates **Buy / Sell / Hold**
signals that are annotated directly on the price chart and listed in a table.

## Files

| File | Purpose |
| --- | --- |
| `portfolio_dashboard.R` | Complete Shiny application: packages, indicator functions, data fetch, `ui` and `server`. Organized in the four numbered steps from the assignment. |
| `app.R` | Shiny entry point; sources the dashboard and calls `shinyApp(ui, server)`. |
| `test_app.R` | Runs the server logic with `shiny::testServer()` to verify data fetch, all indicator branches, signals and all three chart types without opening a browser. |
| `generate_report_plots.R` | Creates the static PNG figures in `plots/` from the same code used by the dashboard. |
| `build_screenshots.py` | Renders representative dashboard UI screenshots into `screenshots/` with headless Chrome. |
| `plots/` | Line + SMA + signals, candlestick + signals, area, RSI, MACD and volume charts. |
| `screenshots/` | Two dashboard UI screenshots (line view and candlestick view) plus the HTML used to render them. |
| `report/` | Word and PDF versions of the assignment report. |

## How to run the dashboard

Install the required packages once (the app also installs them automatically if
they are missing):

```r
install.packages(c("shiny", "ggplot2", "quantmod"),
                 repos = "https://cloud.r-project.org")
```

Then, from the `assign6` folder in R / RStudio:

```r
shiny::runApp(appDir = ".")
```

or from a terminal:

```bash
Rscript portfolio_dashboard.R
```

The app opens in a browser. Use the sidebar widgets to change the symbol, date
range, time frame and chart type, toggle indicators, adjust their periods, then
click **Update Dashboard**. **Download Data** exports the currently displayed
data as a CSV file.

## Verification and figures

```bash
Rscript test_app.R
Rscript generate_report_plots.R
python build_screenshots.py
```

`test_app.R` verifies that:

- Yahoo Finance returned 251 daily AAPL rows for 2024.
- SMA, EMA, RSI and MACD produced the expected number of non-NA values.
- The crossover rule produced 3 Buy and 2 Sell signals.
- Line, candlestick and area charts all render, including Weekly (53 rows) and
  Monthly (12 rows) resampling.

## Implementation notes

- **Data source:** Yahoo Finance is the primary source. If the request fails,
  the app falls back to the cached `../assign2/data/<SYMBOL>.csv` file and shows
  the source in the summary panel. Invalid symbols are rejected.
- **Time frames:** `xts::to.weekly()` and `xts::to.monthly()` are used for
  resampling (`quantmod::toWeekly` / `toMonthly` are not exported in this
  version of quantmod).
- **Indicators:** `sma()`, `ema()`, `rsi()` and `macd()` are the core-R
  implementations from Assignment 5. Leading NAs are padded so overlay lines
  align with the price series.
- **Trading rule:** Buy when the short MA crosses above the long MA, Sell when
  it crosses below, otherwise Hold. Signals are marked with a point and a text
  label on the chart and listed in the signals table.
- **Styling:** `shinythemes` is not required; the app uses the default Shiny
  layout. Charts use `theme_bw()` with black/grey styling for clear printing.
