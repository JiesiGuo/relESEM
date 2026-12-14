# Empirical CFA-ESEM illustration (Table 4)

Reproduces the empirical illustration of Marsh, Guo, and Olvera Astivia
(2026) with the Holzinger-Swineford data distributed with lavaan (N =
301): a three-factor independent-clusters CFA and a three-factor
target-rotated ESEM for nine indicators of Visual (x1-x3), Textual
(x4-x6), and Speed (x7-x9) abilities. The scores are unit-weighted sums
of the three standardized designated indicators.

The package vignette walks through the same analysis step by step.

## Usage

``` r
empirical_illustration()
```

## Value

A list with the elements `cfa` (from
[`cfa_reliability()`](https://jiesiguo.github.io/relESEM/reference/cfa_reliability.md)),
`esem` (from
[`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md)),
and `comparison` (from
[`compare_models()`](https://jiesiguo.github.io/relESEM/reference/compare_models.md);
Table 4).

## Details

Small differences from the published values (about .001) are due to
rounding.

## References

Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
reliability paradox: Separating score reliability, construct
representation, and factor recoverability. *Structural Equation
Modeling: A Multidisciplinary Journal*. Manuscript conditionally
accepted for publication.

## Examples

``` r
ill <- empirical_illustration()
ill$comparison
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
