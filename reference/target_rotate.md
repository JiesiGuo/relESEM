# Alternative oblique target orientation of a population model

Re-expresses a factor model in the alternative oblique target
orientation used for the right-hand columns of Table 3 and for Table
S3A. This is the routine printed in Supplemental Section S4.6. It
searches over nonsingular linear transformations \\A\\ of the factors
(\\\Lambda^\* = \Lambda A\\, \\\Phi^\* = A^{-1}\Phi A^{-T}\\),
standardizes the transformed factors, and minimizes the unweighted sum
of squared nontarget loadings, using several random starts.

The transformation preserves \\\Lambda\Phi\Lambda'\\. With \\\Theta\\
held fixed, the covariance matrix of the indicators and the
common-factor reliability of any fixed score are therefore unchanged,
while `D_F`, `R_SF2`, and `FD` can change because the focal factor is
redefined.

## Usage

``` r
target_rotate(Lambda, Phi, n_starts = 20L, seed = 26023L, target = NULL)
```

## Arguments

- Lambda:

  Loading matrix in the starting (for example generating) orientation.

- Phi:

  Factor covariance matrix in the starting orientation.

- n_starts:

  Number of starting values (the first is the identity transformation).

- seed:

  Random seed for the remaining starting values.

- target:

  Optional \\p \times m\\ matrix that designates the target loadings:
  zero (or `FALSE`) for nontarget loadings, which are minimized, and
  anything else (nonzero, `TRUE`, or `NA`) for target loadings, which
  are left free. The default reproduces the design of the paper.

## Value

A list with the rotated `Lambda` and `Phi` (factors standardized),
`target_objective` (the attained sum of squared nontarget loadings),
`convergence` (the [`optim()`](https://rdrr.io/r/stats/optim.html) code
of the best start), `n_converged`, `covariance_discrepancy` (the largest
absolute difference between the original and the reconstructed
common-factor covariance matrix), and `par`.

## Details

This is the specific criterion used for the population comparisons in
the paper. Target rotation in other software can use different
standardization, row weighting, or optimization conventions and need not
return the same coordinates. When reproducing results, record the
convergence code, the number of converged starts, the attained
objective, and the covariance-reconstruction discrepancy, all of which
are returned.

With the default `target = NULL` the function expects the design of the
paper (12 indicators, 3 factors, four designated indicators per factor
in consecutive blocks) and reproduces the published values. Supply
`target` to use the same criterion with another design.

The random-number state of the session is restored on exit, so calling
the function does not disturb later random draws.

## References

Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
reliability paradox: Separating score reliability, construct
representation, and factor recoverability. *Structural Equation
Modeling: A Multidisciplinary Journal*. Manuscript conditionally
accepted for publication.

## Examples

``` r
pop <- build_population(cross = .20, rho = .50)
w <- c(rep(1, 4), rep(0, 8))
z <- target_rotate(pop$Lambda, pop$Phi, n_starts = 5)
z$Phi[1, 2]                       # factor correlation .860, not .500
#> [1] 0.8595504
round(score_quantities(z$Lambda, z$Phi, pop$Theta, w, focal = 1), 3)
#>              rho_CF                 D_F               R_SF2                 T_F 
#>               0.970               0.970               0.970               0.970 
#>                  FD                 FD2      total_variance uniqueness_variance 
#>               0.986               0.973              14.680               0.440 
# rho_CF is still .970, but D_F = R_SF2 = .970 and FD2 = .973
```
