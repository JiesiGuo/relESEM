# Getting started: your own data, from model to write-up

This guide is for applied researchers who have questionnaire data and
want to report how good their subscale scores are. It takes you from
your data to a paragraph for your Results section. You need to know how
to fit a factor model in [lavaan](https://lavaan.ugent.be); nothing else
is assumed.

The framework is from

> Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
> reliability paradox: Separating score reliability, construct
> representation, and factor recoverability. *Structural Equation
> Modeling: A Multidisciplinary Journal*. Manuscript conditionally
> accepted for publication.

## The idea in one minute

When items load on more than one factor, a single “reliability” number
cannot answer every question about a subscale score. The package reports
a small set of quantities, each tied to one question.

| Question | Quantity | Column |
|----|----|----|
| How reliable is my score? | Model-based common-factor reliability | `rho_CF` |
| How strongly is my score associated with the factor it is meant to measure? | Structure-based squared score-factor association | `R_SF2` |
| How much of my score comes *directly* from that factor? | Pattern-based direct focal variance ratio | `D_F` |
| How well could the factor itself be recovered from all items? | Regression factor determinacy | `FD`, `FD2` |

`alpha` and `omega_CFA` are reported as familiar comparators. `T_F` is
an optional derived number that you will rarely need.

The workflow has four steps:

1.  Define the score.
2.  Fit the measurement model.
3.  Compute the quantities.
4.  Report the ones that match your claim.

## Step 1. Define the score

A score is defined by three things. Decide them before you look at any
loadings; the package never picks items for you.

- **Items.** Which items are added up.
- **Metric.** Sums of standardized items (z-scores) or sums of raw
  items.
- **Weights.** Usually 1 for every item.

Throughout this guide the example is a 12-item questionnaire with three
four-item subscales, A, B, and C, answered by 600 people. The data are
simulated so that the guide runs anywhere. **Replace `mydata` with your
own data frame and the item names with your own.**

``` r

library(relESEM)
library(lavaan)
#> This is lavaan 0.7-4
#> lavaan is FREE software! Please report any bugs.

# Stand-in for your data: 12 items, 3 subscales, a few cross-loadings
Lambda <- rbind(
  a1 = c(.75, 0, 0),   a2 = c(.70, 0, 0),
  a3 = c(.65, 0, 0),   a4 = c(.55, .30, 0),
  b1 = c(0, .80, 0),   b2 = c(0, .75, 0),
  b3 = c(0, .60, .25), b4 = c(.35, .55, 0),
  c1 = c(0, 0, .70),   c2 = c(0, 0, .70),
  c3 = c(0, 0, .60),   c4 = c(.30, 0, .50)
)
Phi <- matrix(c(1, .45, .35,  .45, 1, .30,  .35, .30, 1), 3, 3)
common <- Lambda %*% Phi %*% t(Lambda)
Sigma  <- common + diag(1 - diag(common))

set.seed(2026)
mydata <- as.data.frame(matrix(rnorm(600 * 12), 600) %*% chol(Sigma))
names(mydata) <- rownames(Lambda)
```

Now the scores. This list is the only thing you must write yourself.

``` r

scores <- list(
  A = c("a1", "a2", "a3", "a4"),
  B = c("b1", "b2", "b3", "b4"),
  C = c("c1", "c2", "c3", "c4")
)
```

Three practical points:

- **Reverse-keyed items.** Recode them first, exactly as you do when you
  compute the scale score.
- **Sum or mean?** It makes no difference. Dividing by the number of
  items changes none of the quantities.
- **Raw or standardized?** The default (`standardized = TRUE`) describes
  sums of standardized items, as in the paper. If you add up raw item
  responses and the items have clearly different variances, use
  `standardized = FALSE`. Use the same choice for every number you
  compare.

## Step 2. Fit the measurement model

### The usual case: compare CFA and ESEM

Most users want to know what happens to their scores when the strict
“each item loads on one factor” model (independent-clusters CFA) is
relaxed to an ESEM in which every item may load on every factor. Two
calls fit both.

``` r

cfa_results  <- cfa_reliability(mydata, factor_structure = scores)
esem_results <- esem_reliability(mydata, target_structure = scores)
```

Options you may need (they work in both functions):

``` r

esem_reliability(mydata, scores, missing = "fiml")      # missing data
esem_reliability(mydata, scores, estimator = "MLR")     # robust ML
esem_reliability(mydata, scores, standardized = FALSE)  # sums of raw items
```

By default lavaan drops every case with a missing value. Use
`missing = "fiml"` to keep them.

### You already have a lavaan model

Any single-group lavaan measurement model works: a CFA with a few
theory-based cross-loadings, an ESEM you wrote yourself, a bifactor
model. Fit it as usual and pass it to
[`score_reliability()`](https://jiesiguo.github.io/relESEM/reference/score_reliability.md).

``` r

my_model <- "
  A =~ a1 + a2 + a3 + a4 + b4 + c4
  B =~ b1 + b2 + b3 + b4 + a4
  C =~ c1 + c2 + c3 + c4 + b3
"
my_fit <- cfa(my_model, data = mydata, std.lv = TRUE)

score_reliability(my_fit, scores)[, 1:9]
#>   Score Focal  alpha rho_CF    D_F  R_SF2    T_F     FD    FD2
#> 1     A     A 0.7912 0.7992 0.7219 0.7917 0.7824 0.9020 0.8136
#> 2     B     B 0.8296 0.8444 0.7075 0.8275 0.8197 0.9159 0.8388
#> 3     C     C 0.7411 0.7520 0.6897 0.7426 0.7355 0.8719 0.7602
```

Each score is matched to the factor with the same name. If the names
differ, say which factor is focal, for example
`score_reliability(my_fit, list(Total = names(mydata)), focal = "A")`.

### You have results from other software

If the model was fitted in Mplus or elsewhere, type in the standardized
loadings (Λ), the factor correlations (Φ), and the residual variances
(Θ), and use
[`score_quantities()`](https://jiesiguo.github.io/relESEM/reference/score_quantities.md)
for one score at a time. Here the population values from above stand in
for the output you would copy.

``` r

w_A <- c(1, 1, 1, 1,  0, 0, 0, 0,  0, 0, 0, 0)   # score A = a1 + a2 + a3 + a4

round(score_quantities(Lambda, Phi, Theta = diag(1 - diag(common)),
                       w = w_A, focal = 1), 3)
#>              rho_CF                 D_F               R_SF2                 T_F 
#>               0.798               0.716               0.790               0.780 
#>                  FD                 FD2      total_variance uniqueness_variance 
#>               0.903               0.816               9.812               1.984
```

## Step 3. Look at the model first, then at the scores

The quantities are only as good as the model behind them. Check fit and
loadings before reading a single coefficient.

``` r

comparison <- compare_models(cfa_results, esem_results)
comparison
#> 
#> === CFA vs. ESEM: SAME SCORES, TWO MEASUREMENT MODELS ===
#> 
#> Model fit (Difference = ESEM - CFA):
#>  Index   CFA  ESEM Difference
#>    CFI 0.920 0.997      0.077
#>    TLI 0.897 0.994      0.097
#>  RMSEA 0.080 0.019     -0.061
#>   SRMR 0.062 0.014     -0.048
#> 
#> Scores: unit-weighted sums of standardized items:
#>  Factor alpha omega_CFA rho_CF   D_F R_SF2   T_F    FD   FD2
#>       A 0.791     0.789  0.799 0.702 0.792 0.778 0.902 0.814
#>       B 0.830     0.829  0.845 0.774 0.841 0.833 0.925 0.855
#>       C 0.741     0.742  0.753 0.726 0.752 0.747 0.879 0.773
#> 
#> omega_CFA is from the CFA; rho_CF, D_F, R_SF2, T_F, FD, FD2 are from the ESEM.
#> omega_CFA vs. rho_CF: two estimates of the reliability of the same score.
#> rho_CF vs. D_F or R_SF2: different questions, not a change in reliability.
```

``` r

extract_loadings(esem_results, cutoff = .15)     # blanks are below .15
#>    A       B       C       Uniqueness
#> a1 "0.719" ""      ""      "0.484"   
#> a2 "0.728" ""      ""      "0.475"   
#> a3 "0.644" ""      ""      "0.555"   
#> a4 "0.537" "0.304" ""      "0.463"   
#> b1 ""      "0.849" ""      "0.357"   
#> b2 ""      "0.790" ""      "0.425"   
#> b3 ""      "0.616" "0.204" "0.500"   
#> b4 "0.314" "0.608" ""      "0.365"   
#> c1 ""      ""      "0.751" "0.469"   
#> c2 ""      ""      "0.647" "0.580"   
#> c3 ""      ""      "0.586" "0.654"   
#> c4 "0.281" ""      "0.572" "0.516"
round(esem_results$factor_correlations, 2)
#>      A    B    C
#> A 1.00 0.49 0.34
#> B 0.49 1.00 0.40
#> C 0.34 0.40 1.00
```

Here the CFA fits poorly and the ESEM fits well. The loadings show why:
`a4`, `b3`, `b4`, and `c4` also load on a second factor. The intended
subscales are still clearly visible. The ESEM is the more defensible
model, so its columns are the ones to interpret.

If your CFA fits adequately and is substantively defensible, you can
stop at the CFA. With no cross-loadings, `omega_CFA`, `rho_CF`, `D_F`,
`R_SF2`, and `T_F` are all the same number.

The package does not judge model fit for you, and it applies no cut-offs
to fit or to any other quantity.

## Step 4. Read the score table

``` r

tab <- comparison$reliability
num <- vapply(tab, is.numeric, logical(1))
tab[num] <- round(tab[num], 3)
tab
#>   Factor alpha omega_CFA rho_CF   D_F R_SF2   T_F    FD   FD2
#> 1      A 0.791     0.789  0.799 0.702 0.792 0.778 0.902 0.814
#> 2      B 0.830     0.829  0.845 0.774 0.841 0.833 0.925 0.855
#> 3      C 0.741     0.742  0.753 0.726 0.752 0.747 0.879 0.773
```

Read it row by row, in this order. For subscale A:

1.  **Is the score reliable?** `rho_CF` = .799. About 80% of the
    variance of the A score is common-factor variance from all three
    factors together. The CFA’s `omega_CFA` is .789: a slightly
    different estimate of the *same* thing, from a model that fits
    worse.
2.  **Is it associated with factor A?** `R_SF2` = .792. The A score
    correlates .890 with factor A. This includes association that
    travels through the correlated factors B and C.
3.  **How much comes directly from factor A?** `D_F` = .702. This is
    smaller than `rho_CF`: item `a4` also draws on factor B, and factor
    A is correlated with the other two factors. It is not a loss of
    reliability.
4.  **How well is factor A itself determined?** `FD` = .902 (`FD2` =
    .814). Because `R_SF2` (.792) is below `FD2`, a factor score based
    on all 12 items would track factor A somewhat better than the
    four-item sum does.

Two checks are built in. Both must hold in any correct calculation.

``` r

check_quantities(esem_results)
#>   Factor T_F_identity R_SF2_le_FD2 D_F_above_1
#> 1      A         TRUE         TRUE       FALSE
#> 2      B         TRUE         TRUE       FALSE
#> 3      C         TRUE         TRUE       FALSE
```

## Which quantity should I report?

Match the number to the claim you make in the text. You do not need to
report all of them.

| The claim in your paper | Report | Call it |
|----|----|----|
| “The subscale score is reliable.” | `rho_CF` | model-based common-factor reliability of the score |
| “The subscale score represents its intended factor.” | `R_SF2`, next to `rho_CF` | squared score-factor association (structure-based) |
| “The score reflects its factor directly, not through cross-loadings.” | `D_F` as well | direct focal variance ratio (pattern-based) |
| “The factor is well defined”, or you use factor scores. | `FD` | regression factor determinacy |
| You want continuity with earlier studies. | `alpha`, `omega_CFA` | coefficient alpha; CFA omega |

The paper’s core recommendation for subscale scores from a
multidimensional model: **report `R_SF2` alongside `rho_CF`**, state the
scoring rule, and justify the factor orientation. Add `D_F` when the
direct contribution of the focal factor matters, and `FD` when
factor-score recovery matters.

Which model’s numbers?

- The model must be adequate and defensible first. That is a
  prerequisite, not one more coefficient.
- `omega_CFA` is a reliability estimate only if the independent-clusters
  CFA is adequate. If that model is misspecified, `omega_CFA` can be
  badly off, and can even fall below alpha (see
  [`alpha_omega_reversal()`](https://jiesiguo.github.io/relESEM/reference/alpha_omega_reversal.md)).
- Under an ESEM or any model with cross-loadings, use `rho_CF` for
  reliability.

What about `T_F`? It equals `D_F / (D_F + 1 - rho_CF)`, so it carries no
information beyond `D_F` and `rho_CF`. Leave it out unless a reader asks
for a focal-versus-uniqueness comparison, and never present it as
reliability.

## How to interpret each quantity

**`rho_CF`, common-factor reliability.** The share of score variance
that the model attributes to common factors, all of them. It answers
“how much of this score is systematic, modeled variance?” It does not
say which factor the variance comes from. It does not depend on how the
factors are rotated. It is not a test-retest coefficient: stable
item-specific variance counts as uniqueness.

**`R_SF2`, squared score-factor association.** The squared correlation
between your score and its intended factor. It lies between 0 and 1. It
counts everything that links the score to the factor, including paths
through correlated factors. A high value does not show that the score is
*specific* to that factor; the same score may correlate highly with a
neighbouring factor too.

**`D_F`, direct focal variance ratio.** The variance that reaches the
score directly through the focal factor’s loadings, divided by total
score variance. It ignores what is shared with other factors. It is not
a proportion: when factors act as suppressors it can exceed 1. Do not
read `rho_CF - D_F` as “contamination”, because that gap mixes direct
nonfocal variance with shared variance that belongs to no single factor.

**`FD`, factor determinacy.** How well the factor could be predicted
from *all* items with a regression factor score. It describes the
factor, not your summed score. `R_SF2` can never exceed `FD2`.

**`alpha`.** Coefficient alpha of the same score. It needs no factor
model and says nothing about dimensionality or about which factor the
score reflects.

**Orientation.** `D_F`, `R_SF2`, and `FD` describe the factors of the
solution you fitted. A different defensible rotation defines different
factors and gives different values; good fit does not settle which
rotation is right. `rho_CF` is unaffected. If you could defend more than
one orientation, report both sets. For example:

``` r

esem_geomin <- suppressWarnings(
  esem_reliability(mydata, scores, rotation = "geomin")
)
create_reliability_table(esem_results, esem_geomin,
                         model_names = c("Target", "Geomin"),
                         digits = 3)[, c("Model", "Factor", "rho_CF",
                                         "D_F", "R_SF2", "FD")]
#>    Model Factor rho_CF   D_F R_SF2    FD
#> 1 Target      A  0.799 0.702 0.792 0.902
#> 2 Target      B  0.845 0.774 0.841 0.925
#> 3 Target      C  0.753 0.726 0.752 0.879
#> 4 Geomin      A  0.799 0.698 0.787 0.900
#> 5 Geomin      B  0.845 0.712 0.826 0.916
#> 6 Geomin      C  0.753 0.676 0.741 0.870
```

(Without a target, check in `esem_geomin$loadings` that each factor is
the one its label says. That is what the suppressed warning is about.)

## Common mistakes

1.  **Calling `T_F` reliability.** A coefficient built only from the
    target loadings and the uniquenesses is not the reliability of the
    score. Earlier “ESEM omega” formulas of this kind are `T_F`.
2.  **Reading a smaller `D_F` as lower reliability.** “Omega dropped
    from .789 under CFA to .702 under ESEM” compares two different
    questions. The reliability comparison is `omega_CFA` against
    `rho_CF`.
3.  **Ranking the quantities.** They have different meanings. None is
    the “best” or the “most conservative” reliability.
4.  **Treating `D_F` as a percentage of variance** due to the construct.
    It leaves shared variance unallocated and can exceed 1.
5.  **Taking high `rho_CF`, `R_SF2`, or `FD` as evidence of validity**
    or construct specificity. Validity needs other evidence, such as
    theory and relations with external variables.
6.  **Using `FD` as the reliability of a summed score.** It refers to a
    regression factor score based on all items.
7.  **Letting the loadings choose the items.** Define the score first. A
    score assembled after inspecting the loadings is a different,
    sample-dependent score.
8.  **Mixing metrics.** Do not combine a raw-score alpha with
    standardized model-based quantities, or compare scores built from
    different item sets.
9.  **Ignoring model fit.** No coefficient repairs an inadequate model.
10. **Applying cut-offs.** The paper gives none, for good reason: the
    quantities answer different questions and one threshold cannot serve
    them all.
11. **Ordinal models.** With `ordered = TRUE` the quantities describe
    sums of the underlying continuous responses, not sums of the
    observed categories.

## Writing it up

State four things: the score, the model, the orientation, and the
quantities with their proper names.

**Method (adapt as needed).**

> Subscale scores were unit-weighted sums of the four standardized items
> designated for each subscale. We fitted an independent-clusters CFA
> and a three-factor ESEM with target rotation, in which loadings on
> non-designated factors were rotated toward zero (lavaan; maximum
> likelihood). For each score we report model-based common-factor
> reliability, ρ_(CF)(S), and the structure-based squared score-factor
> association, R²_(SF), together with the pattern-based direct focal
> variance ratio, D_(F), and regression factor determinacy, FD (Marsh et
> al., 2026), computed with the relESEM package (Guo et al., 2026).

**Results.** The paragraph below is filled in from the objects created
above, so the numbers match the output.

> The independent-clusters CFA did not fit well (CFI = .920, TLI = .897,
> RMSEA = .080, SRMR = .062), whereas the ESEM fit well (CFI = .997, TLI
> = .994, RMSEA = .019, SRMR = .014). All items loaded most strongly on
> their designated factor, and four items had cross-loadings above .20.
> Factor correlations ranged from .338 to .493. We therefore interpret
> the scores under the ESEM. Common-factor reliability of the subscale
> scores was ρ_(CF)(S) = .799, .845, and .753 for A, B, and C, close to
> the CFA-based omega values (.789, .829, .742). The scores were
> strongly associated with their intended factors (R²_(SF) = .792, .841,
> and .752). The direct focal variance ratios were lower (D_(F) = .702,
> .774, and .726), which shows that part of each score’s association
> with its factor is carried by cross-loadings and correlated factors
> and does not indicate lower reliability. Factor determinacy was .902,
> .925, and .879. These factor-specific quantities are conditional on
> the target-rotated orientation.

Wording to avoid: “ESEM omega”, “the reliability of the factor”,
“contamination of .07”, “acceptable (\> .70)”.

### A table for the manuscript

``` r

create_reliability_table(cfa_results, esem_results,
                         model_names = c("CFA", "ESEM"), digits = 3)
#>   Model Factor alpha rho_CF   D_F R_SF2   T_F    FD   FD2
#> 1   CFA      A 0.791  0.789 0.789 0.789 0.789 0.904 0.817
#> 2   CFA      B 0.830  0.829 0.829 0.829 0.829 0.922 0.849
#> 3   CFA      C 0.741  0.742 0.742 0.742 0.742 0.873 0.763
#> 4  ESEM      A 0.791  0.799 0.702 0.792 0.778 0.902 0.814
#> 5  ESEM      B 0.830  0.845 0.774 0.841 0.833 0.925 0.855
#> 6  ESEM      C 0.741  0.753 0.726 0.752 0.747 0.879 0.773
```

`export_results(esem_results, filename = "esem")` writes the fit
indices, the score table, the factor correlations, and the loadings to
CSV files.

## Reporting checklist

Items, metric (raw or standardized), and weights of every score.

Fit and loadings of the model the quantities are based on.

`rho_CF` and `R_SF2` for every interpreted subscale score.

`D_F` if you make a claim about direct focal contribution; `FD` if you
make a claim about the factor or use factor scores.

The rotation and why that orientation is defensible; a sensitivity check
if another orientation is plausible.

Each quantity under its own name. No cut-offs.

## Questions that come up

**My scale has one factor.** Then there are no nonfocal factors. Fit the
one-factor model and report `omega_CFA`; all the quantities coincide.

**I use a total score across subscales.** Define it as a score and say
which factor is focal, or use a bifactor model with a general factor:
`score_reliability(fit, list(Total = names(mydata)), focal = "G")`.
`rho_CF` is the reliability of the total score whatever the focal
factor.

**My items are weighted.** Give named weights:
`score_reliability(esem_results$model, list(A = c(a1 = 2, a2 = 1, a3 = 1, a4 = 1)))`.

**I have several groups or a multilevel design.** These are not
supported. Fit the model separately in each group.

**Are there standard errors or confidence intervals?** No. The package
reports point estimates. Treat small differences, especially in the
third decimal, as descriptive.

**`D_F` is larger than `rho_CF`, or above 1.** This can happen when
cross-loadings are negative or factors are negatively related. It is a
property of the quantity, not an error.
[`check_quantities()`](https://jiesiguo.github.io/relESEM/reference/check_quantities.md)
flags values above 1.

## Where next

- [`vignette("empirical-illustration")`](https://jiesiguo.github.io/relESEM/articles/empirical-illustration.md)
  walks through the paper’s Holzinger-Swineford example step by step.
- [`?score_reliability`](https://jiesiguo.github.io/relESEM/reference/score_reliability.md)
  and
  [`?score_quantities`](https://jiesiguo.github.io/relESEM/reference/score_quantities.md)
  document every argument.
- [`worked_example()`](https://jiesiguo.github.io/relESEM/reference/worked_example.md),
  [`population_results()`](https://jiesiguo.github.io/relESEM/reference/population_results.md),
  and
  [`omega_collapse()`](https://jiesiguo.github.io/relESEM/reference/omega_collapse.md)
  reproduce the paper’s demonstrations of how far the quantities can
  diverge.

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
