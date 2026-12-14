# Conventional CFA omega for a target-item score

\\\omega\_{CFA}(S) = (w'\lambda_f)^2\phi\_{ff} /
\[(w'\lambda_f)^2\phi\_{ff} + w'\Theta w\]\\ (Supplemental Section
S1.13).

Under a correctly specified independent-clusters CFA this is the
common-factor reliability of the score, \\\rho\_{CF}(S)\\. The algebra
is the same as \\T_F\\, but the interpretation is not: when the scored
items also load on other factors, this expression sets those pathways
aside and is no longer the reliability of the score.

## Usage

``` r
omega_cfa(lambda_f, phi_ff, Theta, w = rep(1, length(lambda_f)))
```

## Arguments

- lambda_f:

  Loadings of the scored items on the focal factor.

- phi_ff:

  Variance of the focal factor.

- Theta:

  Residual covariance matrix of the scored items (a vector is treated as
  the diagonal of a diagonal matrix).

- w:

  Scoring weights for the scored items; unit weights by default.

## Value

A single number.

## Examples

``` r
# Simple-structure reference in Supplemental Section S8.3: five loadings
# of .80 and uniquenesses of .36 give omega = .899
omega_cfa(rep(.80, 5), 1, diag(.36, 5))
#> [1] 0.8988764
```
