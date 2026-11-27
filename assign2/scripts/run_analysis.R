# =====================================================================
# BDA400 - Assignment 2: Technical Analysis Using R (Preliminary Stage)
# Master script: setup -> load -> statistics -> display
# Run from the assign2 folder:
#   Rscript scripts/run_analysis.R
# =====================================================================

source("scripts/01_setup_packages.R")
source("scripts/02_load_stock_data.R")
source("scripts/03_compute_statistics.R")
source("scripts/04_display_output.R")

stocks <- load_stock_data("portfolio.txt",
                          from = "2024-01-01",
                          to = "2024-12-31",
                          csv_dir = "data")

statistics <- calculate_all_statistics(stocks, ma_period = 20)

display_stock_data(stocks, n = 6)
display_statistics(statistics)

plot_stock_data(stocks[["AAPL"]], "AAPL")
plot_statistics(statistics)

write.csv(statistics, file.path("data", "statistics_summary.csv"), row.names = FALSE)
cat("\nAnalysis complete. Summary written to data/statistics_summary.csv\n")
