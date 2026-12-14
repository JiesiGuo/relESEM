# Score reliability under an independent-clusters CFA

Fits a confirmatory factor model in which every item loads only on its
designated factor, and reports, for the unit-weighted sum of each
factor's items: coefficient alpha, conventional CFA omega, the
score-level quantities of Marsh, Guo, and Olvera Astivia (2026), and
regression factor determinacy.

Use it as the restrictive reference model for
[`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md),
or on its own when independent clusters is a defensible representation.

## Usage

``` r
cfa_reliability(
  data,
  factor_structure,
  std.lv = TRUE,
  estimator = "ML",
  standardized = TRUE,
  ...
)
```

## Arguments

- data:

  A data frame containing the observed variables.

- factor_structure:

  A named list. Names are factor labels and values are character vectors
  of item names, for example
  `list(f1 = c("item1", "item2", "item3"), f2 = c("item4", "item5", "item6"))`.
  These item sets also define the scores.

- std.lv:

  Logical. Identify the model by fixing factor variances to 1? Default
  `TRUE`.

- estimator:

  Estimator passed to lavaan. Default `"ML"`.

- standardized:

  Logical. Evaluate sums of standardized items (`TRUE`, default) or sums
  of raw items (`FALSE`)?

- ...:

  Further arguments passed to
  [`lavaan::cfa()`](https://rdrr.io/pkg/lavaan/man/cfa.html), for
  example `missing = "fiml"` or `ordered = TRUE`.

## Value

An object of class `cfa_reliability`: a list with

- fit_indices:

  CFI, TLI, RMSEA, and SRMR.

- reliability:

  Data frame with one row per factor/score and the columns `Factor`,
  `alpha`, `omega_CFA`, `rho_CF`, `D_F`, `R_SF2`, `T_F`, `FD`, and `FD2`
  (unrounded).

- factor_correlations:

  Factor correlation matrix.

- loadings:

  Standardized loadings (or unstandardized loadings if
  `standardized = FALSE`).

- uniquenesses:

  Residual variances in the same metric.

- scores:

  The scoring rules that were evaluated.

- standardized:

  The metric that was used.

- model:

  The fitted lavaan object.

- converged:

  Logical.

## Details

The score for each factor is the unit-weighted sum of the items listed
for that factor. With `standardized = TRUE` (the default, and the metric
used in the paper) it is the sum of the standardized items; with
`standardized = FALSE` it is the sum of the raw items.

In an independent-clusters CFA the scored items have no modeled nonfocal
pathways, so \\\omega\_{CFA} = \rho\_{CF}(S) = D_F = R^2\_{SF} = T_F\\
by construction. All columns are returned so that the table has the same
layout as the one from
[`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md);
the print method shows the collapsed version. The equality says nothing
about whether the restricted model is adequate: if it is misspecified,
\\\omega\_{CFA}\\ need not estimate the common-factor reliability of the
score at all (Supplemental Section S7). Check model fit first.

Missing data: lavaan deletes incomplete cases listwise unless told
otherwise. Pass `missing = "fiml"` through `...` for full-information
maximum likelihood.

## References

Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
reliability paradox: Separating score reliability, construct
representation, and factor recoverability. *Structural Equation
Modeling: A Multidisciplinary Journal*. Manuscript conditionally
accepted for publication.

## See also

[`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md),
[`compare_models()`](https://jiesiguo.github.io/relESEM/reference/compare_models.md),
[`score_reliability()`](https://jiesiguo.github.io/relESEM/reference/score_reliability.md).

## Examples

``` r
library(lavaan)
#> This is lavaan 0.7-4
#> lavaan is FREE software! Please report any bugs.
HS <- HolzingerSwineford1939[, paste0("x", 1:9)]
factors <- list(
  Visual  = c("x1", "x2", "x3"),
  Textual = c("x4", "x5", "x6"),
  Speed   = c("x7", "x8", "x9")
)
cfa_results <- cfa_reliability(HS, factors)
cfa_results
#> 
#> === CFA MODEL RESULTS ===
#> 
#> Model fit:
#>   CFI   = 0.931
#>   TLI   = 0.896
#>   RMSEA = 0.092
#>   SRMR  = 0.065
#> 
#> Scores: unit-weighted sums of standardized items:
#>   Factor alpha omega_CFA    FD   FD2
#>   Visual 0.627     0.626 0.849 0.722
#>  Textual 0.885     0.885 0.942 0.888
#>    Speed 0.690     0.691 0.849 0.720
#> 
#> No scored item loads on a nonfocal factor, so
#> omega_CFA = rho_CF = D_F = R_SF2 = T_F for every score.
#> 
#> Factor correlations:
#>         Visual Textual Speed
#> Visual   1.000   0.459 0.471
#> Textual  0.459   1.000 0.283
#> Speed    0.471   0.283 1.000
```
