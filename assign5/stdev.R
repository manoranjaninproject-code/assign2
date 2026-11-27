# BDA400 Assignment 5 - Technical Analysis Using R, Development Phase
# Indicator: Standard Deviation (stdev)
# Student: Mengisteab Gebru Gebreyohannes
# Core R only - no external libraries used.

stdev <- function(data) {
  # Calculate the mean of the data
  mean_value <- sum(data) / length(data)

  # Calculate the differences between the data points and the mean
  diff_values <- c()
  for (i in 1:length(data)) {
    diff_values <- c(diff_values, data[i] - mean_value)
  }

  # Calculate the squared differences
  squared_diff <- c()
  for (i in 1:length(diff_values)) {
    squared_diff <- c(squared_diff, diff_values[i] * diff_values[i])
  }

  # Calculate the variance (mean of squared differences)
  variance <- sum(squared_diff) / length(squared_diff)

  # Calculate the standard deviation (square root of the variance)
  standard_deviation <- sqrt(variance)

  return(standard_deviation)
}

# Example: stdev(c(10, 12, 15, 20, 18, 22, 25, 24, 21))
