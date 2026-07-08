# ===========================================================================
# R/metrics.R
# Evaluation metrics used across the pipeline
# ===========================================================================

#' Calculate regression performance metrics
#'
#' @param actual Numeric vector of observed values
#' @param predicted Numeric vector of predicted values
#' @return A one-row data.frame with R, R2, RMSE, MBE, MAE, RPD, RPIQ
calc_metrics <- function(actual, predicted) {
  actual <- as.numeric(actual)
  predicted <- as.numeric(predicted)

  rmse <- sqrt(mean((actual - predicted)^2, na.rm = TRUE))
  mbe  <- mean(predicted - actual, na.rm = TRUE)
  mae  <- mean(abs(predicted - actual), na.rm = TRUE)
  r    <- cor(actual, predicted, use = "complete.obs")
  r2   <- r^2

  sd_actual  <- sd(actual, na.rm = TRUE)
  iqr_actual <- IQR(actual, na.rm = TRUE)
  rpd  <- ifelse(rmse > 0, sd_actual / rmse, NA)
  rpiq <- ifelse(rmse > 0, iqr_actual / rmse, NA)

  data.frame(
    R = round(r, 3), R2 = round(r2, 3), RMSE = round(rmse, 3),
    MBE = round(mbe, 3), MAE = round(mae, 3),
    RPD = round(rpd, 3), RPIQ = round(rpiq, 3)
  )
}
