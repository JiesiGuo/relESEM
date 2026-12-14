# Figure 1: factor orientation changes focal quantities but not common-factor reliability

Draws Figure 1 of Marsh, Guo, and Olvera Astivia (2026) from the exact
population results for the homogeneous \\\kappa = .10\\ and \\\kappa =
.20\\ conditions. Upper panels use the generating factor orientation;
lower panels use the oblique target-rotated, CFA-equivalent orientation
of the same covariance matrix. Within each column the score, the
covariance matrix, and the residual matrix are identical.

## Usage

``` r
plot_population_results(results = NULL, ...)
```

## Arguments

- results:

  Output of
  [`population_results()`](https://jiesiguo.github.io/relESEM/reference/population_results.md).
  Computed if `NULL`.

- ...:

  Passed to
  [`population_results()`](https://jiesiguo.github.io/relESEM/reference/population_results.md)
  when `results` is `NULL`.

## Value

`results`, invisibly. Called for its side effect of drawing a 2 x 2
figure with base graphics.

## Examples

``` r
# \donttest{
plot_population_results()

# }
```
