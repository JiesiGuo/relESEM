# Score-level quantities for a fitted lavaan model

Computes model-based common-factor reliability \\\rho\_{CF}(S)\\, the
direct focal variance ratio \\D_F\\, the squared score-factor
association \\R^2\_{SF}\\, the optional derived comparison \\T_F\\, and
regression factor determinacy (FD and FD\\^2\\) for one or more
prespecified scores, from any fitted single-group lavaan measurement
model: independent-clusters or correlated-factor CFA, ESEM/EFA,
bifactor, or higher-order models.

Use this function when you already have a fitted model.
[`cfa_reliability()`](https://jiesiguo.github.io/relESEM/reference/cfa_reliability.md)
and
[`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md)
fit the model for you and then call it.

## Usage

``` r
score_reliability(fit, scores, focal = NULL, standardized = TRUE)
```

## Arguments

- fit:

  A fitted single-group
  [lavaan::lavaan](https://rdrr.io/pkg/lavaan/man/lavaan.html) object.

- scores:

  A named list that defines the scores. Each element is either a
  character vector of indicator names (unit weights) or a named numeric
  vector of weights whose names are indicator names.

- focal:

  Character vector giving the focal factor of each score, in the order
  of `scores`. By default the names of `scores` are used, so each score
  must be named after its focal factor.

- standardized:

  Logical. Use the completely standardized solution (sum of standardized
  indicators)? Default `TRUE`.

## Value

A data frame with one row per score and the columns `Score`, `Focal`,
`alpha`, `rho_CF`, `D_F`, `R_SF2`, `T_F`, `FD`, `FD2`, `total_variance`,
and `uniqueness_variance`. Values are not rounded.

## Details

**The score comes first.** Each element of `scores` defines one observed
score \\S = w'X\\: which indicators are summed and with which weights.
Scores are never inferred from the estimated loadings. The fitted model
is used only to explain the variance of the score you specified.

**Metric.** With `standardized = TRUE` (the default, and the metric used
in the paper) the score is the weighted sum of *standardized*
indicators, and the completely standardized solution is used. With
`standardized = FALSE` the score is the weighted sum of the indicators
in their raw metric, and the unstandardized solution is used. The two
can differ when item variances differ. Averaging instead of summing
rescales the score and leaves every quantity unchanged.

**Alpha.** `alpha` is coefficient alpha for the same score: standardized
alpha when `standardized = TRUE`, raw alpha otherwise. It is computed
from the sample covariance matrix that lavaan analysed, so with
`missing = "fiml"` it is based on the EM estimate rather than on
listwise or person-mean scores.

**Ordinal indicators.** For models with ordered-categorical indicators
the parameters refer to the underlying continuous response variables.
The quantities then describe a sum of those latent responses, not a sum
of the observed categories (Supplemental Section S6.6), and a warning is
issued.

**Factor orientation.** `D_F`, `R_SF2`, `T_F`, and `FD` are conditional
on the factor orientation of the fitted solution. `rho_CF` is unchanged
by any rotation that preserves \\\Lambda\Phi\Lambda'\\ and \\\Theta\\.

**Higher-order factors.** A higher-order factor has no direct loadings
on the indicators in lavaan's parameterization, so its `D_F` and `T_F`
are 0. Its `R_SF2` and `FD` are computed from the model-implied
covariances and remain meaningful.

## References

Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
reliability paradox: Separating score reliability, construct
representation, and factor recoverability. *Structural Equation
Modeling: A Multidisciplinary Journal*. Manuscript conditionally
accepted for publication.

## See also

[`score_quantities()`](https://jiesiguo.github.io/relESEM/reference/score_quantities.md)
for the matrix-level function.

## Examples

``` r
library(lavaan)
model <- "
  Visual  =~ x1 + x2 + x3
  Textual =~ x4 + x5 + x6
  Speed   =~ x7 + x8 + x9
"
fit <- cfa(model, data = HolzingerSwineford1939, std.lv = TRUE)

scores <- list(
  Visual  = c("x1", "x2", "x3"),
  Textual = c("x4", "x5", "x6"),
  Speed   = c("x7", "x8", "x9")
)
score_reliability(fit, scores)
#>     Score   Focal     alpha    rho_CF       D_F     R_SF2       T_F        FD
#> 1  Visual  Visual 0.6271839 0.6258389 0.6258389 0.6258389 0.6258389 0.8494261
#> 2 Textual Textual 0.8848435 0.8850016 0.8850016 0.8850016 0.8850016 0.9421855
#> 3   Speed   Speed 0.6896036 0.6913742 0.6913742 0.6913742 0.6913742 0.8486582
#>         FD2 total_variance uniqueness_variance
#> 1 0.7215247       5.043407           1.8870469
#> 2 0.8877135       7.316695           0.8414086
#> 3 0.7202207       5.542701           1.7106204

# A score that is not named after a factor: say which factor is focal
score_reliability(fit, list(All9 = paste0("x", 1:9)), focal = "Visual")
#>   Score  Focal     alpha    rho_CF       D_F     R_SF2       T_F        FD
#> 1  All9 Visual 0.7604022 0.8422544 0.1121634 0.5306945 0.4155601 0.8494261
#>         FD2 total_variance uniqueness_variance
#> 1 0.7215247       28.14073            4.439076
```
