# ===========================================================================
# R/plots.R
# Publication-style plots: 3x3 scatter grids + CV boxplots/barplots
# ===========================================================================

.scatter_theme <- function() {
  ggplot2::theme_minimal() +
    ggplot2::theme(
      plot.title = ggplot2::element_text(hjust = 0.5, face = "bold", size = 12),
      plot.subtitle = ggplot2::element_text(hjust = 0.5, face = "bold", size = 10),
      axis.title = ggplot2::element_text(face = "bold", size = 10),
      axis.text = ggplot2::element_text(face = "bold", size = 9),
      panel.grid = ggplot2::element_blank(),
      panel.border = ggplot2::element_blank(),
      axis.line = ggplot2::element_line(color = "black", size = 0.6)
    )
}

#' Build a single actual-vs-predicted scatter plot
make_scatter_plot <- function(actual, predicted, model_name, label = "Cal", point_color = "#1f77b4") {
  m <- calc_metrics(actual, predicted)
  df <- data.frame(Actual = actual, Predicted = as.numeric(predicted))

  ggplot2::ggplot(df, ggplot2::aes(x = Actual, y = Predicted)) +
    ggplot2::geom_point(color = point_color, alpha = 0.6, size = 2) +
    ggplot2::geom_smooth(method = "lm", se = FALSE, color = "#d62728", linewidth = 1) +
    ggplot2::geom_abline(intercept = 0, slope = 1, linetype = "dashed", color = "gray60", linewidth = 0.8) +
    ggplot2::labs(title = paste0(model_name, " (", label, ")"),
                  subtitle = paste0("R2 = ", m$R2, " | RMSE = ", m$RMSE),
                  x = "Actual", y = "Predicted") +
    .scatter_theme()
}

#' Build the 3x3 grid of scatter plots (calibration or validation) for all models
#'
#' @param models Named list of fitted models
#' @param data data.frame of predictors used for prediction (train or test model-frame)
#' @param actual Vector of true target values matching `data`
#' @param label "Cal" or "Val"
#' @param point_color Hex color for points
build_3x3_grid <- function(models, data, actual, label = "Cal", point_color = "#1f77b4") {
  plots <- lapply(names(models), function(name) {
    pred <- predict_model(name, models[[name]], data)
    make_scatter_plot(actual, pred, name, label, point_color)
  })
  do.call(gridExtra::grid.arrange, c(plots, ncol = 3))
}

#' Boxplot of test-set 10-fold CV R2 per model
plot_test_cv_boxplot <- function(test_cv_detailed) {
  ggplot2::ggplot(test_cv_detailed, ggplot2::aes(x = reorder(Model, -R2), y = R2, fill = Model)) +
    ggplot2::geom_boxplot(alpha = 0.7, linewidth = 1) +
    ggplot2::geom_jitter(width = 0.2, alpha = 0.4, size = 2) +
    ggplot2::labs(title = "Test Set 10-Fold CV Performance (All Models)",
                  subtitle = "Generalization stability across random test folds",
                  x = "Model", y = "Test Fold R2") +
    ggplot2::theme_minimal() +
    ggplot2::theme(
      plot.title = ggplot2::element_text(hjust = 0.5, face = "bold", size = 13),
      plot.subtitle = ggplot2::element_text(hjust = 0.5, face = "bold", size = 11),
      axis.title = ggplot2::element_text(face = "bold", size = 11),
      axis.text = ggplot2::element_text(face = "bold", size = 10),
      axis.text.x = ggplot2::element_text(angle = 45, hjust = 1),
      panel.grid = ggplot2::element_blank(),
      panel.border = ggplot2::element_blank(),
      axis.line = ggplot2::element_line(color = "black", size = 0.6),
      legend.position = "none"
    ) +
    ggplot2::coord_cartesian(ylim = c(0, 1))
}

#' Barplot of training 10-fold CV R2 (mean +/- SD) per model
plot_train_cv_barplot <- function(train_cv_summary) {
  ggplot2::ggplot(train_cv_summary, ggplot2::aes(x = reorder(Model, -CV_Mean_R2), y = CV_Mean_R2, fill = Model)) +
    ggplot2::geom_bar(stat = "identity", alpha = 0.7, linewidth = 1) +
    ggplot2::geom_errorbar(ggplot2::aes(ymin = CV_Mean_R2 - CV_SD_R2, ymax = CV_Mean_R2 + CV_SD_R2),
                            width = 0.3, linewidth = 1) +
    ggplot2::labs(title = "Training 10-Fold CV Performance (All Models)",
                  subtitle = "Generalization ability on training set",
                  x = "Model", y = "CV R2 (Mean +/- SD)") +
    ggplot2::theme_minimal() +
    ggplot2::theme(
      plot.title = ggplot2::element_text(hjust = 0.5, face = "bold", size = 13),
      plot.subtitle = ggplot2::element_text(hjust = 0.5, face = "bold", size = 11),
      axis.title = ggplot2::element_text(face = "bold", size = 11),
      axis.text = ggplot2::element_text(face = "bold", size = 10),
      axis.text.x = ggplot2::element_text(angle = 45, hjust = 1),
      panel.grid = ggplot2::element_blank(),
      panel.border = ggplot2::element_blank(),
      axis.line = ggplot2::element_line(color = "black", size = 0.6),
      legend.position = "none"
    ) +
    ggplot2::coord_cartesian(ylim = c(0, 1))
}
