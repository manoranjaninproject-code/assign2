# BDA400 Assignment 5 - Technical Analysis Using R, Development Phase
# Indicator: Relative Strength Index (RSI)
# Student: Mengisteab Gebru Gebreyohannes
# Core R only - no external libraries used.

rsi <- function(data, period) {
  # Calculate the differences between consecutive data points
  diff_values <- c()
  for (i in 2:length(data)) {
    diff_values <- c(diff_values, data[i] - data[i - 1])
  }

  # Initialize two vectors to store the gains and losses
  gains <- c()
  losses <- c()

  # Calculate gains and losses
  for (i in 1:length(diff_values)) {
    if (diff_values[i] > 0) {
      gains <- c(gains, diff_values[i])
      losses <- c(losses, 0)
    } else {
      gains <- c(gains, 0)
      losses <- c(losses, abs(diff_values[i]))
    }
  }

  # Calculate the average gains and average losses for the first 'period' data points
  avg_gain <- sum(gains[1:period]) / period
  avg_loss <- sum(losses[1:period]) / period

  # Initialize the RSI vector with NA values
  rsi_values <- rep(NA, length(data))

  # Calculate RSI values using the Wilder's smoothing method
  for (i in (period + 1):length(data)) {
    avg_gain <- (avg_gain * (period - 1) + gains[i - 1]) / period
    avg_loss <- (avg_loss * (period - 1) + losses[i - 1]) / period

    rs <- avg_gain / avg_loss
    rsi_values[i] <- 100 - (100 / (1 + rs))
  }

  return(rsi_values)
}

# Example: rsi(c(45, 50, 48, 55, 52, 49, 58, 60, 65, 62), period = 5)
