# ============================================================================
# BDA400 Assignment 6 - Static figures for the report
# Student: Mengisteab Gebru Gebreyohannes
# Run: Rscript generate_report_plots.R
#
# These charts use the same data, indicator functions and ggplot2 layers as
# the Shiny dashboard so the report figures match what the app displays.
# ============================================================================

source("portfolio_dashboard.R")

if (!dir.exists("plots")) dir.create("plots")

fetched <- fetch_stock_data("AAPL", "2024-01-01", "2024-12-31")
df <- to_dataframe(fetched$data)

n <- nrow(df)
ind <- list(
  short_ma  = pad_left(sma(df$Close, 20), n),
  long_ma   = pad_left(sma(df$Close, 50), n),
  rsi       = rsi(df$Close, 14),
  macd_line = ema(df$Close, 12) - ema(df$Close, 26),
  signal    = macd(df$Close, 12, 26, 9)$signal_line
)
ind$histogram <- ind$macd_line - ind$signal
sig <- generate_signals(ind$short_ma, ind$long_ma)

df$Short_MA <- ind$short_ma
df$Long_MA <- ind$long_ma
df$Signal <- sig
df$RSI <- ind$rsi
df$MACD <- ind$macd_line
df$SignalLine <- ind$signal
df$Histogram <- ind$histogram

points <- df[df$Signal != "Hold", ]

base_theme <- theme_bw() +
  theme(plot.title = element_text(hjust = 0.5, size = 13),
        axis.text = element_text(size = 9),
        legend.position = "top")

save_plot <- function(filename, p, width = 1400, height = 680) {
  png(file.path("plots", filename), width = width, height = height, res = 130)
  print(p)
  dev.off()
  cat("Wrote plots/", filename, "\n", sep = "")
}

# 1. Line chart with Moving Average overlays and Buy/Sell annotations.
p <- ggplot(df, aes(x = Date)) +
  geom_line(aes(y = Close), colour = "black", linewidth = 0.8, na.rm = TRUE) +
  geom_line(aes(y = Short_MA), colour = "black", linetype = "dashed",
            linewidth = 0.9, na.rm = TRUE) +
  geom_line(aes(y = Long_MA), colour = "grey40", linetype = "dotted",
            linewidth = 0.9, na.rm = TRUE) +
  geom_point(data = points, aes(y = Close), size = 2.6, colour = "black") +
  geom_text(data = points, aes(y = Close, label = Signal),
            vjust = -1.1, size = 2.9, colour = "black") +
  labs(title = "AAPL price - Line chart with SMA(20)/SMA(50) and trading signals",
       x = "Date", y = "Price (USD)") + base_theme
save_plot("01_price_line_sma_signals.png", p)

# 2. Candlestick chart with the same signal annotations.
p <- ggplot(df, aes(x = Date)) +
  geom_linerange(aes(ymin = Low, ymax = High), colour = "black", linewidth = 0.5) +
  geom_rect(aes(xmin = Date - 0.6, xmax = Date + 0.6,
                ymin = pmin(Open, Close), ymax = pmax(Open, Close),
                fill = Close > Open), colour = "black", linewidth = 0.25) +
  scale_fill_manual(values = c("TRUE" = "#666666", "FALSE" = "#CCCCCC"),
                    guide = "none") +
  geom_point(data = points, aes(y = Close), size = 2.6, colour = "black") +
  geom_text(data = points, aes(y = Close, label = Signal),
            vjust = -1.1, size = 2.9, colour = "black") +
  labs(title = "AAPL candlestick chart with Buy / Sell annotations",
       x = "Date", y = "Price (USD)") + base_theme
save_plot("02_candlestick_signals.png", p)

# 3. Area chart.
p <- ggplot(df, aes(x = Date)) +
  geom_area(aes(y = Close), fill = "grey85") +
  geom_line(aes(y = Close), colour = "black", linewidth = 0.8, na.rm = TRUE) +
  labs(title = "AAPL area chart", x = "Date", y = "Price (USD)") + base_theme
save_plot("03_area_chart.png", p, height = 560)

# 4. RSI panel with overbought / oversold levels.
p <- ggplot(df, aes(x = Date, y = RSI)) +
  geom_line(colour = "black", linewidth = 0.7, na.rm = TRUE) +
  geom_hline(yintercept = c(30, 70), linetype = "dashed", colour = "grey40") +
  labs(title = "Relative Strength Index RSI(14) - 30/70 levels",
       x = "Date", y = "RSI") + ylim(0, 100) + base_theme
save_plot("04_rsi.png", p, height = 520)

# 5. MACD panel.
p <- ggplot(df, aes(x = Date)) +
  geom_line(aes(y = MACD), colour = "black", linewidth = 0.8, na.rm = TRUE) +
  geom_line(aes(y = SignalLine), colour = "grey40", linetype = "dashed",
            linewidth = 0.8, na.rm = TRUE) +
  geom_hline(yintercept = 0, colour = "grey70", linewidth = 0.4) +
  labs(title = "MACD (12, 26, 9) line and signal line",
       x = "Date", y = "MACD") + base_theme
save_plot("05_macd.png", p, height = 520)

# 6. Trading volume panel.
p <- ggplot(df, aes(x = Date, y = Volume)) +
  geom_bar(stat = "identity", fill = "grey70", colour = NA) +
  labs(title = "AAPL trading volume", x = "Date", y = "Volume") + base_theme
save_plot("06_volume.png", p, height = 500)

cat("\nSummary:\n")
cat("Observations:", nrow(df), "\n")
cat("Buy signals:", sum(sig == "Buy"), "\n")
cat("Sell signals:", sum(sig == "Sell"), "\n")
