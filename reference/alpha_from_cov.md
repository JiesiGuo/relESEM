# Coefficient alpha from a covariance matrix

Coefficient alpha for the unit-weighted sum of \\k\\ items, \\\alpha =
\[k/(k-1)\]\\1 - tr(\Sigma_S) / 1'\Sigma_S 1\\\\ (Supplemental Section
S1.13). Supplying a correlation matrix gives standardized alpha, which
is the version reported in Table 4 of the paper because the scores there
are sums of standardized indicators.

## Usage

``` r
alpha_from_cov(Sigma_score)
```

## Arguments

- Sigma_score:

  Covariance (or correlation) matrix of the scored items only.

## Value

A single number.

## Examples

``` r
R <- matrix(.5, 4, 4); diag(R) <- 1
alpha_from_cov(R)
#> [1] 0.8
```
