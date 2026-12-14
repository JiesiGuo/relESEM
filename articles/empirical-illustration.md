# Walk-through: the Holzinger-Swineford CFA-ESEM illustration

This vignette works through the empirical illustration in

> Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
> reliability paradox: Separating score reliability, construct
> representation, and factor recoverability. *Structural Equation
> Modeling: A Multidisciplinary Journal*. Manuscript conditionally
> accepted for publication.

It reproduces Table 4 of the paper (and Supplemental Tables S4A to S4C
and S5) and shows how to read each number.

## The question

A better-fitting multidimensional model sometimes yields a smaller
coefficient labelled “reliability”. Before concluding that measurement
got worse, ask whether reliability changed, or whether the score and the
question changed. The paper separates three questions about an
explicitly specified observed score $`S = w'X`$:

| Question | Quantity | In the output |
|----|----|----|
| How reliable is the score? | Model-based common-factor reliability, $`\rho_{CF}(S)`$ | `rho_CF` |
| How well does the score represent its intended (focal) factor? | Pattern-based direct focal variance ratio, $`D_F`$ | `D_F` |
|  | Structure-based squared score-factor association, $`R^2_{SF}`$ | `R_SF2` |
|  | Optional derived target-restricted comparison, $`T_F`$ | `T_F` |
| How recoverable is the factor from all indicators? | Regression factor determinacy, FD (and FD$`^2`$) | `FD`, `FD2` |

An adequate, substantively defensible measurement model is a
prerequisite for interpreting any of them. It is not a fourth
coefficient.

## Step 1. Define the scores

The scoring rule defines the score; the measurement model only explains
its variance. So the scores come first.

The data are the Holzinger-Swineford data distributed with lavaan (N =
301), with nine indicators of three abilities. For each ability the
score is the unit-weighted sum of its three *standardized* designated
indicators.

``` r

library(relESEM)
library(lavaan)
#> This is lavaan 0.7-4
#> lavaan is FREE software! Please report any bugs.

HS <- HolzingerSwineford1939[, paste0("x", 1:9)]

scores <- list(
  Visual  = c("x1", "x2", "x3"),
  Textual = c("x4", "x5", "x6"),
  Speed   = c("x7", "x8", "x9")
)
```

These items, weights, and metric stay fixed for everything that follows.
The two models below are two explanations of the *same three scores*.

## Step 2. The restrictive model: independent-clusters CFA

In the CFA every item loads only on its designated factor.

``` r

cfa_results <- cfa_reliability(HS, factor_structure = scores)
cfa_results
#> 
#> === CFA MODEL RESULTS ===
#> 
#> Model fit:
#>   CFI   = 0.931
#>   TLI   = 0.896
#>   RMSEA = 0.092
#>   SRMR  = 0.065
#> 
#> Scores: unit-weighted sums of standardized items:
#>   Factor alpha omega_CFA    FD   FD2
#>   Visual 0.627     0.626 0.849 0.722
#>  Textual 0.885     0.885 0.942 0.888
#>    Speed 0.690     0.691 0.849 0.720
#> 
#> No scored item loads on a nonfocal factor, so
#> omega_CFA = rho_CF = D_F = R_SF2 = T_F for every score.
#> 
#> Factor correlations:
#>         Visual Textual Speed
#> Visual   1.000   0.459 0.471
#> Textual  0.459   1.000 0.283
#> Speed    0.471   0.283 1.000
```

`omega_CFA` is conventional CFA omega. Because no scored item has a
nonfocal pathway in this model, `omega_CFA`, `rho_CF`, `D_F`, `R_SF2`,
and `T_F` are the same number for each score. That equality is a
property of the restricted model, not a finding: it holds whether or not
the model is adequate. Here the fit is mediocre (CFI = .931, RMSEA =
.092), so the restrictions deserve a second look.

## Step 3. The less restrictive model: target-rotated ESEM

ESEM lets every item load on every factor. Target rotation rotates the
loadings on non-designated factors toward zero and leaves the designated
loadings free.

``` r

esem_results <- esem_reliability(HS, target_structure = scores)
esem_results
#> 
#> === ESEM MODEL RESULTS ===
#> 
#> Model fit:
#>   CFI   = 0.988
#>   TLI   = 0.963
#>   RMSEA = 0.055
#>   SRMR  = 0.017
#> 
#> Scores: unit-weighted sums of standardized items:
#>   Factor alpha rho_CF   D_F R_SF2   T_F    FD   FD2
#>   Visual 0.627  0.653 0.608 0.649 0.636 0.839 0.704
#>  Textual 0.885  0.887 0.878 0.887 0.886 0.944 0.891
#>    Speed 0.690  0.727 0.701 0.726 0.720 0.860 0.740
#> 
#> rho_CF  common-factor reliability of the score (all modeled factors)
#> D_F     direct focal variance ratio (pattern-based; not a proportion)
#> R_SF2   squared score-factor association (structure-based)
#> T_F     derived from D_F and rho_CF; not score reliability
#> FD      regression factor determinacy (a factor property); FD2 = FD^2
#> D_F, R_SF2, T_F, and FD are conditional on this factor orientation.
#> 
#> Factor correlations:
#>         Visual Textual Speed
#> Visual   1.000    0.34 0.314
#> Textual  0.340    1.00 0.260
#> Speed    0.314    0.26 1.000
```

The standardized solution (Supplemental Table S4C):

``` r

round(cbind(esem_results$loadings,
            Uniqueness = esem_results$uniquenesses), 3)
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
```

Some cross-loadings are not small. For example, x9 loads .505 on Speed
and .309 on Visual. The intended domains are still recognizable.

The rotation target that was used (0 = rotated toward zero, `NA` =
free):

``` r

esem_results$target_matrix
#>    Visual Textual Speed
#> x1     NA       0     0
#> x2     NA       0     0
#> x3     NA       0     0
#> x4      0      NA     0
#> x5      0      NA     0
#> x6      0      NA     0
#> x7      0       0    NA
#> x8      0       0    NA
#> x9      0       0    NA
```

## Step 4. Same scores, two models (Table 4)

``` r

comparison <- compare_models(cfa_results, esem_results)
comparison
#> 
#> === CFA vs. ESEM: SAME SCORES, TWO MEASUREMENT MODELS ===
#> 
#> Model fit (Difference = ESEM - CFA):
#>  Index   CFA  ESEM Difference
#>    CFI 0.931 0.988      0.057
#>    TLI 0.896 0.963      0.067
#>  RMSEA 0.092 0.055     -0.037
#>   SRMR 0.065 0.017     -0.048
#> 
#> Scores: unit-weighted sums of standardized items:
#>   Factor alpha omega_CFA rho_CF   D_F R_SF2   T_F    FD   FD2
#>   Visual 0.627     0.626  0.653 0.608 0.649 0.636 0.839 0.704
#>  Textual 0.885     0.885  0.887 0.878 0.887 0.886 0.944 0.891
#>    Speed 0.690     0.691  0.727 0.701 0.726 0.720 0.860 0.740
#> 
#> omega_CFA is from the CFA; rho_CF, D_F, R_SF2, T_F, FD, FD2 are from the ESEM.
#> omega_CFA vs. rho_CF: two estimates of the reliability of the same score.
#> rho_CF vs. D_F or R_SF2: different questions, not a change in reliability.
```

| Scale   | alpha | omega (CFA) | rho_CF(S) |   D_F | R_SF^2 |   T_F |    FD |  FD^2 |
|:--------|------:|------------:|----------:|------:|-------:|------:|------:|------:|
| Visual  | 0.627 |       0.626 |     0.653 | 0.608 |  0.649 | 0.636 | 0.839 | 0.704 |
| Textual | 0.885 |       0.885 |     0.887 | 0.878 |  0.887 | 0.886 | 0.944 | 0.891 |
| Speed   | 0.690 |       0.691 |     0.727 | 0.701 |  0.726 | 0.720 | 0.860 | 0.740 |

Table 4, Panel B. alpha and omega (CFA) refer to the same score; the
remaining columns are ESEM-based. {.table}

Small differences from the published values (about .001) are due to
rounding.

## Step 5. Read the results

**Fit.** ESEM fits clearly better (CFI .988 vs. .931; RMSEA .055
vs. .092; SRMR .017 vs. .065). Better fit does not make the ESEM factor
orientation uniquely correct, and it says nothing yet about the scores.

**Did reliability fall? No.** `omega_CFA` and `rho_CF` are two estimates
of the same thing: the common-factor reliability of the same fixed
score. Under ESEM it is similar or slightly larger for all three scores
(Visual .626 and .653, Textual .885 and .887, Speed .691 and .727).
There is no paradox in these data. This is deliberate: the illustration
is a counterweight to the dramatic population examples, not a
manufactured decline.

**`D_F` is smaller than `rho_CF`, and that is a different question.**
For Visual, `D_F` = .608 and `rho_CF` = .653. The .653 counts all
modeled common variance in the Visual score, including what arrives
through the Textual and Speed factors. The .608 counts only the direct
Visual-factor term. The gap is not unreliability, and it is not a
precisely measured amount of “contamination”: it mixes the direct
nonfocal terms with focal-nonfocal covariance that belongs to no single
factor.

**`R_SF2` is close to `rho_CF`.** The Visual score correlates
$`\sqrt{.649} = .81`$ with the Visual factor. That total association is
larger than the direct term because the correlated nonfocal factors
carry part of it. A high `R_SF2` does not mean the score is specific to
its factor; the same score can also be strongly associated with a
correlated factor.

**Textual is the control case.** All its quantities nearly coincide
(.885, .887, .878, .887). A better-fitting multidimensional model does
not force the quantities apart.

**`FD` is about the factor, not the score.** Regression factor
determinacy is .839 for Visual (FD$`^2`$ = .704). For every score,
`R_SF2` is below `FD2` (.649 \< .704, .887 \< .891, .726 \< .740): the
three-item sum cannot recover its factor better than a regression factor
score that uses all nine items. The gap is largest for Visual. That is
not an automatic argument for factor scores, which bring model
dependence and sample specificity of their own.

**`T_F` adds nothing new.** It is $`D_F / [D_F + 1 - \rho_{CF}(S)]`$. It
is not the reliability of the score, and a large `T_F` should not be
used to play down consequential cross-loadings.

The package can verify the two identities that must always hold:

``` r

check_quantities(esem_results)
#>    Factor T_F_identity R_SF2_le_FD2 D_F_above_1
#> 1  Visual         TRUE         TRUE       FALSE
#> 2 Textual         TRUE         TRUE       FALSE
#> 3   Speed         TRUE         TRUE       FALSE
```

## Step 6. See where the numbers come from

Everything above is arithmetic on three matrices and a scoring vector.
For the Visual score:

``` r

Lambda <- esem_results$loadings              # standardized loadings
Phi    <- esem_results$factor_correlations   # factor correlations
Theta  <- diag(esem_results$uniquenesses)    # uniquenesses

w <- c(1, 1, 1, 0, 0, 0, 0, 0, 0)            # x1 + x2 + x3

c_vec <- drop(t(Lambda) %*% w)               # score-level loadings
round(c_vec, 3)
#>  Visual Textual   Speed 
#>   1.776   0.117   0.064

V_S <- drop(t(w) %*% (Lambda %*% Phi %*% t(Lambda) + Theta) %*% w)

c(rho_CF = drop(t(c_vec) %*% Phi %*% c_vec) / V_S,   # all common variance
  D_F    = c_vec[["Visual"]]^2 / V_S,                # direct focal term
  R_SF2  = (Phi %*% c_vec)[["Visual", 1]]^2 / V_S)    # squared Corr(S, F)
#> rho_CF    D_F  R_SF2 
#> 0.6525 0.6075 0.6491
```

[`score_quantities()`](https://jiesiguo.github.io/relESEM/reference/score_quantities.md)
does the same and adds `T_F` and factor determinacy. It is the reference
function printed in Supplemental Section S4.5 of the paper.

``` r

round(score_quantities(Lambda, Phi, Theta, w, focal = "Visual"), 3)
#>              rho_CF                 D_F               R_SF2                 T_F 
#>               0.653               0.608               0.649               0.636 
#>                  FD                 FD2      total_variance uniqueness_variance 
#>               0.839               0.704               5.192               1.804
```

If you already have a fitted lavaan model,
[`score_reliability()`](https://jiesiguo.github.io/relESEM/reference/score_reliability.md)
goes straight from the model to the table and accepts any scoring rule.
For instance, the sum of all nine items, read as a measure of the Visual
factor:

``` r

score_reliability(esem_results$model,
                  scores = list(All9 = paste0("x", 1:9)),
                  focal = "Visual")[, 1:9]
#>   Score  Focal  alpha rho_CF    D_F  R_SF2    T_F     FD    FD2
#> 1  All9 Visual 0.7604 0.8508 0.1315 0.4303 0.4684 0.8392 0.7042
```

Its common-factor reliability is high (.851), yet its direct Visual term
is .13. Giving both numbers the label “omega” is how the apparent
paradox arose in the first place (see
[`omega_collapse()`](https://jiesiguo.github.io/relESEM/reference/omega_collapse.md)).

## Step 7. Check how much depends on the factor orientation

`rho_CF` does not depend on the rotation. `D_F`, `R_SF2`, and `FD` do,
because a different rotation defines different factors. When more than
one orientation is substantively defensible, report the sensitivity
instead of a single value. As a demonstration, here is the same model
with geomin rotation:

``` r

esem_geomin <- suppressWarnings(
  esem_reliability(HS, target_structure = scores, rotation = "geomin")
)

both <- create_reliability_table(esem_results, esem_geomin,
                                 model_names = c("Target", "Geomin"),
                                 digits = 3)
both[order(both$Factor), ]
#>    Model  Factor alpha rho_CF   D_F R_SF2   T_F    FD   FD2
#> 3 Target   Speed 0.690  0.727 0.701 0.726 0.720 0.860 0.740
#> 6 Geomin   Speed 0.690  0.727 0.720 0.726 0.725 0.865 0.748
#> 2 Target Textual 0.885  0.887 0.878 0.887 0.886 0.944 0.891
#> 5 Geomin Textual 0.885  0.887 0.889 0.887 0.887 0.944 0.892
#> 1 Target  Visual 0.627  0.653 0.608 0.649 0.636 0.839 0.704
#> 4 Geomin  Visual 0.627  0.653 0.659 0.649 0.655 0.849 0.721
```

`rho_CF` is identical in the two solutions. The focal quantities move,
here only modestly. In the paper’s population examples the same
comparison is far more dramatic: an identical covariance matrix and
identical score reliability (.970) support direct focal ratios of .534
and .970. See
[`population_results()`](https://jiesiguo.github.io/relESEM/reference/population_results.md).

(The warning that is suppressed above reminds you that, without a
target, the factor labels are not tied to the designated items, so you
must confirm which factor is which from the loadings.)

## What to report

For observed subscale scores interpreted under a multidimensional model,
the paper recommends:

1.  State the score: items, metric (raw or standardized), and weights.
2.  Report model fit and the loadings, so that the measurement
    representation can be judged.
3.  Report `R_SF2` alongside `rho_CF`. Together they separate “how much
    of the score is modeled common variance” from “how strongly the
    score is associated with its intended factor”.
4.  Add `D_F` when the direct, pattern-based focal contribution matters,
    and `FD` when factor-score recovery matters. Treat `T_F` as derived.
5.  State the factor orientation and why it is defensible. If plausible
    orientations give different focal conclusions, report that.

And what not to do:

- Do not rank quantities that have different estimands, or read a
  smaller `D_F` as a drop in reliability.
- Do not treat high reliability, high `R_SF2`, or high `FD` as evidence
  of construct specificity.
- Do not apply cut-offs. The paper proposes none, and neither does the
  package.
- Do not read these sample estimates as exact. Differences in the third
  decimal are descriptive.

## Beyond this example

| Paper | Function |
|----|----|
| Table 2, worked two-factor illustration | [`worked_example()`](https://jiesiguo.github.io/relESEM/reference/worked_example.md) |
| Table 3, Tables S3 and S3A, known populations | [`population_results()`](https://jiesiguo.github.io/relESEM/reference/population_results.md) |
| Figure 1 | [`plot_population_results()`](https://jiesiguo.github.io/relESEM/reference/plot_population_results.md) |
| Table 4, this vignette in one call | [`empirical_illustration()`](https://jiesiguo.github.io/relESEM/reference/empirical_illustration.md) |
| Table S6, alpha above CFA omega | [`alpha_omega_reversal()`](https://jiesiguo.github.io/relESEM/reference/alpha_omega_reversal.md) |
| Table S7, the apparent omega collapse | [`omega_collapse()`](https://jiesiguo.github.io/relESEM/reference/omega_collapse.md) |

## How to cite

To cite the relESEM package:

> Guo, J., Marsh, H. W., & Olvera Astivia, O. L. (2026). *relESEM: Score
> reliability, construct representation, and factor recoverability for
> CFA and ESEM* (R package version 1.0.0).
> <https://github.com/JiesiGuo/relESEM>

Please also cite the paper that describes the methods:

> Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
> reliability paradox: Separating score reliability, construct
> representation, and factor recoverability. *Structural Equation
> Modeling: A Multidisciplinary Journal*. Manuscript conditionally
> accepted for publication.

`citation("relESEM")` prints both references.
