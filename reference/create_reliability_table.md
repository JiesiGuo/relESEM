# Stack the score-level results of several models

Combines the `reliability` tables of any number of
[`cfa_reliability()`](https://jiesiguo.github.io/relESEM/reference/cfa_reliability.md)
and
[`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md)
results into one long table with a common set of columns, for reporting
or export.

The rows are not interchangeable across models that define different
factors. `rho_CF` refers to the same fixed score in every model; `D_F`,
`R_SF2`, `T_F`, and `FD` refer to each model's own factors.

## Usage

``` r
create_reliability_table(..., model_names = NULL, digits = NULL)
```

## Arguments

- ...:

  Results objects from
  [`cfa_reliability()`](https://jiesiguo.github.io/relESEM/reference/cfa_reliability.md)
  or
  [`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md).

- model_names:

  Optional character vector of model names.

- digits:

  Number of decimal places, or `NULL` (default) for no rounding.

## Value

A data frame with the columns `Model`, `Factor`, `alpha`, `rho_CF`,
`D_F`, `R_SF2`, `T_F`, `FD`, and `FD2`.

## Examples

``` r
library(lavaan)
HS <- HolzingerSwineford1939[, paste0("x", 1:9)]
factors <- list(
  Visual  = c("x1", "x2", "x3"),
  Textual = c("x4", "x5", "x6"),
  Speed   = c("x7", "x8", "x9")
)
cfa_results <- cfa_reliability(HS, factors)
esem_results <- esem_reliability(HS, factors)
create_reliability_table(cfa_results, esem_results,
                         model_names = c("CFA", "ESEM"), digits = 3)
#>   Model  Factor alpha rho_CF   D_F R_SF2   T_F    FD   FD2
#> 1   CFA  Visual 0.627  0.626 0.626 0.626 0.626 0.849 0.722
#> 2   CFA Textual 0.885  0.885 0.885 0.885 0.885 0.942 0.888
#> 3   CFA   Speed 0.690  0.691 0.691 0.691 0.691 0.849 0.720
#> 4  ESEM  Visual 0.627  0.653 0.608 0.649 0.636 0.839 0.704
#> 5  ESEM Textual 0.885  0.887 0.878 0.887 0.886 0.944 0.891
#> 6  ESEM   Speed 0.690  0.727 0.701 0.726 0.720 0.860 0.740
```
