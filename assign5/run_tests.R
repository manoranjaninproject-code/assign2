# BDA400 Assignment 5 - Verification tests for all nine indicator functions
# Student: Mengisteab Gebru Gebreyohannes
# Run: Rscript run_tests.R

sink("test_output.txt", split = TRUE)

cat("BDA400 Assignment 5 - Technical Analysis Using R, Development Phase\n")
cat("Indicator function verification\n")
cat("R version:", R.version.string, "\n\n")

source("sma.R")
source("ema.R")
source("macd.R")
source("stdev.R")
source("linreg.R")
source("rsi.R")
source("stoch_rsi.R")
source("crossover.R")
source("crossunder.R")

sample_a <- c(10, 12, 15, 20, 18, 22, 25, 24, 21)
sample_b <- c(45, 50, 48, 55, 52, 49, 58, 60, 65, 62)
sample_c <- c(100, 105, 110, 115, 120, 125, 130)
arr1 <- c(10, 12, 15, 20, 18, 22, 25, 24, 21)
arr2 <- c(18, 20, 22, 18, 15, 12, 10, 11, 13)

cat("===== 1. SMA: sample_a, period = 3 =====\n")
print(sma(sample_a, 3))

cat("\n===== 2. EMA: sample_a, period = 3 =====\n")
print(ema(sample_a, 3))

cat("\n===== 3. MACD: sample_c, 3 / 5 / 2 =====\n")
macd_result <- macd(sample_c, 3, 5, 2)
print(macd_result)

cat("\n===== 4. stdev: sample_a =====\n")
print(stdev(sample_a))
cat("Base-R verification sqrt(sum((x-mean(x))^2)/n): ")
print(sqrt(sum((sample_a - mean(sample_a))^2) / length(sample_a)))

cat("\n===== 5. linreg: sample_a, length = 5, offset = 1 =====\n")
linreg_result <- linreg(sample_a, 5, 1)
print(linreg_result$slope)
print(linreg_result$intercept)
print(linreg_result$predicted_values)

cat("\n===== 6. RSI: sample_b, period = 5 =====\n")
print(rsi(sample_b, 5))

cat("\n===== 7. StochRSI: sample_b, period = 5, K = 3, D = 3 =====\n")
stoch_result <- stoch_rsi(sample_b, 5, 3, 3)
print(stoch_result$k_line)
print(stoch_result$d_line)

cat("\n===== 8. crossover: provided sample arrays =====\n")
print(crossover(arr1, arr2))

cat("\n===== 9. crossunder: provided sample arrays =====\n")
print(crossunder(arr1, arr2))
cat("Additional crossunder example (arr1 crosses below arr2 at index 4):\n")
print(crossunder(c(10, 12, 15, 10, 8), c(9, 11, 13, 14, 15)))

cat("\n===== Error handling checks =====\n")
check_error <- function(expr) {
  tryCatch({
    expr
    cat("NO ERROR (unexpected)\n")
  }, error = function(e) cat("Error:", conditionMessage(e), "\n"))
}
cat("sma(length 2, period 5): ")
check_error(sma(c(1, 2), 5))
cat("linreg(length 9, regressionLength 12): ")
check_error(linreg(sample_a, 12, 1))
cat("linreg(offset 6 >= length 5): ")
check_error(linreg(sample_a, 5, 6))
cat("crossover(unequal lengths): ")
check_error(crossover(c(1, 2), c(1, 2, 3)))
cat("crossunder(unequal lengths): ")
check_error(crossunder(c(1, 2), c(1, 2, 3)))

cat("\nAll nine indicator functions executed successfully.\n")
sink()
