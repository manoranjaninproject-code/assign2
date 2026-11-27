# =====================================================================
# BDA400 - Assignment 2: Technical Analysis Using R (Preliminary Stage)
# Step 3: Downloading and installing R packages for technical analysis
# =====================================================================

required_packages <- c("quantmod", "TTR", "ggplot2")

install_if_missing <- function(pkg) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    message("Installing package: ", pkg)
    install.packages(pkg, dependencies = TRUE)
  } else {
    message("Already installed: ", pkg)
  }
}

invisible(lapply(required_packages, install_if_missing))
invisible(lapply(required_packages, library, character.only = TRUE))

cat("\nPackage status:\n")
print(data.frame(
  Package = required_packages,
  Installed = vapply(required_packages, requireNamespace, logical(1), quietly = TRUE),
  Version = vapply(required_packages, function(p) as.character(packageVersion(p)), character(1)),
  row.names = NULL
))
