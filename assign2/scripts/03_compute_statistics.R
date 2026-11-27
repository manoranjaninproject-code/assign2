# =====================================================================
# BDA400 - Assignment 2: Technical Analysis Using R (Preliminary Stage)
# Step 6: Functions to compute basic statistics
# =====================================================================

# Closing prices rarely repeat exactly, so the mode is calculated from
# prices rounded to two decimal places (cents). The smallest modal value
# is returned when several values occur with the same highest frequency.

compute_mode <- function(x, digits = 2) {
  rounded <- round(x, digits)
  counts <- table(rounded)
  modes <- as.numeric(names(counts)[counts == max(counts)])
  min(modes)
}

calculate_statistics <- function(stock_df, ma_period = 20) {
  if (!requireNamespace("TTR", quietly = TRUE)) {
    stop("Package 'TTR' is required for the moving average.")
  }

  close <- stock_df$Close
  moving_average <- TTR::SMA(close, n = ma_period)

  list(
    observations          = nrow(stock_df),
    start_date            = min(stock_df$Date),
    end_date              = max(stock_df$Date),
    ma_period             = ma_period,
    latest_moving_average = unname(tail(moving_average, 1)),
    mean_close            = mean(close),
    mode_close            = compute_mode(close),
    median_close          = median(close),
    sd_close              = sd(close),
    min_close             = min(close),
    max_close             = max(close),
    mean_volume           = mean(stock_df$Volume)
  )
}

calculate_all_statistics <- function(stock_list, ma_period = 20) {
  rows <- lapply(names(stock_list), function(symbol) {
    s <- calculate_statistics(stock_list[[symbol]], ma_period)
    data.frame(
      Symbol           = symbol,
      Observations     = s$observations,
      Start_Date       = s$start_date,
      End_Date         = s$end_date,
      MA_Period        = s$ma_period,
      Latest_MA        = round(s$latest_moving_average, 2),
      Mean_Close       = round(s$mean_close, 2),
      Mode_Close       = round(s$mode_close, 2),
      Median_Close     = round(s$median_close, 2),
      SD_Close         = round(s$sd_close, 2),
      Min_Close        = round(s$min_close, 2),
      Max_Close        = round(s$max_close, 2),
      Mean_Volume      = round(s$mean_volume, 0),
      stringsAsFactors = FALSE
    )
  })
  do.call(rbind, rows)
}
