# BDA400 Assignment 5 - Base R visualizations using the AAPL dataset
# Student: Mengisteab Gebru Gebreyohannes
# No external libraries are used.

source("sma.R")
source("ema.R")
source("macd.R")
source("rsi.R")
source("stoch_rsi.R")

if (!dir.exists("plots")) dir.create("plots")

data <- read.csv("../assign2/data/AAPL.csv", stringsAsFactors = FALSE)
data$Date <- as.Date(data$Date)
close <- data$Close

pad_left <- function(x, n) c(rep(NA, n - length(x)), x)

sma20 <- pad_left(sma(close, 20), length(close))
ema20 <- ema(close, 20)

png("plots/aapl_price_sma_ema.png", width = 1100, height = 560, res = 120)
plot(data$Date, close, type = "l", col = "black", lwd = 1,
     main = "AAPL closing price with SMA(20) and EMA(20)",
     xlab = "Date", ylab = "Close (USD)")
lines(data$Date, sma20, col = "gray40", lwd = 1.6, lty = 2)
lines(data$Date, ema20, col = "gray65", lwd = 1.4)
legend("topleft", legend = c("Close", "SMA(20)", "EMA(20)"),
       col = c("black", "gray40", "gray65"), lty = c(1, 2, 1), lwd = 1, bty = "n")
dev.off()

macd_result <- macd(close, 12, 26, 9)
png("plots/aapl_macd.png", width = 1100, height = 560, res = 120)
plot(data$Date, macd_result$macd_line, type = "l", col = "black", lwd = 1.2,
     main = "MACD (12, 26, 9) for AAPL", xlab = "Date", ylab = "MACD value")
lines(data$Date, macd_result$signal_line, col = "gray40", lwd = 1.4, lty = 2)
abline(h = 0, col = "gray75", lty = 3)
legend("topleft", legend = c("MACD line", "Signal line"),
       col = c("black", "gray40"), lty = c(1, 2), lwd = 1, bty = "n")
dev.off()

png("plots/aapl_macd_histogram.png", width = 1100, height = 560, res = 120)
plot(data$Date, macd_result$histogram, type = "h", col = "gray45",
     main = "MACD histogram for AAPL", xlab = "Date", ylab = "Histogram")
abline(h = 0, col = "black", lwd = 1)
dev.off()

rsi_values <- rsi(close, 14)
png("plots/aapl_rsi.png", width = 1100, height = 560, res = 120)
plot(data$Date, rsi_values, type = "l", col = "black", lwd = 1.1,
     main = "RSI(14) for AAPL", xlab = "Date", ylab = "RSI", ylim = c(0, 100))
abline(h = 70, col = "gray40", lty = 2)
abline(h = 30, col = "gray40", lty = 2)
legend("topright", legend = c("RSI", "70 / 30 levels"),
       col = c("black", "gray40"), lty = c(1, 2), lwd = 1, bty = "n")
dev.off()

stoch_result <- stoch_rsi(close, 14, 3, 3)
k_line <- pad_left(stoch_result$k_line, length(close))
d_line <- pad_left(stoch_result$d_line, length(close))
png("plots/aapl_stoch_rsi.png", width = 1100, height = 560, res = 120)
plot(data$Date, k_line, type = "l", col = "black", lwd = 1.1,
     main = "Stochastic RSI (14, 3, 3) for AAPL", xlab = "Date", ylab = "%K / %D",
     ylim = c(0, 1))
lines(data$Date, d_line, col = "gray45", lwd = 1.3, lty = 2)
legend("topright", legend = c("%K", "%D"),
       col = c("black", "gray45"), lty = c(1, 2), lwd = 1, bty = "n")
dev.off()

cat("Plots written to assign5/plots/\n")
