# Score reliability, focal construct representation, and factor recoverability

Computes the quantities defined in Marsh, Guo, and Olvera Astivia (2026)
for one prespecified observed/composite score \\S = w'X\\ and one focal
factor \\f\\, given the parameter matrices of a common-factor model
\\\Sigma = \Lambda \Phi \Lambda' + \Theta\\. This is the reference
function printed in Supplemental Section S4.5 of the paper; the argument
names, the order of the arguments, and the names of the returned
elements are the same.

## Usage

``` r
score_quantities(Lambda, Phi, Theta, w, focal)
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

- focal:

  The focal factor: a column index of `Lambda`, or a column name if
  `Lambda` has column names.

## Value

A named numeric vector with elements `rho_CF`, `D_F`, `R_SF2`, `T_F`,
`FD`, `FD2`, `total_variance` (\\V_S\\), and `uniqueness_variance`
(\\w'\Theta w\\).

## Details

Let \\c = \Lambda' w\\ (score-level loadings), \\a_f = c_f\\, \\V_S = w'
\Sigma w\\, and \\\phi\_{ff} = Var(F_f)\\. Then

- `rho_CF`:

  Model-based common-factor reliability of the specified score,
  \\\rho\_{CF}(S) = w'\Lambda\Phi\Lambda'w / w'\Sigma w\\. All modeled
  common-factor pathways (focal and nonfocal) enter the numerator.

- `D_F`:

  Pattern-based direct focal variance ratio, \\D_F = a_f^2 \phi\_{ff} /
  V_S\\. Shared focal-nonfocal covariance is left unallocated. It is a
  ratio, not a bounded proportion: it can exceed 1 under suppression,
  and it depends on the factor orientation.

- `R_SF2`:

  Structure-based score-factor association, \\R^2\_{SF} = Corr^2(S, F_f)
  = \[(\Phi c)\_f\]^2 / (V_S \phi\_{ff})\\. Bounded between 0 and 1, but
  not evidence of construct specificity.

- `T_F`:

  Optional derived target-restricted focal comparison, \\T_F =
  a_f^2\phi\_{ff} / (a_f^2\phi\_{ff} + w'\Theta w)\\. It is not the
  reliability of the score, and it carries no information beyond `D_F`
  and `rho_CF` because \\T_F = D_F / \[D_F + 1 - \rho\_{CF}(S)\]\\.

- `FD`, `FD2`:

  Regression factor determinacy of the focal factor and its square,
  \\FD_f^2 = \[\Phi\Lambda'\Sigma^{-1}\Lambda\Phi\]\_{ff} /
  \phi\_{ff}\\. A property of the factor and the full indicator system,
  not of the score. For any linear score of the same indicators,
  \\R^2\_{SF} \le FD_f^2\\.

The scoring vector must be supplied explicitly. It is never inferred
from the loading pattern (Supplemental Section S6.1): the scoring rule
defines the score, and the measurement model explains its variance.

The formulas apply to the variables and metric represented in `Lambda`,
`Phi`, and `Theta`. With standardized loadings and correlated factors,
the uniquenesses must be \\\theta_i = 1 - \lambda_i'\Phi\lambda_i\\, not
one minus the sum of squared loadings (Supplemental Section S6.7).

## References

Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
reliability paradox: Separating score reliability, construct
representation, and factor recoverability. *Structural Equation
Modeling: A Multidisciplinary Journal*. Manuscript conditionally
accepted for publication.

## See also

[`score_reliability()`](https://jiesiguo.github.io/relESEM/reference/score_reliability.md)
to compute the same quantities from a fitted lavaan model;
[`pratt_allocation()`](https://jiesiguo.github.io/relESEM/reference/pratt_allocation.md);
[`check_quantities()`](https://jiesiguo.github.io/relESEM/reference/check_quantities.md).

## Examples

``` r
# Worked two-factor illustration (Table 2 of the paper): three
# unit-weighted standardized indicators, each loading .70 on the focal
# factor and .20 on a nonfocal factor; factor correlation .40.
Lambda <- cbind(F1 = rep(.70, 3), F2 = rep(.20, 3))
Phi <- matrix(c(1, .40, .40, 1), 2, 2)
Theta <- diag(1 - rowSums((Lambda %*% Phi) * Lambda))
round(score_quantities(Lambda, Phi, Theta, w = c(1, 1, 1), focal = 1), 3)
#>              rho_CF                 D_F               R_SF2                 T_F 
#>               0.843               0.644               0.799               0.804 
#>                  FD                 FD2      total_variance uniqueness_variance 
#>               0.894               0.799               6.852               1.074 
# rho_CF = .843, D_F = .644, R_SF2 = .799, T_F = .804
```
