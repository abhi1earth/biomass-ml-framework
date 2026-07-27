# Biomass-ML: A 9-Model Framework with 4-Layer Validation

A modular R framework for training and rigorously validating **9 machine
learning models** — Random Forest, XGBoost, PLSR, Elastic Net, KNN, MARS,
SVM, Cubist, and Gaussian Process Regression — for regression tasks such as
predicting vegetation/grassland biomass from remote sensing or environmental
predictors.

Built around a **4-layer validation framework** to guard against overstating
model performance from a single lucky train/test split:

|Layer|What it checks|
|-|-|
|1. Calibration|Fit on the training set|
|2. Training 10-fold CV|Cross-validated performance during training|
|3. Test-set holdout|Performance on a single unseen 30% split|
|4. Test-set 10-fold CV|Whether that holdout performance is *stable*, not lucky|

Originally developed for a semi-arid grassland (Karnataka, India) biomass monitoring project (NASF) at
**ICAR – Indian Grassland and Fodder Research Institute (IGFRI)**.

## Status

This framework accompanies a manuscript currently under peer review.
**No project data is included in this repository** — only the reusable code.
A demo synthetic dataset is provided so anyone can run the full pipeline
immediately. Citation details will be added once the paper is published.

## Repository structure

```
.
├── R/                              # framework modules (reusable functions)
│   ├── metrics.R                   # calc\_metrics(): R2, RMSE, MAE, RPD, RPIQ...
│   ├── data\_prep.R                 # load\_and\_split(): train/test split
│   ├── train\_models.R              # train\_all\_models(), predict\_model()
│   ├── validation.R                # the 4-layer validation functions
│   └── plots.R                     # 3x3 scatter grids, CV boxplots/barplots
├── scripts/
│   └── run\_pipeline.R              # main entry point - runs everything
├── data/
│   └── generate\_synthetic\_data.R   # creates a demo dataset (no real data included)
├── outputs/                        # generated metrics + plots (git-ignored)
├── CITATION.cff                    # GitHub-native citation metadata
├── LICENSE                         # CC BY-NC 4.0
└── README.md
```

## Requirements

* R >= 4.2
* Packages: `tidyverse`, `caret`, `pls`, `e1071`, `Cubist`, `earth`,
`glmnet`, `randomForest`, `xgboost`, `kernlab`, `ggplot2`, `gridExtra`

```r
install.packages(c("tidyverse", "caret", "pls", "e1071", "Cubist", "earth",
                    "glmnet", "randomForest", "xgboost", "kernlab",
                    "ggplot2", "gridExtra"))
```

## Quick start (with demo data)

```r
# From the repo root:
source("data/generate\_synthetic\_data.R")   # writes data/your\_dataset.csv
source("scripts/run\_pipeline.R")           # runs the full 4-layer pipeline
```

Outputs (10 CSVs + PNGs covering calibration, validation, and CV summaries)
are written to `outputs/`.

## Using your own data

Replace `data/your\_dataset.csv` with your own file containing:

* an `ID` column (sample identifier)
* a target column (default name `Biomass` — change `TARGET\_COL` in
`scripts/run\_pipeline.R` if yours differs)
* any number of numeric predictor columns

Then just re-run `source("scripts/run\_pipeline.R")`.

## Extending the framework

Each module in `R/` is self-contained:

* Add a model → extend `train\_all\_models()` and `predict\_model()` in `R/train\_models.R`
* Add a metric → extend `calc\_metrics()` in `R/metrics.R`
* Add a plot → add a function to `R/plots.R`

## Citation & Attribution

Developed by **Abhishek Chakraborty**, Young Professional-I (YP-I), 
ICAR-IGFRI, under the NASF project **"Natural Grassland Ecosystem 
Monitoring System for Peninsular and Trans-Himalayan India to Sustain 
Pastoral Communities"** (Project Code: 10010), with methodological 
guidance from the project PI, **Dr. Avijit Ghosh**, Scientist, GSM 
Division, ICAR-IGFRI.

See CITATION.cff for structured citation metadata.

If you use or adapt this framework, please credit the author and, once 
available, cite the associated publication.

Questions, collaboration, or permissions beyond the licence:
**abhishekchakraborty392@gmail.com**

## License

CC BY-NC 4.0 — free to use/adapt for research and academic purposes with
attribution; commercial use requires permission. See [LICENSE](LICENSE).

