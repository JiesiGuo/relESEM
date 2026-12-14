# Internal computational checks

Verifies the two identities that every correct implementation must
satisfy (Supplemental Section S6.4): \\T_F = D_F / \[D_F + 1 -
\rho\_{CF}(S)\]\\ and \\R^2\_{SF} \le FD^2\\. It also reports whether
\\D_F\\ exceeds 1, which is admissible under suppression and signals
that \\D_F\\ must not be read as a proportion.

These are checks on the arithmetic. They are not quality thresholds: the
paper does not propose cut-offs for any of the quantities.

## Usage

``` r
check_quantities(x, tol = 1e-08)
```

## Arguments

- x:

  Output of
  [`score_quantities()`](https://jiesiguo.github.io/relESEM/reference/score_quantities.md),
  or a data frame with columns `rho_CF`, `D_F`, `R_SF2`, `T_F`, and
  `FD2` (for example the `reliability` element returned by
  [`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md),
  or the output of
  [`score_reliability()`](https://jiesiguo.github.io/relESEM/reference/score_reliability.md)).
  A result object from
  [`cfa_reliability()`](https://jiesiguo.github.io/relESEM/reference/cfa_reliability.md)
  or
  [`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md)
  is also accepted.

- tol:

  Numerical tolerance.

## Value

A data frame with logical columns `T_F_identity`, `R_SF2_le_FD2`, and
`D_F_above_1`, one row per score. A warning is issued if an identity
fails.

## Examples

``` r
Lambda <- cbind(F1 = rep(.70, 3), F2 = rep(.20, 3))
Phi <- matrix(c(1, .40, .40, 1), 2, 2)
Theta <- diag(1 - rowSums((Lambda %*% Phi) * Lambda))
check_quantities(score_quantities(Lambda, Phi, Theta, c(1, 1, 1), 1))
#>   T_F_identity R_SF2_le_FD2 D_F_above_1
#> 1         TRUE         TRUE       FALSE
```
