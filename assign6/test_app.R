# Verify the Shiny server logic without opening a browser.
# Run: Rscript test_app.R

source("portfolio_dashboard.R")
library(shiny)

testServer(server, {
  session$setInputs(
    stock_symbol = "AAPL",
    date_range = c("2024-01-01", "2024-12-31"),
    time_frame = "Daily",
    chart_type = "Line",
    technical_indicators = c("Moving Averages", "RSI", "MACD"),
    short_ma = 20,
    long_ma = 50,
    rsi_period = 14,
    macd_short = 12,
    macd_long = 26,
    macd_signal = 9,
    update = 1
  )

  df <- stock_data()
  cat("Rows loaded:", nrow(df), "\n")
  cat("Data source:", attr(df, "source"), "\n")
  cat("Columns:", paste(names(df), collapse = ", "), "\n")

  ind <- indicators()
  cat("Short MA non-NA:", sum(!is.na(ind$short_ma)), "\n")
  cat("Long MA non-NA:", sum(!is.na(ind$long_ma)), "\n")
  cat("RSI non-NA:", sum(!is.na(ind$rsi)), "\n")
  cat("MACD length:", length(ind$macd_line), "\n")

  sig <- signals()
  cat("Buy signals:", sum(sig == "Buy"), "\n")
  cat("Sell signals:", sum(sig == "Sell"), "\n")
  cat("Hold signals:", sum(sig == "Hold"), "\n")

  cat("\nSummary output:\n")
  print(output$summary_stats)

  cat("\nRendering plots...\n")
  invisible(output$stock_chart)
  invisible(output$rsi_chart)
  invisible(output$macd_chart)
  invisible(output$volume_chart)
  cat("Plots rendered without errors.\n")

  cat("\nSignals table:\n")
  print(output$signals_table)

  # Switch to candlestick and weekly data to exercise the other branches.
  session$setInputs(chart_type = "Candlestick", time_frame = "Weekly")
  cat("\nWeekly rows:", nrow(stock_data()), "\n")
  invisible(output$stock_chart)
  cat("Candlestick chart rendered without errors.\n")

  # Switch to area chart and monthly data.
  session$setInputs(chart_type = "Area", time_frame = "Monthly")
  cat("Monthly rows:", nrow(stock_data()), "\n")
  invisible(output$stock_chart)
  cat("Area chart rendered without errors.\n")
})
