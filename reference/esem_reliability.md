# Score reliability, construct representation, and factor recoverability under target-rotated ESEM

Fits an exploratory structural equation model (ESEM) with oblique target
rotation, in which every item may load on every factor, and reports for
the unit-weighted sum of each factor's designated items the quantities
of Marsh, Guo, and Olvera Astivia (2026):

- `rho_CF`: model-based common-factor reliability of the score;

- `D_F`: pattern-based direct focal variance ratio;

- `R_SF2`: structure-based squared score-factor association;

- `T_F`: optional derived target-restricted focal comparison;

- `FD`, `FD2`: regression factor determinacy and its square;

together with coefficient alpha for the same score and model fit.

## Usage

``` r
esem_reliability(
  data,
  target_structure,
  non_target_items = NULL,
  rotation = "target",
  estimator = "ML",
  standardized = TRUE,
  rotation.args = list(),
  ...
)
```

## Arguments

- data:

  A data frame containing the observed variables.

- target_structure:

  A named list. Names are factor labels and values are character vectors
  of the designated (target) items of each factor, for example
  `list(f1 = c("item1", "item2", "item3"), f2 = c("item4", "item5", "item6"))`.
  These item sets also define the scores.

- non_target_items:

  Optional character vector of additional items to include in the model.
  They are not designated to any factor, are free to load on all
  factors, and are not part of any score.

- rotation:

  Rotation method passed to lavaan. Default `"target"`. For any other
  method (for example `"geomin"`) no target matrix is used, the factor
  labels are not tied to the designated items, and a warning is issued.

- estimator:

  Estimator passed to lavaan. Default `"ML"`.

- standardized:

  Logical. Evaluate sums of standardized items (`TRUE`, default) or sums
  of raw items (`FALSE`)?

- rotation.args:

  Optional list of further rotation arguments passed to lavaan (for
  example `list(rstarts = 100)`). A `target` element overrides the
  target matrix built from `target_structure`.

- ...:

  Further arguments passed to
  [`lavaan::sem()`](https://rdrr.io/pkg/lavaan/man/sem.html), for
  example `missing = "fiml"`.

## Value

An object of class `esem_reliability`: a list with

- fit_indices:

  CFI, TLI, RMSEA, and SRMR.

- reliability:

  Data frame with one row per factor/score and the columns `Factor`,
  `alpha`, `rho_CF`, `D_F`, `R_SF2`, `T_F`, `FD`, and `FD2` (unrounded).

- factor_correlations:

  Factor correlation matrix.

- loadings:

  Standardized loadings, including cross-loadings (or unstandardized
  loadings if `standardized = FALSE`).

- uniquenesses:

  Residual variances in the same metric.

- target_matrix:

  The rotation target: 0 = rotated toward zero, `NA` = free.

- scores:

  The scoring rules that were evaluated.

- standardized:

  The metric that was used.

- model:

  The fitted lavaan object.

- converged:

  Logical.

## Details

**Scores.** The score for each factor is the unit-weighted sum of that
factor's designated (target) items. ESEM changes the measurement
representation, not the observed score: the scored items, weights, and
metric are the same as in
[`cfa_reliability()`](https://jiesiguo.github.io/relESEM/reference/cfa_reliability.md),
so the two sets of results can be compared score by score. With
`standardized = TRUE` (the default, and the metric used in the paper)
the score is the sum of standardized items. For other scoring rules,
call
[`score_reliability()`](https://jiesiguo.github.io/relESEM/reference/score_reliability.md)
on the `model` element of the result.

**Target rotation.** The rotation target is partially specified: the
loadings of every item on the factors it is *not* designated to are
rotated toward zero, and designated loadings are left free. This is the
criterion described in the paper. The target is passed to lavaan with
`NA` for the free elements, which gives the same solution in every
lavaan version; a 0/1 target is interpreted differently by lavaan
versions before and after 0.6-20. Items listed in `non_target_items` are
free on all factors and do not enter the rotation criterion. The matrix
that was used is returned as `target_matrix`. The factors are kept in
the order of `target_structure` (lavaan's `order.lv.by = "none"`), so
each factor label stays attached to the factor it was designated for.

**Interpretation.** `rho_CF` does not depend on the rotation. `D_F`,
`R_SF2`, `T_F`, and `FD` do: they describe the factors of this
particular target-rotated solution. Good fit does not make that
orientation uniquely correct. If other substantively defensible
orientations are plausible, report how the factor-specific quantities
change.

lavaan's rotation uses random starts, so call
[`set.seed()`](https://rdrr.io/r/base/Random.html) first if you need
results that are reproducible to the last digit.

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

[`cfa_reliability()`](https://jiesiguo.github.io/relESEM/reference/cfa_reliability.md),
[`compare_models()`](https://jiesiguo.github.io/relESEM/reference/compare_models.md),
[`score_reliability()`](https://jiesiguo.github.io/relESEM/reference/score_reliability.md).

## Examples

``` r
library(lavaan)
HS <- HolzingerSwineford1939[, paste0("x", 1:9)]
targets <- list(
  Visual  = c("x1", "x2", "x3"),
  Textual = c("x4", "x5", "x6"),
  Speed   = c("x7", "x8", "x9")
)
esem_results <- esem_reliability(HS, targets)
esem_results
#> 
#> === ESEM MODEL RESULTS ===
#> 
#> Model fit:
#>   CFI   = 0.988
#>   TLI   = 0.963
#>   RMSEA = 0.055
#>   SRMR  = 0.017
#> 
#> Scores: unit-weighted sums of standardized items:
#>   Factor alpha rho_CF   D_F R_SF2   T_F    FD   FD2
#>   Visual 0.627  0.653 0.608 0.649 0.636 0.839 0.704
#>  Textual 0.885  0.887 0.878 0.887 0.886 0.944 0.891
#>    Speed 0.690  0.727 0.701 0.726 0.720 0.860 0.740
#> 
#> rho_CF  common-factor reliability of the score (all modeled factors)
#> D_F     direct focal variance ratio (pattern-based; not a proportion)
#> R_SF2   squared score-factor association (structure-based)
#> T_F     derived from D_F and rho_CF; not score reliability
#> FD      regression factor determinacy (a factor property); FD2 = FD^2
#> D_F, R_SF2, T_F, and FD are conditional on this factor orientation.
#> 
#> Factor correlations:
#>         Visual Textual Speed
#> Visual   1.000    0.34 0.314
#> Textual  0.340    1.00 0.260
#> Speed    0.314    0.26 1.000

# Internal computational checks (Supplemental Section S6.4)
check_quantities(esem_results)
#>    Factor T_F_identity R_SF2_le_FD2 D_F_above_1
#> 1  Visual         TRUE         TRUE       FALSE
#> 2 Textual         TRUE         TRUE       FALSE
#> 3   Speed         TRUE         TRUE       FALSE
```
