# BDA400 Assignment 5 - Technical Analysis Using R, Development Phase
# Indicator: Moving Average Convergence Divergence (MACD)
# Student: Mengisteab Gebru Gebreyohannes
# Core R only - no external libraries used.

# Exponential Moving Average (required by MACD)
ema <- function(data, period) {
  multiplier <- 2 / (period + 1)
  ema_values <- c()
  for (i in 1:length(data)) {
    if (i == 1) {
      ema_values[i] <- data[i]
    } else {
      ema_values[i] <- (data[i] - ema_values[i - 1]) * multiplier + ema_values[i - 1]
    }
  }
  return(ema_values)
}

macd <- function(data, short_period, long_period, signal_period) {
  # Calculate the short-term and long-term exponential moving averages (EMA)
  short_ema <- ema(data, short_period)
  long_ema <- ema(data, long_period)

  # Calculate the MACD line
  macd_line <- short_ema - long_ema

  # Calculate the signal line (EMA of the MACD line)
  signal_line <- ema(macd_line, signal_period)

  # Calculate the histogram (the difference between the MACD line and the signal line)
  histogram <- macd_line - signal_line

  # Return the MACD line, signal line, and histogram as a list
  result <- list(
    macd_line = macd_line,
    signal_line = signal_line,
    histogram = histogram
  )

  return(result)
}

# Example: macd(c(100, 105, 110, 115, 120, 125, 130), 3, 5, 2)
