# BDA400 Assignment 5 - Technical Analysis Using R, Development Phase
# Indicator: Exponential Moving Average (EMA)
# Student: Mengisteab Gebru Gebreyohannes
# Core R only - no external libraries used.

ema <- function(data, period) {
  # Calculate the multiplier for EMA
  multiplier <- 2 / (period + 1)

  # Initialize an empty array to store EMA values
  ema_values <- c()

  # Loop through the data array
  for (i in 1:length(data)) {
    # Calculate EMA for the first data point
    if (i == 1) {
      ema_values[i] <- data[i]
    } else {
      # Calculate EMA for subsequent data points
      ema_values[i] <- (data[i] - ema_values[i - 1]) * multiplier + ema_values[i - 1]
    }
  }

  return(ema_values)
}

# Example: ema(c(10, 12, 15, 20, 18, 22, 25, 24, 21), period = 3)
