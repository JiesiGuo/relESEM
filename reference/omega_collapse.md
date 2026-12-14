# Origin of the apparent omega collapse (Table S7)

Reconstructs the historical contrast discussed in the introduction and
in Supplemental Section S8 of Marsh, Guo, and Olvera Astivia (2026): a
"CFA omega" of .899 against an "ESEM omega" of .191. The population has
five orthogonal factors and 25 standardized indicators in five blocks,
with target loadings of .80 and cross-loadings of .10.

The two numbers are not estimates of the same thing. The .191 is the
direct focal ratio \\D_F\\ of the sum of *all 25* indicators, the .899
comes from a separate simple-structure population, and the common-factor
reliability of the intended five-item score in the multidimensional
population is .914.

## Usage

``` r
omega_collapse()
```

## Value

A data frame with the columns `Calculation`, `Target`, and `Value`.

## References

Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
reliability paradox: Separating score reliability, construct
representation, and factor recoverability. *Structural Equation
Modeling: A Multidisciplinary Journal*. Manuscript conditionally
accepted for publication.

## Examples

``` r
omega_collapse()
#>                             Calculation
#> 1  Reference simple-structure CFA omega
#> 2  Historical 'full-pattern ESEM omega'
#> 3    All-item common-factor reliability
#> 4    Multidimensional score reliability
#> 5   Multidimensional direct focal ratio
#> 6 Optional target-restricted comparison
#> 7       Covariance-equivalent CFA omega
#>                                                               Target     Value
#> 1   Designated five-item score; separate simple-structure population 0.8988764
#> 2                                D_F of the sum of all 25 indicators 0.1914894
#> 3                             rho_CF of the sum of all 25 indicators 0.9574468
#> 4                           rho_CF of the designated five-item score 0.9139785
#> 5 D_F = R_SF2 of the designated five-item score (orthogonal factors) 0.8602151
#> 6                              T_F of the designated five-item score 0.9090909
#> 7            Same multidimensional population, designated five items 0.9139785
```
