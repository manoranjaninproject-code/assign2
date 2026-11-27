# BDA400 Assignment 5: Technical Analysis Using R, Development Phase

Student: Mengisteab Gebru Gebreyohannes
Course: BDA400 / Data Science Tools and Techniques
Repository: https://github.com/manoranjaninproject-code/assign2

## Contents

Nine separate R script files, one for each required indicator:

| File | Function | Purpose |
| --- | --- | --- |
| `sma.R` | `sma(data, period)` | Simple Moving Average |
| `ema.R` | `ema(data, period)` | Exponential Moving Average |
| `macd.R` | `macd(data, short_period, long_period, signal_period)` | MACD line, signal line, histogram |
| `stdev.R` | `stdev(data)` | Population standard deviation |
| `linreg.R` | `linreg(regressionSource, regressionLength, regressionOffset)` | Linear regression slope, intercept, predictions |
| `rsi.R` | `rsi(data, period)` | Relative Strength Index (Wilder smoothing) |
| `stoch_rsi.R` | `stoch_rsi(data, period, k_period, d_period)` | Stochastic RSI %K and %D |
| `crossover.R` | `crossover(arr1, arr2)` | Up / Down / None crossover signals |
| `crossunder.R` | `crossunder(arr1, arr2)` | True / False / None crossunder signals |

Additional files:

- `run_tests.R` - runs every function on the sample data from the assignment and writes `test_output.txt`
- `generate_plots.R` - creates base-R charts in `plots/` using the AAPL data from Assignment 2
- `test_output.txt` - actual R 4.6.1 output from the verification run
- `plots/` - price/SMA/EMA, MACD, MACD histogram, RSI and Stochastic RSI charts
- `report/` - Word and PDF versions of the assignment report

## How to run

No R packages are required. All implementations use standard core R only.

From the `assign5` folder:

```r
# Run all verification tests
Rscript run_tests.R

# Generate the charts (uses ../assign2/data/AAPL.csv)
Rscript generate_plots.R
```

Or in RStudio, set the working directory to `assign5` and run:

```r
source("sma.R")
source("ema.R")
source("macd.R")
source("stdev.R")
source("linreg.R")
source("rsi.R")
source("stoch_rsi.R")
source("crossover.R")
source("crossunder.R")
```

`macd.R` contains its own `ema()` implementation and `stoch_rsi.R` contains its
own `sma()` and `rsi()` implementations so that each script also works when
sourced on its own.

## Implementation notes

- `stdev()` follows the formula in the assignment: it divides the sum of
  squared differences by `n`, not by `n - 1`.
- `rsi()` follows Wilder's smoothing method exactly as given in the pseudocode.
  The first `period` elements of the returned vector are `NA`.
- `stoch_rsi()` uses `min(..., na.rm = TRUE)` and `max(..., na.rm = TRUE)` so
  that the leading `NA` values from the RSI calculation are ignored.
- `linreg()` validates both arguments before calculating the subset.
- `crossover()` and `crossunder()` check that the two input arrays have equal
  length and return character vectors of signals.

The verification output in `test_output.txt` was produced with R version 4.6.1.
