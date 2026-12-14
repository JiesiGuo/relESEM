# relESEM: score reliability, construct representation, and factor recoverability for CFA and ESEM

[![R-CMD-check](https://github.com/JiesiGuo/relESEM/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/JiesiGuo/relESEM/actions/workflows/R-CMD-check.yaml)
[![License:
MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://jiesiguo.github.io/relESEM/LICENSE.md)
[![R](https://img.shields.io/badge/R-%3E%3D%203.5.0-blue)](https://www.r-project.org/)

**New to the package? Start with the [Getting started
guide](https://jiesiguo.github.io/relESEM/articles/relESEM.html)** (or
[`vignette("relESEM")`](https://jiesiguo.github.io/relESEM/articles/relESEM.md)
after installation). It takes you from your own data to a Results
paragraph: how to define the score, fit the model, choose which quantity
to report, interpret it, and avoid the common mistakes. The [package
website](https://jiesiguo.github.io/relESEM/) also has the [worked
example](https://jiesiguo.github.io/relESEM/articles/empirical-illustration.html)
from the paper and the [function
reference](https://jiesiguo.github.io/relESEM/reference/index.html).

`relESEM` is the companion R package to

> Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
> reliability paradox: Separating score reliability, construct
> representation, and factor recoverability. *Structural Equation
> Modeling: A Multidisciplinary Journal*. Manuscript conditionally
> accepted for publication.

A better-fitting multidimensional model (for example ESEM instead of
CFA) can produce a smaller number labelled “reliability”. Usually the
score did not get worse: the two numbers answer different questions. The
package computes the quantities that keep those questions apart, for a
score that **you** define.

| Question | Quantity | Output column |
|----|----|----|
| How reliable is the score? | Model-based common-factor reliability, ρ_(CF)(S) | `rho_CF` |
| How well does the score represent its intended (focal) factor? | Pattern-based direct focal variance ratio, D_(F) | `D_F` |
|  | Structure-based squared score–factor association, R²_(SF) | `R_SF2` |
|  | Optional derived target-restricted comparison, T_(F) | `T_F` |
| How recoverable is the factor from all indicators? | Regression factor determinacy, FD (and FD²) | `FD`, `FD2` |

Coefficient alpha and conventional CFA omega are reported as familiar
comparators.

## Installation

``` r

# install.packages("remotes")
remotes::install_github("JiesiGuo/relESEM")

# with the vignettes (recommended)
remotes::install_github("JiesiGuo/relESEM", build_vignettes = TRUE)
vignette("relESEM")                   # Getting started: your own data
vignette("empirical-illustration")    # the paper's worked example
```

Requires R (\>= 3.5) and [lavaan](https://lavaan.ugent.be) (\>= 0.6-17).

## Quick start

Define the scores, fit both models, compare. The example uses the
Holzinger–Swineford data that ship with lavaan.

``` r

library(relESEM)
library(lavaan)

HS <- HolzingerSwineford1939[, paste0("x", 1:9)]

# 1. The scores: which items are summed for which construct
scores <- list(
  Visual  = c("x1", "x2", "x3"),
  Textual = c("x4", "x5", "x6"),
  Speed   = c("x7", "x8", "x9")
)

# 2. Two measurement models for the same scores
cfa_results  <- cfa_reliability(HS, factor_structure = scores)
esem_results <- esem_reliability(HS, target_structure = scores)

# 3. Side by side (Table 4 of the paper)
compare_models(cfa_results, esem_results)
```

    === CFA vs. ESEM: SAME SCORES, TWO MEASUREMENT MODELS ===

    Model fit (Difference = ESEM - CFA):
     Index   CFA  ESEM Difference
       CFI 0.931 0.988      0.057
       TLI 0.896 0.963      0.067
     RMSEA 0.092 0.055     -0.037
      SRMR 0.065 0.017     -0.048

    Scores: unit-weighted sums of standardized items:
      Factor alpha omega_CFA rho_CF   D_F R_SF2   T_F    FD   FD2
      Visual 0.627     0.626  0.653 0.608 0.649 0.636 0.839 0.704
     Textual 0.885     0.885  0.887 0.878 0.887 0.886 0.944 0.891
       Speed 0.690     0.691  0.727 0.701 0.726 0.720 0.860 0.740

    omega_CFA is from the CFA; rho_CF, D_F, R_SF2, T_F, FD, FD2 are from the ESEM.
    omega_CFA vs. rho_CF: two estimates of the reliability of the same score.
    rho_CF vs. D_F or R_SF2: different questions, not a change in reliability.

In words: ESEM fits better, and the reliability of the three scores is
the same or slightly higher under ESEM (`omega_CFA` vs. `rho_CF`). The
smaller `D_F` values are not a loss of reliability; they answer a
different question.

## Which function do I need?

| You have | You want | Use |
|----|----|----|
| Raw data and a list of items per construct | The CFA-versus-ESEM comparison | [`cfa_reliability()`](https://jiesiguo.github.io/relESEM/reference/cfa_reliability.md), [`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md), [`compare_models()`](https://jiesiguo.github.io/relESEM/reference/compare_models.md) |
| A fitted lavaan model (CFA, ESEM, bifactor, higher-order, …) | The quantities for any score you define, with any weights | [`score_reliability()`](https://jiesiguo.github.io/relESEM/reference/score_reliability.md) |
| Parameter matrices Λ, Φ, Θ (a population model, or estimates from Mplus or other software) | The quantities for one score and one focal factor | [`score_quantities()`](https://jiesiguo.github.io/relESEM/reference/score_quantities.md) |
| Results from several models | One stacked table, or CSV files | [`create_reliability_table()`](https://jiesiguo.github.io/relESEM/reference/create_reliability_table.md), [`export_results()`](https://jiesiguo.github.io/relESEM/reference/export_results.md), [`extract_loadings()`](https://jiesiguo.github.io/relESEM/reference/extract_loadings.md) |
| Any of the above | A check of the two identities that must always hold | [`check_quantities()`](https://jiesiguo.github.io/relESEM/reference/check_quantities.md) |
| The paper | Its tables and figure | see [Reproducing the paper](#reproducing-the-paper) |

Three things to know before you start:

- **You define the score.** A score is a set of items, a metric, and
  weights. The package never infers the score from estimated loadings.
  By default the score is the unit-weighted sum of *standardized* items,
  as in the paper; use `standardized = FALSE` for sums of raw items.
- **Missing data.** lavaan deletes incomplete cases listwise by default.
  Add `missing = "fiml"` to
  [`cfa_reliability()`](https://jiesiguo.github.io/relESEM/reference/cfa_reliability.md)
  or
  [`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md)
  for full-information maximum likelihood.
- **Ordinal items.** With `ordered = TRUE` the quantities describe sums
  of the underlying continuous responses, not sums of the observed
  categories. The package warns you.

## How to read the output

``` r

esem_results
```

    === ESEM MODEL RESULTS ===

    Model fit:
      CFI   = 0.988
      TLI   = 0.963
      RMSEA = 0.055
      SRMR  = 0.017

    Scores: unit-weighted sums of standardized items:
      Factor alpha rho_CF   D_F R_SF2   T_F    FD   FD2
      Visual 0.627  0.653 0.608 0.649 0.636 0.839 0.704
     Textual 0.885  0.887 0.878 0.887 0.886 0.944 0.891
       Speed 0.690  0.727 0.701 0.726 0.720 0.860 0.740

    Factor correlations:
            Visual Textual Speed
    Visual   1.000    0.34 0.314
    Textual  0.340    1.00 0.260
    Speed    0.314    0.26 1.000

| Column | What it tells you | What it does not tell you |
|----|----|----|
| `alpha` | Coefficient alpha of the score (standardized alpha for standardized items). | Unidimensionality, or what the score represents. |
| `omega_CFA` (CFA only) | Common-factor reliability of the score **if** the independent-clusters CFA is adequate. | Anything trustworthy if the CFA is misspecified; it can even fall below alpha. |
| `rho_CF` | Share of the score’s variance that is modeled common-factor variance, from **all** factors. Does not depend on the rotation. | That the common variance comes from the intended factor. Not a test–retest coefficient: stable item-specific variance sits in the uniqueness. |
| `D_F` | The direct focal-factor variance term relative to total score variance (pattern-based). | A share of variance “owned” by the construct. Shared focal–nonfocal covariance is left unallocated. It is not a proportion: it can exceed 1 under suppression. Depends on the factor orientation. |
| `R_SF2` | Squared correlation between the score and its focal factor, including association carried by correlated nonfocal factors (structure-based). Between 0 and 1. | Construct specificity. The same score can be highly associated with another correlated factor. |
| `T_F` | Direct focal term relative to focal term plus uniqueness. Equals `D_F / (D_F + 1 - rho_CF)`. | Score reliability, or any information beyond `D_F` and `rho_CF`. Optional. |
| `FD`, `FD2` | How well the factor can be predicted from **all** items by a regression factor score. `R_SF2 <= FD2` always. | Reliability of your summed score, or that the factor is the “right” one. |

Rules of thumb for interpretation:

- Compare `omega_CFA` with `rho_CF` to see whether the **estimate of the
  same thing** changes when the model is relaxed.
- Compare `rho_CF` with `D_F` and `R_SF2` to see **different things**
  about the same score. A smaller `D_F` is not a drop in reliability.
- Compare `R_SF2` with `FD2` to see how much a full factor score could
  gain over your summed score.
- `D_F`, `R_SF2`, `T_F`, and `FD` belong to the factors of the fitted
  solution. Good fit does not make that orientation unique. If more than
  one orientation is defensible, report how these quantities change.
- **There are no cut-offs.** The paper proposes none and argues against
  turning these quantities into pass/fail certificates.

### What to report

For subscale scores interpreted under a multidimensional model, the
paper recommends reporting `R_SF2` alongside `rho_CF`, with an explicit
scoring rule and a justified factor orientation. Add `D_F` when the
direct focal contribution matters and `FD` when factor-score recovery
matters. Treat `T_F` as derived. Model fit and the loading matrix come
first: an adequate, substantively defensible model is a prerequisite,
not another coefficient.

## A worked example

One score, four answers (Table 2 of the paper). Three standardized items
each load .70 on the focal factor and .20 on a second factor; the
factors correlate .40. The score is the sum of the three items.

``` r

Lambda <- cbind(F1 = rep(.70, 3), F2 = rep(.20, 3))
Phi    <- matrix(c(1, .40, .40, 1), 2, 2)
Theta  <- diag(1 - rowSums((Lambda %*% Phi) * Lambda))   # theta = 1 - l'Phi l

round(score_quantities(Lambda, Phi, Theta, w = c(1, 1, 1), focal = 1), 3)
#>              rho_CF                 D_F               R_SF2                 T_F
#>               0.843               0.644               0.799               0.804
#>                  FD                 FD2      total_variance uniqueness_variance
#>               0.894               0.799               6.852               1.074
```

The score variance of 6.852 splits into

| Term                                   | Variance | Ratio |
|----------------------------------------|----------|-------|
| Direct focal, a²                       | 4.410    | .644  |
| Direct nonfocal, b²                    | 0.360    | .053  |
| Shared focal–nonfocal covariance, 2abρ | 1.008    | .147  |
| Uniqueness                             | 1.074    | .157  |

so that

- `rho_CF` = (4.410 + 0.360 + 1.008) / 6.852 = **.843**: the score is
  mostly common-factor variance.
- `D_F` = 4.410 / 6.852 = **.644**: the direct focal term alone.
- `R_SF2` = (2.10 + 0.60 × .40)² / 6.852 = **.799**: the squared
  correlation with the focal factor, which is higher than `D_F` because
  the second factor is correlated with the first.
- `T_F` = 4.410 / (4.410 + 1.074) = **.804**: derived; not the
  reliability of the score.

It would be wrong to call .843 − .644 = .199 “nonfocal contamination”:
that difference mixes the direct nonfocal term with shared covariance
that belongs to neither factor.
[`worked_example()`](https://jiesiguo.github.io/relESEM/reference/worked_example.md)
returns the full table.

## Reproducing the paper

| In the paper | Function |
|----|----|
| Table 2, worked two-factor illustration | [`worked_example()`](https://jiesiguo.github.io/relESEM/reference/worked_example.md) |
| Table 3, Tables S3 and S3A, known-population results in the generating and the target orientation | [`population_results()`](https://jiesiguo.github.io/relESEM/reference/population_results.md) |
| Figure 1 | [`plot_population_results()`](https://jiesiguo.github.io/relESEM/reference/plot_population_results.md) |
| Table 4, Tables S4A–S4C and S5, Holzinger–Swineford illustration | [`empirical_illustration()`](https://jiesiguo.github.io/relESEM/reference/empirical_illustration.md), and the vignette |
| Table S6, alpha above CFA omega under misspecification | [`alpha_omega_reversal()`](https://jiesiguo.github.io/relESEM/reference/alpha_omega_reversal.md) |
| Table S7, the apparent omega collapse (.899 vs. .191) | [`omega_collapse()`](https://jiesiguo.github.io/relESEM/reference/omega_collapse.md) |
| Supplemental S4.5 and S4.6 reference code | [`score_quantities()`](https://jiesiguo.github.io/relESEM/reference/score_quantities.md), [`alpha_from_cov()`](https://jiesiguo.github.io/relESEM/reference/alpha_from_cov.md), [`omega_cfa()`](https://jiesiguo.github.io/relESEM/reference/omega_cfa.md), [`build_population()`](https://jiesiguo.github.io/relESEM/reference/populations.md), [`build_panel_b()`](https://jiesiguo.github.io/relESEM/reference/populations.md), [`build_fixed_uniqueness()`](https://jiesiguo.github.io/relESEM/reference/populations.md), [`target_rotate()`](https://jiesiguo.github.io/relESEM/reference/target_rotate.md) |

The population functions return exact population quantities; nothing is
simulated.

``` r

tab <- population_results()        # about a minute: multistart rotations
round(tab[9, c("rho_CF", "D_F", "R_SF2", "FD2",
               "rho_star", "D_F_target", "FD2_target")], 3)
#>   rho_CF   D_F R_SF2   FD2 rho_star D_F_target FD2_target
#> 9  0.970 0.534 0.883 0.932    0.860      0.970      0.973
```

This is the central result: the same covariance matrix and the same
score have a common-factor reliability of .970 in both orientations, but
a direct focal ratio of .534 in one and .970 in the other.

The step-by-step walk-through of the empirical example is in the
vignette:

``` r

vignette("empirical-illustration", package = "relESEM")
```

Small differences from the published values (about .001) are due to
rounding.

## Notes on target rotation

[`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md)
uses a partially specified target: loadings on non-designated factors
are rotated toward zero and designated loadings are free. The package
passes this target to lavaan explicitly and keeps the factors in the
order you listed them, so the results are the same in lavaan 0.6-17
through 0.6-21. (A 0/1 target matrix is interpreted differently before
and after lavaan 0.6-20.) Call
[`set.seed()`](https://rdrr.io/r/base/Random.html) first if you need the
rotation to be reproducible to the last digit.

## How to cite

If you use the package, please cite the paper:

> Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
> reliability paradox: Separating score reliability, construct
> representation, and factor recoverability. *Structural Equation
> Modeling: A Multidisciplinary Journal*. Manuscript conditionally
> accepted for publication.

``` bibtex
@article{MarshGuoOlveraAstivia2026,
  author  = {Marsh, Herbert W. and Guo, Jiesi and Olvera Astivia, Oscar L.},
  title   = {Resolving the reliability paradox: {S}eparating score reliability,
             construct representation, and factor recoverability},
  journal = {Structural Equation Modeling: A Multidisciplinary Journal},
  year    = {2026},
  note    = {Manuscript conditionally accepted for publication}
}
```

To cite the software itself as well:

> Guo, J., Marsh, H. W., & Olvera Astivia, O. L. (2026). *relESEM: Score
> reliability, construct representation, and factor recoverability for
> CFA and ESEM* (R package version 1.0.0).
> <https://github.com/JiesiGuo/relESEM>

``` bibtex
@manual{relESEM,
  author = {Guo, Jiesi and Marsh, Herbert W. and Olvera Astivia, Oscar L.},
  title  = {{relESEM}: Score reliability, construct representation, and factor
            recoverability for {CFA} and {ESEM}},
  year   = {2026},
  note   = {R package version 1.0.0},
  url    = {https://github.com/JiesiGuo/relESEM}
}
```

`citation("relESEM")` prints both references. The paper’s citation will
be updated with the volume, pages, and DOI when it is published.

## Getting help

- Website: <https://jiesiguo.github.io/relESEM/>
- Documentation:
  [`?relESEM`](https://jiesiguo.github.io/relESEM/reference/relESEM-package.md),
  [`?esem_reliability`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md),
  [`?score_reliability`](https://jiesiguo.github.io/relESEM/reference/score_reliability.md),
  [`?score_quantities`](https://jiesiguo.github.io/relESEM/reference/score_quantities.md)
- Bugs and feature requests: [GitHub
  issues](https://github.com/JiesiGuo/relESEM/issues)

## License

MIT. See [LICENSE.md](https://jiesiguo.github.io/relESEM/LICENSE.md).

## Acknowledgments

The package builds on [lavaan](https://lavaan.ugent.be) by Yves Rosseel
(2012), which fits all models.

## References

Asparouhov, T., & Muthén, B. (2009). Exploratory structural equation
modeling. *Structural Equation Modeling, 16*(3), 397–438.
<https://doi.org/10.1080/10705510903008204>

Fu, Y., Wen, Z., & Wang, Y. (2022). A comparison of reliability
estimation based on confirmatory factor analysis and exploratory
structural equation models. *Educational and Psychological Measurement,
82*(2), 205–224. <https://doi.org/10.1177/00131644211008953>

Grice, J. W. (2001). Computing and evaluating factor scores.
*Psychological Methods, 6*(4), 430–450.
<https://doi.org/10.1037/1082-989X.6.4.430>

Marsh, H. W., Morin, A. J. S., Parker, P. D., & Kaur, G. (2014).
Exploratory structural equation modeling: An integration of the best
features of exploratory and confirmatory factor analysis. *Annual Review
of Clinical Psychology, 10*, 85–110.
<https://doi.org/10.1146/annurev-clinpsy-032813-153700>

McDonald, R. P. (1999). *Test theory: A unified treatment*. Lawrence
Erlbaum Associates.

Raykov, T. (1997). Estimation of composite reliability for congeneric
measures. *Applied Psychological Measurement, 21*(2), 173–184.
<https://doi.org/10.1177/01466216970212006>

Rosseel, Y. (2012). lavaan: An R package for structural equation
modeling. *Journal of Statistical Software, 48*(2), 1–36.
<https://doi.org/10.18637/jss.v048.i02>
