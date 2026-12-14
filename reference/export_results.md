# Export results as data frames or CSV files

Collects the fit indices, the score-level quantities, the factor
correlations, and (optionally) the loadings and uniquenesses of a
[`cfa_reliability()`](https://jiesiguo.github.io/relESEM/reference/cfa_reliability.md)
or
[`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md)
result, and optionally writes each of them to a CSV file.

## Usage

``` r
export_results(results, filename = NULL, include_loadings = TRUE, digits = 3)
```

## Arguments

- results:

  Results object from
  [`cfa_reliability()`](https://jiesiguo.github.io/relESEM/reference/cfa_reliability.md)
  or
  [`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md).

- filename:

  Optional file name. If given, the files `<name>_fit.csv`,
  `<name>_reliability.csv`, `<name>_correlations.csv`, and (if
  requested) `<name>_loadings.csv` are written.

- include_loadings:

  Logical. Include the loading matrix with a `Uniqueness` column?

- digits:

  Number of decimal places.

## Value

Invisibly, a list of the exported data frames/matrices.

## Examples

``` r
library(lavaan)
HS <- HolzingerSwineford1939[, paste0("x", 1:9)]
factors <- list(
  Visual  = c("x1", "x2", "x3"),
  Textual = c("x4", "x5", "x6"),
  Speed   = c("x7", "x8", "x9")
)
esem_results <- esem_reliability(HS, factors)
out <- export_results(esem_results)
out$loadings
#>    Visual Textual  Speed Uniqueness
#> x1  0.589   0.174  0.075      0.513
#> x2  0.510   0.032 -0.084      0.749
#> x3  0.676  -0.089  0.073      0.543
#> x4  0.020   0.840  0.008      0.279
#> x5 -0.068   0.890  0.004      0.243
#> x6  0.077   0.805 -0.005      0.305
#> x7 -0.229   0.036  0.736      0.502
#> x8  0.025  -0.047  0.732      0.469
#> x9  0.309   0.017  0.505      0.543

# Write CSV files to a temporary directory
export_results(esem_results, filename = file.path(tempdir(), "esem.csv"))
#> Results exported to /tmp/RtmpjidKlM/esem_*.csv files
```
