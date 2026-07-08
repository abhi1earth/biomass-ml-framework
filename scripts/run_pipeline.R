# ===========================================================================
# scripts/run_pipeline.R
#
# Entry point for the 9-model biomass ML framework.
# Sources all R/ modules, runs the 4-layer validation pipeline, and
# writes metrics + plots to outputs/.
#
# Usage:
#   1. (Optional demo) source("data/generate_synthetic_data.R")
#   2. Edit the CONFIG block below to point at your dataset
#   3. source("scripts/run_pipeline.R")   # run from the repo root
# ===========================================================================

# ---- CONFIG -----------------------------------------------------------
INPUT_FILE <- "data/your_dataset.csv"
OUTPUT_DIR <- "outputs"
TARGET_COL <- "Biomass"
ID_COL     <- "ID"
SPLIT_RATIO <- 0.7
SEED <- 123
# -------------------------------------------------------------------------

required_pkgs <- c("tidyverse", "caret", "pls", "e1071", "Cubist", "earth",
                    "glmnet", "randomForest", "xgboost", "kernlab",
                    "ggplot2", "gridExtra", "dplyr")
missing_pkgs <- required_pkgs[!sapply(required_pkgs, requireNamespace, quietly = TRUE)]
if (length(missing_pkgs) > 0) {
  stop("Missing required packages: ", paste(missing_pkgs, collapse = ", "),
       "\nInstall with install.packages(c(", paste0('"', missing_pkgs, '"', collapse = ", "), "))")
}

# Source all framework modules
source("R/metrics.R")
source("R/data_prep.R")
source("R/train_models.R")
source("R/validation.R")
source("R/plots.R")

dir.create(OUTPUT_DIR, showWarnings = FALSE, recursive = TRUE)

cat("========================================================================\n")
cat("  9-MODEL ML FRAMEWORK: 4-LAYER VALIDATION\n")
cat("========================================================================\n\n")

# 1. Load & split data
cat("[1/6] Loading and splitting data...\n")
split <- load_and_split(INPUT_FILE, target = TARGET_COL, id_col = ID_COL,
                         split_ratio = SPLIT_RATIO, seed = SEED)
cat("      Train:", nrow(split$trainData), "| Test:", nrow(split$testData), "\n\n")

# 2. Train all 9 models
cat("[2/6] Training 9 models (RF, XGB, PLSR, ELNET, KNN, MARS, SVM, Cubist, GPR)...\n")
models <- train_all_models(split)
cat("      Done.\n\n")

# 3. Four-layer metrics
cat("[3/6] Computing 4-layer validation metrics...\n")
calibration_df    <- get_calibration_metrics(models, split)
validation_df      <- get_validation_metrics(models, split)
train_cv_df         <- get_training_cv_summary(models)
test_cv_detailed    <- get_test_cv_detailed(models, split)
test_cv_summary_df  <- summarize_test_cv(test_cv_detailed)
four_layer_table     <- build_four_layer_table(calibration_df, train_cv_df, validation_df, test_cv_summary_df)

write.csv(calibration_df,   file.path(OUTPUT_DIR, "01_Calibration_Metrics.csv"), row.names = FALSE)
write.csv(validation_df,    file.path(OUTPUT_DIR, "02_Validation_Metrics.csv"), row.names = FALSE)
write.csv(train_cv_df,      file.path(OUTPUT_DIR, "03_Training_CV_Summary.csv"), row.names = FALSE)
write.csv(test_cv_detailed, file.path(OUTPUT_DIR, "04_Test_CV_Detailed.csv"), row.names = FALSE)
write.csv(test_cv_summary_df, file.path(OUTPUT_DIR, "05_Test_CV_Summary.csv"), row.names = FALSE)
write.csv(four_layer_table, file.path(OUTPUT_DIR, "06_Four_Layer_Validation_Framework.csv"), row.names = FALSE)
cat("      Metrics written to", OUTPUT_DIR, "\n\n")

# 4. 3x3 calibration plot
cat("[4/6] Building 3x3 calibration plot grid...\n")
cal_grid <- build_3x3_grid(models, split$trainData_model, split$trainData[[TARGET_COL]],
                            label = "Cal", point_color = "#1f77b4")
ggplot2::ggsave(file.path(OUTPUT_DIR, "07_Calibration_3x3_Grid.png"), cal_grid, width = 15, height = 12, dpi = 300)
cat("      Saved 07_Calibration_3x3_Grid.png\n\n")

# 5. 3x3 validation plot
cat("[5/6] Building 3x3 validation plot grid...\n")
val_grid <- build_3x3_grid(models, split$testData_model, split$testData[[TARGET_COL]],
                            label = "Val", point_color = "#2ca02c")
ggplot2::ggsave(file.path(OUTPUT_DIR, "08_Validation_3x3_Grid.png"), val_grid, width = 15, height = 12, dpi = 300)
cat("      Saved 08_Validation_3x3_Grid.png\n\n")

# 6. CV summary plots
cat("[6/6] Building CV summary plots...\n")
p_test_cv <- plot_test_cv_boxplot(test_cv_detailed)
ggplot2::ggsave(file.path(OUTPUT_DIR, "09_Test_CV_Boxplots.png"), p_test_cv, width = 12, height = 7, dpi = 300)

p_train_cv <- plot_train_cv_barplot(train_cv_df)
ggplot2::ggsave(file.path(OUTPUT_DIR, "10_Training_CV_Barplot.png"), p_train_cv, width = 12, height = 7, dpi = 300)
cat("      Saved 09_Test_CV_Boxplots.png and 10_Training_CV_Barplot.png\n\n")

cat("Pipeline complete. Four-layer summary:\n\n")
print(four_layer_table)
cat("\nAll outputs written to:", OUTPUT_DIR, "\n")
