# Worked two-factor illustration (Table 2)

Reproduces Table 2 of Marsh, Guo, and Olvera Astivia (2026): one score,
four answers. The score is the unit-weighted sum of three standardized
indicators, each loading .70 on the focal factor and .20 on a correlated
nonfocal factor (factor correlation .40). The arguments let you vary the
illustration.

## Usage

``` r
worked_example(
  target_loading = 0.7,
  cross_loading = 0.2,
  rho = 0.4,
  n_items = 3
)
```

## Arguments

- target_loading:

  Loading of every indicator on the focal factor.

- cross_loading:

  Loading of every indicator on the nonfocal factor.

- rho:

  Factor correlation.

- n_items:

  Number of indicators in the score.

## Value

A list with

- decomposition:

  Panel A: the variance terms \\a^2\\, \\b^2\\, \\2ab\rho\\, total
  modeled common-factor variance, uniqueness, and total score variance,
  with their ratios to total score variance.

- quantities:

  Panel B: `rho_CF`, `D_F`, `R_SF2`, and `T_F`.

- pratt:

  Pratt-type allocations for the focal and nonfocal factor (Supplemental
  Section S4.2); they sum to `rho_CF`.

## References

Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
reliability paradox: Separating score reliability, construct
representation, and factor recoverability. *Structural Equation
Modeling: A Multidisciplinary Journal*. Manuscript conditionally
accepted for publication.

## Examples

``` r
ex <- worked_example()
ex$decomposition
#>                                             Term                    Expression
#> 1                   Direct focal-factor variance                           a^2
#> 2                Direct nonfocal-factor variance                           b^2
#> 3 Shared focal-nonfocal covariance (unallocated)                       2ab*rho
#> 4           Total modeled common-factor variance           a^2 + b^2 + 2ab*rho
#> 5                   Residual/uniqueness variance                       theta_S
#> 6                           Total score variance a^2 + b^2 + 2ab*rho + theta_S
#>   Variance     Ratio
#> 1    4.410 0.6436077
#> 2    0.360 0.0525394
#> 3    1.008 0.1471103
#> 4    5.778 0.8432574
#> 5    1.074 0.1567426
#> 6    6.852 1.0000000
round(ex$quantities, 3)   # .843, .644, .799, .804
#> rho_CF    D_F  R_SF2    T_F 
#>  0.843  0.644  0.799  0.804 
round(ex$pratt, 3)        # .717, .126
#>    F1    F2 
#> 0.717 0.126 
```
