# BDA400 Assignment 5 - Technical Analysis Using R, Development Phase
# Indicator: Stochastic RSI (StochRSI)
# Student: Mengisteab Gebru Gebreyohannes
# Core R only - no external libraries used.

# Simple Moving Average (required for StochRSI)
sma <- function(data, period) {
  if (length(data) < period) {
    stop("Data length should be greater than or equal to the period")
  }
  sma_values <- c()
  for (i in 1:(length(data) - period + 1)) {
    current_window <- data[i:(i + period - 1)]
    mean_value <- sum(current_window) / period
    sma_values <- c(sma_values, mean_value)
  }
  return(sma_values)
}

# Relative Strength Index (required for StochRSI)
rsi <- function(data, period) {
  diff_values <- c()
  for (i in 2:length(data)) {
    diff_values <- c(diff_values, data[i] - data[i - 1])
  }
  gains <- c()
  losses <- c()
  for (i in 1:length(diff_values)) {
    if (diff_values[i] > 0) {
      gains <- c(gains, diff_values[i])
      losses <- c(losses, 0)
    } else {
      gains <- c(gains, 0)
      losses <- c(losses, abs(diff_values[i]))
    }
  }
  avg_gain <- sum(gains[1:period]) / period
  avg_loss <- sum(losses[1:period]) / period
  rsi_values <- rep(NA, length(data))
  for (i in (period + 1):length(data)) {
    avg_gain <- (avg_gain * (period - 1) + gains[i - 1]) / period
    avg_loss <- (avg_loss * (period - 1) + losses[i - 1]) / period
    rs <- avg_gain / avg_loss
    rsi_values[i] <- 100 - (100 / (1 + rs))
  }
  return(rsi_values)
}

# Stochastic RSI (StochRSI) function
stoch_rsi <- function(data, period, k_period, d_period) {
  # Calculate the RSI
  rsi_values <- rsi(data, period)

  # Calculate the StochRSI
  min_rsi <- min(rsi_values, na.rm = TRUE)
  max_rsi <- max(rsi_values, na.rm = TRUE)
  k_values <- (rsi_values - min_rsi) / (max_rsi - min_rsi)

  # Calculate the %K line (StochRSI)
  k_line <- sma(k_values, k_period)

  # Calculate the %D line (3-day simple moving average of %K)
  d_line <- sma(k_line, d_period)

  # Return the %K and %D lines as a list
  result <- list(
    k_line = k_line,
    d_line = d_line
  )

  return(result)
}

# Example: stoch_rsi(c(45, 50, 48, 55, 52, 49, 58, 60, 65, 62), 5, 3, 3)
