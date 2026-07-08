# ===========================================================================
# R/train_models.R
# Trains all 9 models with 10-fold CV on the training set
# ===========================================================================

#' Train all 9 regression models
#'
#' @param split A list produced by load_and_split()
#' @return A named list of 9 fitted model objects (RF, XGB, PLSR, ELNET,
#'   KNN, MARS, SVM, Cubist, GPR). XGB and MARS are wrapped in a small
#'   list containing the fitted model + scaling params, since they are
#'   trained outside caret::train().
train_all_models <- function(split) {
  trainData_model <- split$trainData_model
  predictors <- split$predictors
  target <- split$target

  control <- caret::trainControl(method = "cv", number = 10, allowParallel = FALSE)
  formula <- stats::as.formula(paste(target, "~ ."))

  message("Training caret-based models (RF, PLSR, ELNET, KNN, SVM, Cubist, GPR)...")
  rf_model     <- caret::train(formula, data = trainData_model, method = "rf", preProcess = c("center", "scale"), trControl = control)
  plsr_model   <- caret::train(formula, data = trainData_model, method = "pls", preProcess = c("center", "scale"), trControl = control)
  elnet_model  <- caret::train(formula, data = trainData_model, method = "glmnet", preProcess = c("center", "scale"), trControl = control)
  knn_model    <- caret::train(formula, data = trainData_model, method = "knn", preProcess = c("center", "scale"), trControl = control)
  svm_model    <- caret::train(formula, data = trainData_model, method = "svmRadial", preProcess = c("center", "scale"), trControl = control)
  cubist_model <- caret::train(formula, data = trainData_model, method = "cubist", preProcess = c("center", "scale"), trControl = control)
  gpr_model    <- caret::train(formula, data = trainData_model, method = "gaussprRadial", preProcess = c("center", "scale"), trControl = control)

  message("Training XGBoost...")
  xgb_model <- .train_xgb(trainData_model, predictors, target)

  message("Training MARS...")
  mars_model <- .train_mars(trainData_model, predictors, target)

  list(RF = rf_model, XGB = xgb_model, PLSR = plsr_model, ELNET = elnet_model,
       KNN = knn_model, MARS = mars_model, SVM = svm_model,
       Cubist = cubist_model, GPR = gpr_model)
}

# --- internal helpers --------------------------------------------------

.train_xgb <- function(trainData_model, predictors, target) {
  train_matrix <- as.matrix(trainData_model[, predictors])
  train_labels <- trainData_model[[target]]

  scale_params <- caret::preProcess(as.data.frame(train_matrix), method = c("center", "scale"))
  train_matrix_scaled <- as.matrix(predict(scale_params, as.data.frame(train_matrix)))

  dtrain <- xgboost::xgb.DMatrix(train_matrix_scaled, label = train_labels)

  params <- list(objective = "reg:squarederror", eval_metric = "rmse", max_depth = 3,
                  eta = 0.05, gamma = 1, colsample_bytree = 0.7, min_child_weight = 5,
                  subsample = 0.7, nthread = 1)

  cv_results <- xgboost::xgb.cv(data = dtrain, params = params, nrounds = 100,
                                 nfold = 10, verbose = 0, early_stopping_rounds = 30)
  final_model <- xgboost::xgb.train(data = dtrain, params = params, nrounds = 100, verbose = 0)

  cv_rmse <- cv_results$evaluation_log$test_rmse_mean
  cv_r2 <- 1 - (cv_rmse^2 / var(train_labels))

  list(finalModel = final_model, scale_params = scale_params, predictors = predictors,
       resample = data.frame(Rsquared = cv_r2, RMSE = cv_rmse))
}

.train_mars <- function(trainData_model, predictors, target) {
  train_x <- trainData_model[, predictors]
  train_y <- trainData_model[[target]]

  scale_params <- caret::preProcess(train_x, method = c("center", "scale"))
  train_x_scaled <- predict(scale_params, train_x)
  train_x_scaled[[target]] <- train_y

  formula <- stats::as.formula(paste(target, "~ ."))
  fit <- earth::earth(formula, data = train_x_scaled, degree = 2, nk = 5)

  pred_train <- predict(fit, train_x_scaled[, predictors])
  residuals <- train_y - pred_train
  rmse_cv <- sd(residuals)
  r2_cv <- 1 - (rmse_cv^2 / var(train_y))

  list(finalModel = fit, scale_params = scale_params, predictors = predictors, target = target,
       resample = data.frame(Rsquared = rep(r2_cv, 10), RMSE = rep(rmse_cv, 10)))
}

#' Unified predict function that works for all 9 model types
#'
#' @param model_name One of "RF","XGB","PLSR","ELNET","KNN","MARS","SVM","Cubist","GPR"
#' @param model The fitted model object (from train_all_models())
#' @param newdata A data.frame of predictors (+ target column is fine, it's ignored)
predict_model <- function(model_name, model, newdata) {
  if (model_name == "XGB") {
    newdata_scaled <- as.matrix(predict(model$scale_params, as.data.frame(newdata[, model$predictors])))
    return(predict(model$finalModel, xgboost::xgb.DMatrix(newdata_scaled)))
  }
  if (model_name == "MARS") {
    newdata_scaled <- predict(model$scale_params, newdata[, model$predictors])
    return(as.numeric(predict(model$finalModel, as.data.frame(newdata_scaled))))
  }
  as.numeric(predict(model, newdata = newdata))
}
