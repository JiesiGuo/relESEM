# Compare CFA and ESEM results for the same scores

Puts the results of
[`cfa_reliability()`](https://jiesiguo.github.io/relESEM/reference/cfa_reliability.md)
and
[`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md)
side by side in the layout of Table 4 of Marsh, Guo, and Olvera Astivia
(2026): model fit for both models (Panel A), and for each score alpha,
CFA omega, and the ESEM-based quantities `rho_CF`, `D_F`, `R_SF2`,
`T_F`, `FD`, and `FD2` (Panel B).

## Usage

``` r
compare_models(cfa_results, esem_results)
```

## Arguments

- cfa_results:

  Results from
  [`cfa_reliability()`](https://jiesiguo.github.io/relESEM/reference/cfa_reliability.md).

- esem_results:

  Results from
  [`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md).

## Value

An object of class `model_comparison`: a list with

- fit:

  Data frame comparing CFI, TLI, RMSEA, and SRMR.

- reliability:

  Data frame with one row per score and the columns `Factor`, `alpha`,
  `omega_CFA`, `rho_CF`, `D_F`, `R_SF2`, `T_F`, `FD`, and `FD2`
  (unrounded). `omega_CFA` comes from the CFA; the remaining model-based
  columns come from the ESEM.

## Details

How to read the comparison:

- `omega_CFA` and `rho_CF` are two estimates of the *same* estimand, the
  common-factor reliability of the same fixed score, under a restrictive
  and a less restrictive measurement model. A difference between them is
  a revised estimate, not a change in the score.

- `rho_CF` versus `D_F` or `R_SF2` is a comparison of *different*
  estimands. A smaller `D_F` is not evidence that reliability has
  fallen.

- `R_SF2` cannot exceed `FD2`: the designated-item sum cannot recover
  the factor better than the regression factor score based on all items.

Better fit of the ESEM model does not by itself make its factor
orientation uniquely correct. The function reports the fit indices and
their differences but does not label differences as meaningful or not;
the paper proposes no cut-offs.

Both models must have been fitted to the same items with the same
scoring rules and the same metric.

## References

Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
reliability paradox: Separating score reliability, construct
representation, and factor recoverability. *Structural Equation
Modeling: A Multidisciplinary Journal*. Manuscript conditionally
accepted for publication.

## Examples

``` r
library(lavaan)
HS <- HolzingerSwineford1939[, paste0("x", 1:9)]
factors <- list(
  Visual  = c("x1", "x2", "x3"),
  Textual = c("x4", "x5", "x6"),
  Speed   = c("x7", "x8", "x9")
)
cfa_results <- cfa_reliability(HS, factors)
esem_results <- esem_reliability(HS, factors)
compare_models(cfa_results, esem_results)
#> 
#> === CFA vs. ESEM: SAME SCORES, TWO MEASUREMENT MODELS ===
#> 
#> Model fit (Difference = ESEM - CFA):
#>  Index   CFA  ESEM Difference
#>    CFI 0.931 0.988      0.057
#>    TLI 0.896 0.963      0.067
#>  RMSEA 0.092 0.055     -0.037
#>   SRMR 0.065 0.017     -0.048
#> 
#> Scores: unit-weighted sums of standardized items:
#>   Factor alpha omega_CFA rho_CF   D_F R_SF2   T_F    FD   FD2
#>   Visual 0.627     0.626  0.653 0.608 0.649 0.636 0.839 0.704
#>  Textual 0.885     0.885  0.887 0.878 0.887 0.886 0.944 0.891
#>    Speed 0.690     0.691  0.727 0.701 0.726 0.720 0.860 0.740
#> 
#> omega_CFA is from the CFA; rho_CF, D_F, R_SF2, T_F, FD, FD2 are from the ESEM.
#> omega_CFA vs. rho_CF: two estimates of the reliability of the same score.
#> rho_CF vs. D_F or R_SF2: different questions, not a change in reliability.
```
