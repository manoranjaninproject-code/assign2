# =====================================================================
# BDA400 - Assignment 2: Technical Analysis Using R (Preliminary Stage)
# Step 7: Utilities to display output and create visualizations
# =====================================================================

display_stock_data <- function(stock_list, n = 6) {
  for (symbol in names(stock_list)) {
    cat("\n===== ", symbol, ": first ", n, " rows =====\n", sep = "")
    print(head(stock_list[[symbol]], n))
    cat("----- ", symbol, ": last ", n, " rows -----\n", sep = "")
    print(tail(stock_list[[symbol]], n))
  }
}

display_statistics <- function(stats_df) {
  cat("\n===== Basic statistics for all symbols =====\n")
  print(stats_df, row.names = FALSE)
}

plot_stock_data <- function(stock_df, symbol, outdir = "plots") {
  if (!dir.exists(outdir)) dir.create(outdir, recursive = TRUE)

  close <- stock_df$Close
  ma20 <- TTR::SMA(close, n = 20)

  png(file.path(outdir, paste0(symbol, "_price_ma.png")),
      width = 900, height = 500, res = 110)
  plot(stock_df$Date, close, type = "l", col = "black", lwd = 1,
       main = paste(symbol, "Closing Price with 20-Day Moving Average"),
       xlab = "Date", ylab = "Close price (USD)")
  lines(stock_df$Date, ma20, col = "gray40", lwd = 2, lty = 2)
  legend("topleft", legend = c("Close", "20-day MA"),
         col = c("black", "gray40"), lty = c(1, 2), lwd = 1, bty = "n")
  dev.off()

  png(file.path(outdir, paste0(symbol, "_volume.png")),
      width = 900, height = 400, res = 110)
  barplot(stock_df$Volume, main = paste(symbol, "Daily Trading Volume"),
          xlab = "Trading day", ylab = "Volume", col = "gray70",
          border = NA, names.arg = rep("", nrow(stock_df)))
  dev.off()
}

plot_statistics <- function(stats_df, outdir = "plots") {
  if (!dir.exists(outdir)) dir.create(outdir, recursive = TRUE)

  png(file.path(outdir, "statistics_mean_close.png"),
      width = 900, height = 500, res = 110)
  barplot(stats_df$Mean_Close, names.arg = stats_df$Symbol,
          main = "Mean Closing Price by Symbol", xlab = "Symbol",
          ylab = "Mean close (USD)", col = "gray70", border = "black")
  dev.off()

  invisible(NULL)
}
