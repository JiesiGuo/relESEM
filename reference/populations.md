# Known-population specifications used in the paper

Builders for the exact population models behind Table 3 and Figure 1 of
Marsh, Guo, and Olvera Astivia (2026). These are the reference functions
printed in Supplemental Section S4.5. Every population has three
standardized factors and 12 indicators, four designated indicators per
factor, target loadings of .70, and uncorrelated residuals.

- `build_population()` gives the homogeneous conditions of Panel A:
  every nontarget loading equals `cross` (\\\kappa\\) and every factor
  correlation equals `rho` (\\\rho\\). The paper crosses \\\kappa \in
  \\0, .10, .20\\\\ with \\\rho \in \\0, .30, .50\\\\. Uniquenesses are
  \\\theta_i = 1 - \lambda_i'\Phi\lambda_i\\, so every indicator has
  unit variance.

- `build_panel_b()` gives the two Panel B conditions, which have no
  exact independent-clusters equivalent. All factor correlations are
  .30. In the `"heterogeneous"` condition the nontarget loading pairs
  within each block are (.30, 0), (0, .30), (.10, 0), (0, .10); in the
  `"mixed"` (mixed-sign compensating) condition they are (.20, -.20),
  (-.20, .20), (.10, -.10), (-.10, .10).

- `build_fixed_uniqueness()` gives the Panel C sensitivity condition:
  \\\kappa = .20\\, \\\rho = .50\\, and every uniqueness fixed at .43,
  so the indicators are no longer standardized.

These are exact population quantities. Nothing is simulated and there is
no sampling error.

## Usage

``` r
build_population(cross, rho)

build_panel_b(type = c("heterogeneous", "mixed"))

build_fixed_uniqueness(cross = 0.2, rho = 0.5, theta = 0.43)
```

## Arguments

- cross:

  Nontarget (cross-) loading \\\kappa\\.

- rho:

  Factor correlation \\\rho\\.

- type:

  `"heterogeneous"` or `"mixed"`.

- theta:

  Fixed uniqueness of every indicator.

## Value

A list with the matrices `Lambda` (12 x 3), `Phi` (3 x 3), `Theta` (12 x
12), and the implied covariance matrix `Sigma`.

## References

Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
reliability paradox: Separating score reliability, construct
representation, and factor recoverability. *Structural Equation
Modeling: A Multidisciplinary Journal*. Manuscript conditionally
accepted for publication.

## See also

[`population_results()`](https://jiesiguo.github.io/relESEM/reference/population_results.md)
for the full table,
[`target_rotate()`](https://jiesiguo.github.io/relESEM/reference/target_rotate.md)
for the alternative orientation.

## Examples

``` r
# Central condition of the paper: kappa = .20, rho = .50
pop <- build_population(cross = .20, rho = .50)
w <- c(rep(1, 4), rep(0, 8))   # the four designated indicators of factor 1
round(score_quantities(pop$Lambda, pop$Phi, pop$Theta, w, focal = 1), 3)
#>              rho_CF                 D_F               R_SF2                 T_F 
#>               0.970               0.534               0.883               0.947 
#>                  FD                 FD2      total_variance uniqueness_variance 
#>               0.966               0.932              14.680               0.440 
# rho_CF = .970, D_F = .534, R_SF2 = .883, FD2 = .932
```
