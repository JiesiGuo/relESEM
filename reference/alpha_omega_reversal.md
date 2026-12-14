# When alpha exceeds CFA omega (Table S6)

Reproduces the exact population illustration in Supplemental Section S7
of Marsh, Guo, and Olvera Astivia (2026). Eight standardized indicators
load .60 on \\F_1\\; the first four load .60 and the last four -.60 on
an orthogonal \\F_2\\. For the eight-item sum the nonfocal loadings
cancel, so the correctly represented quantities coincide at .911, alpha
is .781, and omega from the misspecified one-factor CFA is only .692:
\\\rho\_{CF}(S) \> \alpha \> \omega\_{CFA}\\.

The lesson is not that alpha beats omega. Coefficient orderings presume
that the score, the estimand, and the model representation are aligned.

## Usage

``` r
alpha_omega_reversal(multistart = FALSE, n_start = 100L, seed = 12345L)
```

## Arguments

- multistart:

  Logical. Also run the dispersed multistart check of the population-ML
  one-factor solution described in Supplemental Section S7.5? This takes
  a few seconds.

- n_start, seed:

  Number of starts and random seed for the multistart check.

## Value

A data frame with the columns `Quantity`, `Value`, and `Basis`. With
`multistart = TRUE` it carries an attribute `"multistart"`: a list with
the number of failed and converged starts, the range of the ML
discrepancy, its closed-form value for the block-selection solutions,
and the range of CFA omega across converged starts.

## References

Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
reliability paradox: Separating score reliability, construct
representation, and factor recoverability. *Structural Equation
Modeling: A Multidisciplinary Journal*. Manuscript conditionally
accepted for publication.

## Examples

``` r
alpha_omega_reversal()
#>    Quantity     Value                       Basis
#> 1    rho_CF 0.9113924    Correct two-factor model
#> 2       D_F 0.9113924    Correct two-factor model
#> 3     R_SF2 0.9113924    Correct two-factor model
#> 4       T_F 0.9113924    Correct two-factor model
#> 5     alpha 0.7811935       Population covariance
#> 6 omega_CFA 0.6923077 Misspecified one-factor CFA
```
