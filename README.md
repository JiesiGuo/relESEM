# relESEM: Reliability and Replicability Indices for CFA and ESEM

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
[![R](https://img.shields.io/badge/R-%3E%3D%203.5.0-blue)](https://www.r-project.org/)

The `relESEM` package provides comprehensive tools for calculating reliability and replicability indices for Confirmatory Factor Analysis (CFA) and Exploratory Structural Equation Modeling (ESEM) with target rotation.

## Overview

The package calculates multiple reliability and replicability indices:

- **Cronbach's Alpha (α)**: Classical internal consistency measure
- **McDonald's Omega (ω)**: Model-based composite reliability 
- **Factor Determinacy (FD)**: Correlation between estimated and true factor scores
- **Hancock's H**: Construct reliability/replicability measure
- **Model Fit Indices**: CFI, TLI, RMSEA, SRMR

Key features:
- Support for both CFA and ESEM models
- Target rotation for ESEM with cross-loadings
- Automatic handling of missing data via FIML
- Model comparison tools
- Publication-ready output formatting

## Installation

To install relESEM, run the following code:

```r
# Install from GitHub
# install.packages("remotes")
remotes::install_github("jiesiguo/relESEM")

# Or install from local source
install.packages("path/to/relESEM", repos = NULL, type = "source")
```

## Getting Started

```r
library(relESEM)
```

## Running a Basic CFA Analysis

We'll use the classic Holzinger-Swineford (1939) dataset from the lavaan package to demonstrate a basic CFA reliability analysis.

```r
library(relESEM)
library(lavaan)

# Load example data
data("HolzingerSwineford1939")
HS_data <- HolzingerSwineford1939[, paste0("x", 1:9)]

# Define factor structure
cfa_factors <- list(
  Visual = c("x1", "x2", "x3"),
  Textual = c("x4", "x5", "x6"),
  Speed = c("x7", "x8", "x9")
)

# Run CFA reliability analysis
cfa_results <- cfa_reliability(
  data = HS_data,
  factor_structure = cfa_factors
)

# Display results
print(cfa_results)
```

```
=== CFA MODEL RESULTS ===

$fit_indices
  cfi   tli rmsea  srmr 
0.931 0.896 0.092 0.065 

$reliability
   Factor Alpha Omega_CFA FD_CFA H_CFA
1  Visual 0.626     0.626  0.623 0.688
2 Textual 0.883     0.885  0.658 0.885
3   Speed 0.688     0.691  0.658 0.703

$factor_correlations
        Visual Textul Speed
Visual   1.000             
Textual  0.459  1.000      
Speed    0.471  0.283 1.000

$loadings
   Visual Textul Speed
x1  0.772  0.000 0.000
x2  0.424  0.000 0.000
x3  0.581  0.000 0.000
x4  0.000  0.852 0.000
x5  0.000  0.855 0.000
x6  0.000  0.838 0.000
x7  0.000  0.000 0.570
x8  0.000  0.000 0.723
x9  0.000  0.000 0.665

$model
lavaan 0.6-20 ended normally after 20 iterations

  Estimator                                         ML
  Optimization method                           NLMINB
  Number of model parameters                        21

  Number of observations                           301

Model Test User Model:
                                                      
  Test statistic                                85.306
  Degrees of freedom                                24
  P-value (Chi-square)                           0.000

$converged
[1] TRUE
```

The results show that all factors demonstrate acceptable reliability (α > 0.67), with the Textual factor showing the highest reliability indices. The model fit is marginally acceptable.

## Running an ESEM Analysis

ESEM allows for cross-loadings between factors, providing a more flexible factor structure:

```r
# Define target structure (same as CFA)
esem_targets <- list(
  Visual = c("x1", "x2", "x3"),
  Textual = c("x4", "x5", "x6"),
  Speed = c("x7", "x8", "x9")
)

# Run ESEM reliability analysis
esem_results <- esem_reliability(
  data = HS_data,
  target_structure = esem_targets
)

print(esem_results)
```

```
=== ESEM MODEL RESULTS ===

$fit_indices
  cfi   tli rmsea  srmr 
0.988 0.963 0.055 0.017 

$reliability
   Factor Alpha Omega_Target FD_ESEM H_ESEM
1  Visual 0.626        0.636   0.608  0.687
2 Textual 0.883        0.886   0.645  0.889
3   Speed 0.688        0.720   0.649  0.731

$omega_esem2 # composite reliability for ESEM (Hu et al., 2022)
[1] 0.851

$factor_correlations
        Visual Textul Speed
Visual   1.000             
Textual  0.340  1.000      
Speed    0.314  0.260 1.000

$loadings
   Visual Textul  Speed
x1  0.589  0.174  0.075
x2  0.510  0.032 -0.084
x3  0.676 -0.089  0.073
x4  0.020  0.840  0.008
x5 -0.068  0.890  0.004
x6  0.077  0.805 -0.005
x7 -0.229  0.036  0.736
x8  0.025 -0.047  0.732
x9  0.309  0.017  0.505

$target_matrix
      [,1] [,2] [,3]
 [1,]    1    0    0
 [2,]    1    0    0
 [3,]    1    0    0
 [4,]    0    1    0
 [5,]    0    1    0
 [6,]    0    1    0
 [7,]    0    0    1
 [8,]    0    0    1
 [9,]    0    0    1

$model
lavaan 0.6-20 ended normally after 2 iterations

  Estimator                                         ML
  Optimization method                           NLMINB
  Number of model parameters                        39
  Row rank of the constraints matrix                 6

  Rotation method                          PST OBLIQUE
  Rotation algorithm (rstarts)                GPA (30)
  Standardized metric                             TRUE
  Row weights                                     None

  Number of observations                           301

Model Test User Model:
                                                      
  Test statistic                                22.897
  Degrees of freedom                                12
  P-value (Chi-square)                           0.029

$converged
[1] TRUE
```

The ESEM model shows perfect fit due to the additional degrees of freedom from allowing cross-loadings. The reliability indices remain similar to CFA.

## Comparing CFA and ESEM Models

The package provides tools to directly compare CFA and ESEM results:

```r
comparison <- compare_models(cfa_results, esem_results)
```

```
=== MODEL COMPARISON ===

Fit Indices:
 Index   CFA  ESEM Difference
   CFI 0.931 0.988      0.057
   TLI 0.896 0.963      0.067
 RMSEA 0.092 0.055     -0.037
  SRMR 0.065 0.017     -0.048


Reliability Comparison:
  Factor Alpha Omega_CFA FD_CFA H_CFA Omega_Target FD_ESEM H_ESEM
   Speed 0.688     0.691  0.658 0.703        0.720   0.649  0.731
 Textual 0.883     0.885  0.658 0.885        0.886   0.645  0.889
  Visual 0.626     0.626  0.623 0.688        0.636   0.608  0.687

Composite Omega (ESEM2): 0.851


Model Improvement Indices:
CFI improvement: 0.057 (meaningful)
TLI improvement: 0.067 (meaningful)
RMSEA reduction: 0.037 (meaningful)
SRMR reduction: 0.048 (meaningful)
```

## ESEM with Non-Target Items

You can include items that are free to load on any factor:

```r
# Simulate data with additional non-target items
set.seed(123)
n <- 300
library(MASS)

# Create correlation matrix for 12 items
Sigma <- matrix(0.3, 12, 12)
diag(Sigma) <- 1
# Stronger within-factor correlations
Sigma[1:3, 1:3] <- Sigma[4:6, 4:6] <- Sigma[7:9, 7:9] <- 0.6
diag(Sigma) <- 1

# Generate data
sim_data <- as.data.frame(mvrnorm(n, mu = rep(0, 12), Sigma = Sigma))
names(sim_data) <- paste0("item", 1:12)

# Define target structure (first 9 items)
target_structure <- list(
  Factor1 = paste0("item", 1:3),
  Factor2 = paste0("item", 4:6),
  Factor3 = paste0("item", 7:9)
)

# Define non-target items
non_targets <- paste0("item", 10:12)

# Run ESEM with non-target items
esem_with_nontargets <- esem_reliability(
  data = sim_data,
  target_structure = target_structure,
  non_target_items = non_targets
)

print(esem_with_nontargets)
```

## Checking Reliability Thresholds

The package includes functions to check if your factors meet conventional reliability thresholds:

```r
check_reliability(cfa_results, 
                 alpha_threshold = 0.70,
                 omega_threshold = 0.70,
                 fd_threshold = 0.80,
                 h_threshold = 0.70)
```

```
Reliability Threshold Check:
Alpha threshold: 0.70
Omega threshold: 0.70
FD threshold: 0.80
H threshold: 0.70

   Factor Alpha_OK Omega_OK FD_OK  H_OK All_OK
1  Visual    FALSE    FALSE FALSE FALSE  FALSE
2 Textual     TRUE     TRUE FALSE  TRUE  FALSE
3   Speed    FALSE    FALSE FALSE  TRUE  FALSE

0 out of 3 factors meet all reliability thresholds
```

## Exporting Results

Export results to CSV format for further analysis or reporting:

```r
# Export to CSV files
export_results(cfa_results, 
              filename = "my_cfa_results.csv",
              include_loadings = TRUE)

# This creates:
# - my_cfa_results_fit.csv
# - my_cfa_results_reliability.csv
# - my_cfa_results_correlations.csv
# - my_cfa_results_loadings.csv
```

## Creating Publication-Ready Tables

```r
# Create a combined reliability table
table <- create_reliability_table(
  cfa_results, esem_results,
  model_names = c("CFA", "ESEM")
)

print(table)
```

```
  Model  Factor Alpha Omega    FD     H
1   CFA  Visual 0.626 0.626 0.623 0.688
2   CFA Textual 0.883 0.885 0.658 0.885
3   CFA   Speed 0.688 0.691 0.658 0.703
4  ESEM  Visual 0.626 0.636 0.608 0.687
5  ESEM Textual 0.883 0.886 0.645 0.889
6  ESEM   Speed 0.688 0.720 0.649 0.731
```

## Handling Missing Data

The package automatically uses Full Information Maximum Likelihood (FIML) when ML-based estimators are used:

```r
# Create data with missing values
HS_missing <- HS_data
set.seed(456)
missing_idx <- sample(1:length(as.matrix(HS_missing)), size = 50)
HS_missing[missing_idx] <- NA

# FIML is applied automatically with ML estimator
cfa_missing <- cfa_reliability(
  data = HS_missing,
  factor_structure = cfa_factors,
  estimator = "ML"  # Uses FIML automatically
)

print(cfa_missing)
```

## Different Estimators

Use different estimators based on your data type:

```r
# For non-normal continuous data
cfa_mlr <- cfa_reliability(
  data = HS_data,
  factor_structure = cfa_factors,
  estimator = "MLR"
)

# For ordinal/categorical data
# cfa_wlsmv <- cfa_reliability(
#   data = ordinal_data,
#   factor_structure = cfa_factors,
#   estimator = "WLSMV"
# )
```

## Understanding the Indices

### Reliability Indices

| Index | Range | Acceptable | Good | Interpretation |
|-------|-------|------------|------|----------------|
| **Cronbach's α** | 0-1 | ≥ 0.70 | ≥ 0.80 | Internal consistency |
| **McDonald's ω** | 0-1 | ≥ 0.70 | ≥ 0.80 | Composite reliability |
| **Factor Determinacy** | 0-1 | ≥ 0.80 | ≥ 0.90 | Factor score accuracy |
| **Hancock's H** | 0-1 | ≥ 0.70 | ≥ 0.80 | Construct replicability |

### Model Fit Indices

| Index | Good Fit | Acceptable Fit |
|-------|----------|----------------|
| **CFI** | ≥ 0.95 | ≥ 0.90 |
| **TLI** | ≥ 0.95 | ≥ 0.90 |
| **RMSEA** | ≤ 0.06 | ≤ 0.08 |
| **SRMR** | ≤ 0.08 | ≤ 0.10 |

## Advanced Usage

### Accessing lavaan Model Objects

For advanced users who need access to the underlying lavaan model:

```r
# Access the lavaan model
cfa_model <- cfa_results$model

# Get additional information
summary(cfa_model, standardized = TRUE)
modificationIndices(cfa_model, sort = TRUE)
```

### Extracting Specific Information

```r
# Extract loadings with formatting
loadings <- extract_loadings(cfa_results, cutoff = 0.3, digits = 3)

# Get specific reliability values
alpha_values <- cfa_results$reliability$Alpha
omega_values <- cfa_results$reliability$Omega_CFA

# Access factor correlations
correlations <- cfa_results$factor_correlations
```

## Citation

If you use this package in your research, please cite it as:

```bibtex
@Manual{relESEM2025,
  title = {relESEM: Reliability and Replicability Indices for CFA and ESEM},
  author = {Jiesi Guo, Herbert W. Marsh},
  year = {2025},
  note = {R package version 1.0.0},
  url = {https://github.com/yourusername/relESEM}
}
```

## References

Key references for the methods implemented:

- Cronbach, L. J. (1951). Coefficient alpha and the internal structure of tests. *Psychometrika*, 16(3), 297-334.

- McDonald, R. P. (1999). *Test theory: A unified treatment*. Lawrence Erlbaum Associates.

- Hancock, G. R., & Mueller, R. O. (2001). Rethinking construct reliability within latent variable systems. In R. Cudeck, S. du Toit, & D. Sörbom (Eds.), *Structural equation modeling: Present and future* (pp. 195-216).

- Fu, Y., Wen, Z., & Wang, Y. (2022). A comparison of reliability estimation based on confirmatory factor analysis and exploratory structural equation models. *Educational and Psychological Measurement*, 82(2), 205-224. https://doi.org/10.1177/00131644211008953 

- Marsh, H. W., Morin, A. J., Parker, P. D., & Kaur, G. (2014). Exploratory structural equation modeling: An integration of the best features of exploratory and confirmatory factor analysis. *Annual Review of Clinical Psychology*, 10, 85-110.

- Rodriguez, A., Reise, S. P., & Haviland, M. G. (2016). Evaluating bifactor models: Calculating and interpreting statistical indices. *Psychological Methods*, 21(2), 137-150.

## Getting Help

- **Documentation**: Full documentation is available via `?cfa_reliability` and `?esem_reliability`
- **Issues**: Report bugs or request features at [GitHub Issues](https://github.com/yourusername/relESEM/issues)
- **Questions**: For questions about the package, please open a discussion on GitHub

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss what you would like to change.

## License

This package is licensed under GPL (>= 3). See the LICENSE file for details.

## Acknowledgments

This package builds upon the excellent `lavaan` package by Yves Rosseel. We are grateful for the foundational work that makes this package possible.
