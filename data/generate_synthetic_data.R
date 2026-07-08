# ===========================================================================
# data/generate_synthetic_data.R
#
# Generates a small synthetic dataset with the SAME STRUCTURE as the real
# research data (ID, Biomass target, predictor columns) but with randomly
# generated values. This lets anyone clone the repo and run the full
# pipeline end-to-end without needing your real, unpublished dataset.
#
# Run this once before running scripts/run_pipeline.R for a demo:
#   source("data/generate_synthetic_data.R")
# ===========================================================================

set.seed(42)
n <- 200  # number of synthetic samples

synthetic_data <- data.frame(
  ID = paste0("S", sprintf("%03d", 1:n)),
  NDVI      = round(runif(n, 0.1, 0.9), 3),
  SAVI      = round(runif(n, 0.1, 0.8), 3),
  EVI       = round(runif(n, 0.05, 0.7), 3),
  NDMI      = round(runif(n, -0.2, 0.5), 3),
  Elevation = round(runif(n, 100, 2000), 1),
  Slope     = round(runif(n, 0, 30), 2),
  Rainfall  = round(runif(n, 400, 1500), 1),
  Temp_Mean = round(runif(n, 15, 35), 1),
  SoilMoist = round(runif(n, 5, 40), 2)
)

# Simulate a Biomass target loosely related to the predictors + noise,
# purely so demo model fits produce sensible (non-degenerate) output.
synthetic_data$Biomass <- round(
  50 +
    120 * synthetic_data$NDVI +
    60  * synthetic_data$SAVI +
    0.3 * synthetic_data$Rainfall -
    0.5 * synthetic_data$Temp_Mean +
    rnorm(n, 0, 15),
  2
)
synthetic_data$Biomass <- pmax(synthetic_data$Biomass, 5)  # no negative biomass

dir.create("data", showWarnings = FALSE)
write.csv(synthetic_data, "data/your_dataset.csv", row.names = FALSE)

cat("Synthetic demo dataset written to data/your_dataset.csv (", n, "rows )\n")
cat("Replace this file with your own data (same column structure) to run on real data.\n")
