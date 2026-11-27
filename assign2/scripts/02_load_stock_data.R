# =====================================================================
# BDA400 - Assignment 2: Technical Analysis Using R (Preliminary Stage)
# Step 5: Function to import and load stock data
# =====================================================================

# Reads portfolio.txt (one symbol per line) and imports historical daily
# stock data with quantmod. Previously saved CSV files in data/ are used
# when available so the script also works without an internet connection.

load_stock_data <- function(portfolio_file = "portfolio.txt",
                            from = "2024-01-01",
                            to = "2024-12-31",
                            csv_dir = "data") {

  if (!requireNamespace("quantmod", quietly = TRUE)) {
    stop("Package 'quantmod' is required. Run 01_setup_packages.R first.")
  }

  symbols <- readLines(portfolio_file, warn = FALSE)
  symbols <- trimws(symbols)
  symbols <- symbols[nzchar(symbols) & !startsWith(symbols, "#")]

  if (length(symbols) == 0) {
    stop("No stock symbols found in ", portfolio_file)
  }

  if (!dir.exists(csv_dir)) dir.create(csv_dir, recursive = TRUE)

  stocks <- list()

  for (symbol in symbols) {
    csv_path <- file.path(csv_dir, paste0(symbol, ".csv"))

    if (file.exists(csv_path)) {
      cat("Loading local data for", symbol, "\n")
      stock_df <- read.csv(csv_path, stringsAsFactors = FALSE)
      stock_df$Date <- as.Date(stock_df$Date)
    } else {
      cat("Downloading data for", symbol, "from Yahoo Finance\n")
      raw <- quantmod::getSymbols(
        symbol, src = "yahoo", from = from, to = to, auto.assign = FALSE
      )
      stock_df <- data.frame(
        Date   = as.Date(zoo::index(raw)),
        Open   = as.numeric(quantmod::Op(raw)),
        High   = as.numeric(quantmod::Hi(raw)),
        Low    = as.numeric(quantmod::Lo(raw)),
        Close  = as.numeric(quantmod::Cl(raw)),
        Volume = as.numeric(quantmod::Vo(raw)),
        stringsAsFactors = FALSE
      )
      write.csv(stock_df, csv_path, row.names = FALSE)
    }

    stocks[[symbol]] <- stock_df
  }

  cat("\nLoaded", length(stocks), "stock data frames:",
      paste(names(stocks), collapse = ", "), "\n")
  return(stocks)
}
