# ============================================================================
# BDA400 Assignment 6 - Technical Analysis using R, Visualization Phase
# Student: Mengisteab Gebru Gebreyohannes
# Description: Interactive Shiny portfolio dashboard with stock charts,
#              technical indicator overlays and trading-signal annotations.
# ============================================================================

# ---------------------------------------------------------------------------
# STEP 1: DATA COLLECTION AND SETUP
# Install and load the required packages (Yahoo Finance is the data source).
# ---------------------------------------------------------------------------
required_packages <- c("shiny", "ggplot2", "quantmod")

install_if_missing <- function(pkg) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    install.packages(pkg, repos = "https://cloud.r-project.org")
  }
  library(pkg, character.only = TRUE)
}

invisible(lapply(required_packages, install_if_missing))

# ---------------------------------------------------------------------------
# Technical indicator functions (core R implementations from Assignment 5).
# These are used as additional layers on the dashboard charts.
# ---------------------------------------------------------------------------
sma <- function(data, period) {
  if (length(data) < period) {
    stop("Data length should be greater than or equal to the period")
  }
  sma_values <- c()
  for (i in 1:(length(data) - period + 1)) {
    current_window <- data[i:(i + period - 1)]
    sma_values <- c(sma_values, sum(current_window) / period)
  }
  return(sma_values)
}

ema <- function(data, period) {
  multiplier <- 2 / (period + 1)
  ema_values <- c()
  for (i in 1:length(data)) {
    if (i == 1) {
      ema_values[i] <- data[i]
    } else {
      ema_values[i] <- (data[i] - ema_values[i - 1]) * multiplier + ema_values[i - 1]
    }
  }
  return(ema_values)
}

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

macd <- function(data, short_period, long_period, signal_period) {
  short_ema <- ema(data, short_period)
  long_ema <- ema(data, long_period)
  macd_line <- short_ema - long_ema
  signal_line <- ema(macd_line, signal_period)
  histogram <- macd_line - signal_line
  list(macd_line = macd_line, signal_line = signal_line, histogram = histogram)
}

# Pad a shorter indicator series with leading NAs so it aligns with the data.
pad_left <- function(x, n) c(rep(NA, n - length(x)), x)

# ---------------------------------------------------------------------------
# STEP 1 (continued): Fetch historical stock data with exception handling.
# Primary source: Yahoo Finance. Fallback: cached CSV from Assignment 2.
# ---------------------------------------------------------------------------
fetch_stock_data <- function(symbol, start_date, end_date) {
  symbol <- toupper(trimws(symbol))
  if (!grepl("^[A-Z0-9.-]+$", symbol)) {
    stop("Invalid stock symbol. Use letters, numbers, dots or hyphens only.")
  }

  tryCatch({
    x <- quantmod::getSymbols(
      symbol, src = "yahoo", from = start_date, to = end_date, auto.assign = FALSE
    )
    if (nrow(x) == 0) stop("Yahoo Finance returned no rows")
    return(list(data = x, source = "Yahoo Finance"))
  }, error = function(e) {
    cached <- file.path("..", "assign2", "data", paste0(symbol, ".csv"))
    if (file.exists(cached)) {
      d <- read.csv(cached, stringsAsFactors = FALSE)
      d$Date <- as.Date(d$Date)
      x <- xts::xts(d[, c("Open", "High", "Low", "Close", "Volume")],
                    order.by = d$Date)
      return(list(data = x, source = "Local cached CSV (Assignment 2)"))
    }
    stop(paste("Unable to fetch data for", symbol, "-", conditionMessage(e)))
  })
}

# Convert an xts object into a tidy data frame for ggplot2.
to_dataframe <- function(x) {
  data.frame(
    Date   = as.Date(zoo::index(x)),
    Open   = as.numeric(quantmod::Op(x)),
    High   = as.numeric(quantmod::Hi(x)),
    Low    = as.numeric(quantmod::Lo(x)),
    Close  = as.numeric(quantmod::Cl(x)),
    Volume = as.numeric(quantmod::Vo(x)),
    stringsAsFactors = FALSE
  )
}

# Apply the selected time frame (Daily, Weekly or Monthly).
resample_data <- function(x, time_frame) {
  if (identical(time_frame, "Weekly")) return(xts::to.weekly(x))
  if (identical(time_frame, "Monthly")) return(xts::to.monthly(x))
  return(x)
}

# STEP 4: Basic moving-average crossover trading rules.
generate_signals <- function(short_ma, long_ma) {
  signals <- rep("Hold", length(short_ma))
  for (i in 2:length(short_ma)) {
    if (!is.na(short_ma[i]) && !is.na(long_ma[i]) &&
        !is.na(short_ma[i - 1]) && !is.na(long_ma[i - 1])) {
      if (short_ma[i] > long_ma[i] && short_ma[i - 1] <= long_ma[i - 1]) {
        signals[i] <- "Buy"
      } else if (short_ma[i] < long_ma[i] && short_ma[i - 1] >= long_ma[i - 1]) {
        signals[i] <- "Sell"
      }
    }
  }
  return(signals)
}

# ---------------------------------------------------------------------------
# STEP 2: SHINY APP SKELETON - UI with interactive widgets
# ---------------------------------------------------------------------------
ui <- fluidPage(
  titlePanel("Portfolio Dashboard - Technical Analysis"),

  sidebarLayout(
    sidebarPanel(
      textInput("stock_symbol", "Stock Symbol:", value = "AAPL"),
      dateRangeInput(
        "date_range", "Select Date Range:",
        start = "2024-01-01", end = "2024-12-31",
        min = "2020-01-01", max = Sys.Date()
      ),
      selectInput(
        "time_frame", "Select Time Frame:",
        choices = c("Daily", "Weekly", "Monthly"), selected = "Daily"
      ),
      selectInput(
        "chart_type", "Select Chart Type:",
        choices = c("Line", "Candlestick", "Area"), selected = "Line"
      ),

      checkboxGroupInput(
        "technical_indicators", "Technical Indicators:",
        choices = c("Moving Averages", "RSI", "MACD"),
        selected = c("Moving Averages")
      ),

      conditionalPanel(
        condition = "input.technical_indicators.indexOf('Moving Averages') > -1",
        numericInput("short_ma", "Short MA period:", value = 20, min = 2, max = 200),
        numericInput("long_ma", "Long MA period:", value = 50, min = 3, max = 250)
      ),
      conditionalPanel(
        condition = "input.technical_indicators.indexOf('RSI') > -1",
        numericInput("rsi_period", "RSI period:", value = 14, min = 2, max = 100)
      ),
      conditionalPanel(
        condition = "input.technical_indicators.indexOf('MACD') > -1",
        numericInput("macd_short", "MACD short period:", value = 12, min = 2, max = 50),
        numericInput("macd_long", "MACD long period:", value = 26, min = 3, max = 100),
        numericInput("macd_signal", "MACD signal period:", value = 9, min = 2, max = 50)
      ),

      actionButton("update", "Update Dashboard"),
      downloadButton("download_data", "Download Data"),
      width = 3
    ),

    mainPanel(
      h3("Summary Statistics"),
      verbatimTextOutput("summary_stats"),

      h3("Stock Price Chart with Trading Signals"),
      plotOutput("stock_chart", height = "430px"),

      conditionalPanel(
        condition = "input.technical_indicators.indexOf('RSI') > -1",
        h3("Relative Strength Index (RSI)"),
        plotOutput("rsi_chart", height = "240px")
      ),
      conditionalPanel(
        condition = "input.technical_indicators.indexOf('MACD') > -1",
        h3("Moving Average Convergence Divergence (MACD)"),
        plotOutput("macd_chart", height = "260px")
      ),

      h3("Trading Volume"),
      plotOutput("volume_chart", height = "220px"),

      h3("Buy / Sell Signals"),
      tableOutput("signals_table"),
      width = 9
    )
  )
)

# ---------------------------------------------------------------------------
# STEP 2-4: SERVER - reactive data, charts, indicators and trading signals
# ---------------------------------------------------------------------------
server <- function(input, output, session) {

  stock_data <- reactive({
    input$update
    fetched <- fetch_stock_data(input$stock_symbol,
                                input$date_range[1],
                                input$date_range[2])
    x <- resample_data(fetched$data, input$time_frame)
    df <- to_dataframe(x)
    df <- df[df$Date >= as.Date(input$date_range[1]) &
               df$Date <= as.Date(input$date_range[2]), ]
    validate(need(nrow(df) > 5, "Not enough observations in the selected range."))
    attr(df, "source") <- fetched$source
    df
  })

  indicators <- reactive({
    df <- stock_data()
    close <- df$Close
    n <- nrow(df)
    # Cap periods so a short resampled series (e.g. Monthly) still leaves at
    # least two plotted indicator values.
    short_p <- min(as.integer(input$short_ma), max(2, n - 1))
    long_p <- min(as.integer(input$long_ma), max(2, n - 1))
    rsi_p <- min(as.integer(input$rsi_period), max(2, n - 2))

    ma <- macd(close,
               min(as.integer(input$macd_short), n),
               min(as.integer(input$macd_long), n),
               min(as.integer(input$macd_signal), n))

    list(
      short_ma  = pad_left(sma(close, short_p), n),
      long_ma   = pad_left(sma(close, long_p), n),
      rsi       = rsi(close, rsi_p),
      macd_line = ma$macd_line,
      signal    = ma$signal_line,
      histogram = ma$histogram
    )
  })

  signals <- reactive({
    ind <- indicators()
    generate_signals(ind$short_ma, ind$long_ma)
  })

  output$summary_stats <- renderPrint({
    df <- stock_data()
    sig <- signals()
    cat("Symbol: ", toupper(input$stock_symbol), "\n", sep = "")
    cat("Data source: ", attr(df, "source"), "\n", sep = "")
    cat("Time frame: ", input$time_frame, "\n", sep = "")
    cat("Observations: ", nrow(df), "\n", sep = "")
    cat("Date range: ", format(min(df$Date)), " to ", format(max(df$Date)), "\n", sep = "")
    cat("Latest close: ", round(tail(df$Close, 1), 2), "\n", sep = "")
    cat("Mean close: ", round(mean(df$Close), 2), "\n", sep = "")
    cat("Standard deviation: ", round(sd(df$Close), 2), "\n", sep = "")
    cat("Buy signals: ", sum(sig == "Buy"), "\n", sep = "")
    cat("Sell signals: ", sum(sig == "Sell"), "\n", sep = "")
  })

  output$stock_chart <- renderPlot({
    df <- stock_data()
    ind <- indicators()
    sig <- signals()
    df$Short_MA <- ind$short_ma
    df$Long_MA <- ind$long_ma
    df$Signal <- sig

    p <- ggplot(df, aes(x = Date))

    if (identical(input$chart_type, "Line")) {
      p <- p + geom_line(aes(y = Close, group = 1), colour = "black", linewidth = 0.8, na.rm = TRUE)
    } else if (identical(input$chart_type, "Area")) {
      p <- p + geom_area(aes(y = Close), fill = "grey85") +
        geom_line(aes(y = Close), colour = "black", linewidth = 0.8, na.rm = TRUE)
    } else {
      p <- p +
        geom_linerange(aes(ymin = Low, ymax = High), colour = "black", linewidth = 0.5) +
        geom_rect(aes(xmin = Date - 0.6, xmax = Date + 0.6,
                      ymin = pmin(Open, Close), ymax = pmax(Open, Close),
                      fill = Close > Open),
                  colour = "black", linewidth = 0.25) +
        scale_fill_manual(values = c("TRUE" = "#666666", "FALSE" = "#CCCCCC"),
                          guide = "none")
    }

    if ("Moving Averages" %in% input$technical_indicators) {
      p <- p +
        geom_line(aes(y = Short_MA, group = 1), colour = "black", linetype = "dashed", linewidth = 0.9, na.rm = TRUE) +
        geom_line(aes(y = Long_MA, group = 1), colour = "grey40", linetype = "dotted", linewidth = 0.9, na.rm = TRUE)
    }

    signal_points <- df[df$Signal != "Hold", ]
    if (nrow(signal_points) > 0) {
      p <- p +
        geom_point(data = signal_points, aes(y = Close), size = 2.4, colour = "black") +
        geom_text(data = signal_points, aes(y = Close, label = Signal),
                  vjust = -1.1, size = 2.8, colour = "black")
    }

    p <- p +
      labs(title = paste("Price chart -", toupper(input$stock_symbol)),
           x = "Date", y = "Price (USD)") +
      theme_bw() +
      theme(plot.title = element_text(hjust = 0.5, size = 13))
    print(p)
  })

  output$rsi_chart <- renderPlot({
    df <- stock_data()
    df$RSI <- indicators()$rsi
    p <- ggplot(df, aes(x = Date, y = RSI, group = 1)) +
      geom_line(colour = "black", linewidth = 0.7, na.rm = TRUE) +
      geom_hline(yintercept = c(30, 70), linetype = "dashed", colour = "grey40") +
      labs(title = "Relative Strength Index", x = "Date", y = "RSI") +
      ylim(0, 100) + theme_bw() +
      theme(plot.title = element_text(hjust = 0.5, size = 12))
    print(p)
  })

  output$macd_chart <- renderPlot({
    df <- stock_data()
    ind <- indicators()
    df$MACD <- ind$macd_line
    df$SignalLine <- ind$signal
    df$Histogram <- ind$histogram
    p <- ggplot(df, aes(x = Date)) +
      geom_line(aes(y = MACD, group = 1), colour = "black", linewidth = 0.8, na.rm = TRUE) +
      geom_line(aes(y = SignalLine, group = 1), colour = "grey40", linetype = "dashed", linewidth = 0.8, na.rm = TRUE) +
      geom_hline(yintercept = 0, colour = "grey70", linewidth = 0.4) +
      labs(title = "MACD line and signal line", x = "Date", y = "MACD") +
      theme_bw() +
      theme(plot.title = element_text(hjust = 0.5, size = 12))
    print(p)
  })

  output$volume_chart <- renderPlot({
    df <- stock_data()
    p <- ggplot(df, aes(x = Date, y = Volume)) +
      geom_bar(stat = "identity", fill = "grey70", colour = NA) +
      labs(title = "Trading volume", x = "Date", y = "Volume") +
      theme_bw() +
      theme(plot.title = element_text(hjust = 0.5, size = 12))
    print(p)
  })

  output$signals_table <- renderTable({
    df <- stock_data()
    sig <- signals()
    out <- data.frame(Date = as.character(df$Date), Close = round(df$Close, 2), Signal = sig)
    out <- out[out$Signal != "Hold", ]
    if (nrow(out) == 0) {
      return(data.frame(Message = "No crossover signals in the selected range"))
    }
    rownames(out) <- NULL
    out
  })

  output$download_data <- downloadHandler(
    filename = function() paste0(input$stock_symbol, "_dashboard_data.csv"),
    content = function(file) write.csv(stock_data(), file, row.names = FALSE)
  )
}

# Run directly with: Rscript portfolio_dashboard.R
# When sourced by app.R, the app is created there instead.
if (sys.nframe() == 0L) {
  shinyApp(ui, server)
}
