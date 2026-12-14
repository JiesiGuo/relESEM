# Known-population results (Table 3, Table S3, Table S3A)

Reproduces the exact population quantities of Marsh, Guo, and Olvera
Astivia (2026) for the fixed four-item score of factor 1 in all twelve
conditions: the nine homogeneous cross-loading by factor-correlation
conditions (Panel A), the heterogeneous and mixed-sign conditions (Panel
B), and the fixed-uniqueness condition (Panel C).

For each condition the function returns the common-factor reliability of
the score, the factor-specific quantities in the generating orientation,
and the same quantities in the alternative oblique target orientation
obtained with
[`target_rotate()`](https://jiesiguo.github.io/relESEM/reference/target_rotate.md).
`rho_CF` is identical in both orientations; `D_F`, `R_SF2`, and `FD2`
are not.

## Usage

``` r
population_results(n_starts = 20L, seed = 26023L, omega_CFA = TRUE)
```

## Arguments

- n_starts, seed:

  Passed to
  [`target_rotate()`](https://jiesiguo.github.io/relESEM/reference/target_rotate.md).
  The defaults are the values used in the paper.

- omega_CFA:

  Logical. Compute the `omega_CFA` column? This fits twelve small models
  with lavaan.

## Value

A data frame with one row per condition and the columns `Panel`,
`Condition`, `kappa`, `rho`, `alpha`, `omega_CFA`, `rho_CF`, `D_F`,
`R_SF2`, `T_F`, `FD`, `FD2` (generating orientation), `rho_star`,
`D_F_target`, `R_SF2_target`, `FD2_target` (target orientation), and the
rotation diagnostics `target_objective`, `n_converged`, and
`covariance_discrepancy`. Values are not rounded.

## Details

`alpha` is coefficient alpha of the four-item score. `omega_CFA` is
conventional CFA omega for that score from an independent-clusters CFA
fitted to the population covariance matrix (the pseudo-true parameters
of the restricted model). In the homogeneous and fixed-uniqueness
conditions the restricted model reproduces the covariance matrix
exactly, so `alpha = omega_CFA = rho_CF`.

All values are exact population quantities; there is no sampling error.
The function takes a few seconds because of the multistart rotations.

## References

Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
reliability paradox: Separating score reliability, construct
representation, and factor recoverability. *Structural Equation
Modeling: A Multidisciplinary Journal*. Manuscript conditionally
accepted for publication.

## See also

[`plot_population_results()`](https://jiesiguo.github.io/relESEM/reference/plot_population_results.md)
for Figure 1.

## Examples

``` r
# \donttest{
tab <- population_results()
#> lavaan NOTE:  
#>    The sample_cov argument appears to be a correlation matrix (all variances 
#>    are 1), but the correlation= argument was not specified. If the intention 
#>    is to analyze a correlation matrix, use correlation = TRUE. To analyze it 
#>    as a covariance matrix (and to remove this note), set correlation = FALSE 
#>    explicitly.
#> lavaan NOTE:  
#>    The sample_cov argument appears to be a correlation matrix (all variances 
#>    are 1), but the correlation= argument was not specified. If the intention 
#>    is to analyze a correlation matrix, use correlation = TRUE. To analyze it 
#>    as a covariance matrix (and to remove this note), set correlation = FALSE 
#>    explicitly.
#> lavaan NOTE:  
#>    The sample_cov argument appears to be a correlation matrix (all variances 
#>    are 1), but the correlation= argument was not specified. If the intention 
#>    is to analyze a correlation matrix, use correlation = TRUE. To analyze it 
#>    as a covariance matrix (and to remove this note), set correlation = FALSE 
#>    explicitly.
#> lavaan NOTE:  
#>    The sample_cov argument appears to be a correlation matrix (all variances 
#>    are 1), but the correlation= argument was not specified. If the intention 
#>    is to analyze a correlation matrix, use correlation = TRUE. To analyze it 
#>    as a covariance matrix (and to remove this note), set correlation = FALSE 
#>    explicitly.
#> lavaan NOTE:  
#>    The sample_cov argument appears to be a correlation matrix (all variances 
#>    are 1), but the correlation= argument was not specified. If the intention 
#>    is to analyze a correlation matrix, use correlation = TRUE. To analyze it 
#>    as a covariance matrix (and to remove this note), set correlation = FALSE 
#>    explicitly.
#> lavaan NOTE:  
#>    The sample_cov argument appears to be a correlation matrix (all variances 
#>    are 1), but the correlation= argument was not specified. If the intention 
#>    is to analyze a correlation matrix, use correlation = TRUE. To analyze it 
#>    as a covariance matrix (and to remove this note), set correlation = FALSE 
#>    explicitly.
#> lavaan NOTE:  
#>    The sample_cov argument appears to be a correlation matrix (all variances 
#>    are 1), but the correlation= argument was not specified. If the intention 
#>    is to analyze a correlation matrix, use correlation = TRUE. To analyze it 
#>    as a covariance matrix (and to remove this note), set correlation = FALSE 
#>    explicitly.
#> lavaan NOTE:  
#>    The sample_cov argument appears to be a correlation matrix (all variances 
#>    are 1), but the correlation= argument was not specified. If the intention 
#>    is to analyze a correlation matrix, use correlation = TRUE. To analyze it 
#>    as a covariance matrix (and to remove this note), set correlation = FALSE 
#>    explicitly.
#> lavaan NOTE:  
#>    The sample_cov argument appears to be a correlation matrix (all variances 
#>    are 1), but the correlation= argument was not specified. If the intention 
#>    is to analyze a correlation matrix, use correlation = TRUE. To analyze it 
#>    as a covariance matrix (and to remove this note), set correlation = FALSE 
#>    explicitly.
#> lavaan NOTE:  
#>    The sample_cov argument appears to be a correlation matrix (all variances 
#>    are 1), but the correlation= argument was not specified. If the intention 
#>    is to analyze a correlation matrix, use correlation = TRUE. To analyze it 
#>    as a covariance matrix (and to remove this note), set correlation = FALSE 
#>    explicitly.
#> lavaan NOTE:  
#>    The sample_cov argument appears to be a correlation matrix (all variances 
#>    are 1), but the correlation= argument was not specified. If the intention 
#>    is to analyze a correlation matrix, use correlation = TRUE. To analyze it 
#>    as a covariance matrix (and to remove this note), set correlation = FALSE 
#>    explicitly.
# Table 3
print(cbind(tab[2], round(tab[c("rho_CF", "D_F", "R_SF2", "FD2",
                              "rho_star", "D_F_target", "R_SF2_target",
                              "FD2_target")], 3)), row.names = FALSE)
#>                       Condition rho_CF   D_F R_SF2   FD2 rho_star D_F_target
#>        kappa = 0.00, rho = 0.00  0.794 0.794 0.794 0.794    0.000      0.794
#>        kappa = 0.00, rho = 0.30  0.794 0.794 0.794 0.799    0.300      0.794
#>        kappa = 0.00, rho = 0.50  0.794 0.794 0.794 0.809    0.500      0.794
#>        kappa = 0.10, rho = 0.00  0.806 0.775 0.775 0.787    0.294      0.806
#>        kappa = 0.10, rho = 0.30  0.857 0.700 0.825 0.829    0.580      0.857
#>        kappa = 0.10, rho = 0.50  0.886 0.658 0.859 0.860    0.727      0.886
#>        kappa = 0.20, rho = 0.00  0.841 0.723 0.723 0.772    0.561      0.841
#>        kappa = 0.20, rho = 0.30  0.928 0.596 0.819 0.866    0.770      0.928
#>        kappa = 0.20, rho = 0.50  0.970 0.534 0.883 0.932    0.860      0.970
#>          Heterogeneous positive  0.865 0.706 0.832 0.853    0.467      0.771
#>         Mixed-sign compensating  0.805 0.805 0.805 0.823    0.172      0.768
#>  Fixed uniqueness (theta = .43)  0.892 0.491 0.812 0.818    0.860      0.892
#>  R_SF2_target FD2_target
#>         0.794      0.794
#>         0.794      0.799
#>         0.794      0.809
#>         0.806      0.811
#>         0.857      0.869
#>         0.886      0.901
#>         0.841      0.854
#>         0.928      0.936
#>         0.970      0.973
#>         0.859      0.873
#>         0.799      0.814
#>         0.892      0.918
# }
```
