# BDA400 Assignment 5 - Technical Analysis Using R, Development Phase
# Indicator: Simple Moving Average (SMA)
# Student: Mengisteab Gebru Gebreyohannes
# Core R only - no external libraries used.

sma <- function(data, period) {
  # Check if the length of data is less than the specified period
  if (length(data) < period) {
    stop("Data length should be greater than or equal to the period")
  }

  # Initialize a vector to store the SMA values
  sma_values <- c()

  # Calculate SMA for each window of 'period' data points
  for (i in 1:(length(data) - period + 1)) {
    current_window <- data[i:(i + period - 1)]
    mean_value <- sum(current_window) / period
    sma_values <- c(sma_values, mean_value)
  }

  return(sma_values)
}

# Example: sma(c(10, 12, 15, 20, 18, 22, 25, 24, 21), period = 3)
