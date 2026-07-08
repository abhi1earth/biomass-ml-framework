# ===========================================================================
# R/data_prep.R
# Loading and splitting data
# ===========================================================================

#' Load data and create a stratified train/test split
#'
#' @param input_file Path to CSV file
#' @param target Name of the target column
#' @param id_col Name of the sample ID column
#' @param split_ratio Proportion of data used for training (default 0.7)
#' @param seed Random seed for reproducibility
#' @return A list with trainData, testData, trainData_model, testData_model, predictors
load_and_split <- function(input_file, target = "Biomass", id_col = "ID",
                            split_ratio = 0.7, seed = 123) {
  set.seed(seed)

  ml_data <- read.csv(input_file)
  ml_data <- na.omit(ml_data)

  predictors <- setdiff(names(ml_data), c(id_col, target))

  trainIndex <- caret::createDataPartition(ml_data[[target]], p = split_ratio, list = FALSE)
  trainData <- ml_data[trainIndex, ]
  testData  <- ml_data[-trainIndex, ]

  trainData_model <- trainData[, c(predictors, target)]
  testData_model  <- testData[, c(predictors, target)]

  list(
    trainData = trainData,
    testData = testData,
    trainData_model = trainData_model,
    testData_model = testData_model,
    predictors = predictors,
    target = target,
    id_col = id_col
  )
}
