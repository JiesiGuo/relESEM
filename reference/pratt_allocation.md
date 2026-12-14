# Pratt-type allocation of modeled common-factor variance

\\P_f = c_f (\Phi c)\_f / V_S\\ for every factor, where \\c =
\Lambda'w\\ (Supplemental Sections S1.7 and S4.2). The allocations sum
to \\\rho\_{CF}(S)\\.

This is an additive allocation obtained by imposing an attribution
convention. It does not reveal factor ownership of the shared
covariance, it can be negative under suppression, and it depends on the
factor orientation. The paper uses it as an illustration only; it is not
one of the principal quantities.

## Usage

``` r
pratt_allocation(Lambda, Phi, Theta, w)
```

## Arguments

- Lambda:

  Numeric \\p \times m\\ matrix of factor loadings (rows are indicators,
  columns are factors).

- Phi:

  Numeric \\m \times m\\ factor covariance (or correlation) matrix.

- Theta:

  Numeric \\p \times p\\ residual/uniqueness covariance matrix. It need
  not be diagonal. A vector of length \\p\\ is treated as the diagonal
  of a diagonal matrix.

- w:

  Numeric scoring vector of length \\p\\ that defines the score \\S =
  w'X\\; for a unit-weighted subscale, 1 for scored indicators and 0
  otherwise.

## Value

A numeric vector with one allocation per factor.

## Examples

``` r
Lambda <- cbind(F1 = rep(.70, 3), F2 = rep(.20, 3))
Phi <- matrix(c(1, .40, .40, 1), 2, 2)
Theta <- diag(1 - rowSums((Lambda %*% Phi) * Lambda))
p <- pratt_allocation(Lambda, Phi, Theta, w = c(1, 1, 1))
round(p, 3)       # .717 and .126
#>    F1    F2 
#> 0.717 0.126 
round(sum(p), 3)  # .843 = rho_CF
#> [1] 0.843
```
