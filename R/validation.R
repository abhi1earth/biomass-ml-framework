# ===========================================================================
# R/validation.R
# The 4-layer validation framework:
#   1. Calibration (train fit)
#   2. Training 10-fold CV
#   3. Single test-set holdout
#   4. Test-set 10-fold CV (stability check)
# ===========================================================================

#' Compute calibration (training-set fit) metrics for all models
get_calibration_metrics <- function(models, split) {
  rows <- lapply(names(models), function(name) {
    pred <- predict_model(name, models[[name]], split$trainData_model)
    m <- calc_metrics(split$trainData[[split$target]], pred)
    m$Model <- name
    m
  })
  do.call(rbind, rows)
}

#' Compute single holdout test-set metrics for all models
get_validation_metrics <- function(models, split) {
  rows <- lapply(names(models), function(name) {
    pred <- predict_model(name, models[[name]], split$testData_model)
    m <- calc_metrics(split$testData[[split$target]], pred)
    m$Model <- name
    m
  })
  do.call(rbind, rows)
}

#' Compute training 10-fold CV summary (pulled from each model's resample slot)
get_training_cv_summary <- function(models) {
  rows <- lapply(names(models), function(name) {
    cv <- models[[name]]$resample
    if (is.null(cv)) return(NULL)
    data.frame(
      Model = name,
      CV_Mean_R2 = round(mean(cv$Rsquared, na.rm = TRUE), 3),
      CV_SD_R2   = round(sd(cv$Rsquared, na.rm = TRUE), 3),
      CV_Min_R2  = round(min(cv$Rsquared, na.rm = TRUE), 3),
      CV_Max_R2  = round(max(cv$Rsquared, na.rm = TRUE), 3)
    )
  })
  do.call(rbind, rows)
}

#' Apply 10-fold CV to the TEST set (stability check) for all models
get_test_cv_detailed <- function(models, split, k = 10) {
  target <- split$target
  folds <- caret::createFolds(split$testData[[target]], k = k, list = TRUE, returnTrain = FALSE)

  out <- lapply(names(models), function(name) {
    model <- models[[name]]
    res <- data.frame(Model = name, Fold = 1:k, R2 = NA, RMSE = NA, MAE = NA)
    for (f in 1:k) {
      idx <- folds[[f]]
      actual <- split$testData[[target]][idx]
      fold_data <- split$testData_model[idx, ]
      pred <- predict_model(name, model, fold_data)
      m <- calc_metrics(actual, pred)
      res$R2[f] <- m$R2; res$RMSE[f] <- m$RMSE; res$MAE[f] <- m$MAE
    }
    res
  })
  do.call(rbind, out)
}

#' Summarize test-set CV results (mean/sd/min/max per model)
summarize_test_cv <- function(test_cv_detailed) {
  test_cv_detailed |>
    dplyr::group_by(Model) |>
    dplyr::summarize(
      Test_CV_Mean_R2 = round(mean(R2, na.rm = TRUE), 3),
      Test_CV_SD_R2   = round(sd(R2, na.rm = TRUE), 3),
      Test_CV_Min_R2  = round(min(R2, na.rm = TRUE), 3),
      Test_CV_Max_R2  = round(max(R2, na.rm = TRUE), 3),
      .groups = "drop"
    )
}

#' Combine all 4 layers into one comparison table
build_four_layer_table <- function(calibration_df, train_cv_df, validation_df, test_cv_summary_df) {
  calibration_df |>
    dplyr::select(Model, R2) |>
    dplyr::rename(Cal_R2 = R2) |>
    dplyr::left_join(train_cv_df |> dplyr::select(Model, CV_Mean_R2) |>
                        dplyr::rename(Train_CV_R2 = CV_Mean_R2), by = "Model") |>
    dplyr::left_join(validation_df |> dplyr::select(Model, R2) |>
                        dplyr::rename(Test_Single_R2 = R2), by = "Model") |>
    dplyr::left_join(test_cv_summary_df |>
                        dplyr::select(Model, Test_CV_Mean_R2, Test_CV_SD_R2), by = "Model") |>
    dplyr::select(Model, Cal_R2, Train_CV_R2, Test_Single_R2, Test_CV_Mean_R2, Test_CV_SD_R2)
}
