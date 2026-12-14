# Extract a formatted loading matrix

Returns the loading matrix of a
[`cfa_reliability()`](https://jiesiguo.github.io/relESEM/reference/cfa_reliability.md)
or
[`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md)
result, rounded, with loadings smaller in absolute value than `cutoff`
blanked out for readability. The uniquenesses are appended as a last
column.

The cut-off is a display choice only. Small cross-loadings still enter
every score-level quantity, and their combined contribution to a score
can be substantial.

## Usage

``` r
extract_loadings(results, cutoff = 0.1, digits = 3)
```

## Arguments

- results:

  Results object from
  [`cfa_reliability()`](https://jiesiguo.github.io/relESEM/reference/cfa_reliability.md)
  or
  [`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md).

- cutoff:

  Minimum absolute loading to display (default 0.1). Use 0 to show
  everything.

- digits:

  Number of decimal places (default 3).

## Value

A character matrix.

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
noquote(extract_loadings(esem_results, cutoff = 0.1))
#>    Visual Textual Speed Uniqueness
#> x1 0.589  0.174         0.513     
#> x2 0.510                0.749     
#> x3 0.676                0.543     
#> x4        0.840         0.279     
#> x5        0.890         0.243     
#> x6        0.805         0.305     
#> x7 -0.229         0.736 0.502     
#> x8                0.732 0.469     
#> x9 0.309          0.505 0.543     
```
