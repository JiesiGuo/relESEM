# Package index

## Analyse your data

Define your scores, then fit the models with the package or bring a
fitted lavaan model.

- [`cfa_reliability()`](https://jiesiguo.github.io/relESEM/reference/cfa_reliability.md)
  : Score reliability under an independent-clusters CFA
- [`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md)
  : Score reliability, construct representation, and factor
  recoverability under target-rotated ESEM
- [`compare_models()`](https://jiesiguo.github.io/relESEM/reference/compare_models.md)
  : Compare CFA and ESEM results for the same scores
- [`score_reliability()`](https://jiesiguo.github.io/relESEM/reference/score_reliability.md)
  : Score-level quantities for a fitted lavaan model

## Work from parameter matrices

For population models, or estimates from Mplus and other software. These
are the reference functions of the paper’s Supplement.

- [`score_quantities()`](https://jiesiguo.github.io/relESEM/reference/score_quantities.md)
  : Score reliability, focal construct representation, and factor
  recoverability
- [`alpha_from_cov()`](https://jiesiguo.github.io/relESEM/reference/alpha_from_cov.md)
  : Coefficient alpha from a covariance matrix
- [`omega_cfa()`](https://jiesiguo.github.io/relESEM/reference/omega_cfa.md)
  : Conventional CFA omega for a target-item score
- [`pratt_allocation()`](https://jiesiguo.github.io/relESEM/reference/pratt_allocation.md)
  : Pratt-type allocation of modeled common-factor variance
- [`check_quantities()`](https://jiesiguo.github.io/relESEM/reference/check_quantities.md)
  : Internal computational checks

## Tables and export

- [`create_reliability_table()`](https://jiesiguo.github.io/relESEM/reference/create_reliability_table.md)
  : Stack the score-level results of several models
- [`extract_loadings()`](https://jiesiguo.github.io/relESEM/reference/extract_loadings.md)
  : Extract a formatted loading matrix
- [`export_results()`](https://jiesiguo.github.io/relESEM/reference/export_results.md)
  : Export results as data frames or CSV files

## Reproduce the paper

Tables 2, 3, 4, S3, S3A, S6, S7 and Figure 1.

- [`worked_example()`](https://jiesiguo.github.io/relESEM/reference/worked_example.md)
  : Worked two-factor illustration (Table 2)
- [`population_results()`](https://jiesiguo.github.io/relESEM/reference/population_results.md)
  : Known-population results (Table 3, Table S3, Table S3A)
- [`plot_population_results()`](https://jiesiguo.github.io/relESEM/reference/plot_population_results.md)
  : Figure 1: factor orientation changes focal quantities but not
  common-factor reliability
- [`empirical_illustration()`](https://jiesiguo.github.io/relESEM/reference/empirical_illustration.md)
  : Empirical CFA-ESEM illustration (Table 4)
- [`alpha_omega_reversal()`](https://jiesiguo.github.io/relESEM/reference/alpha_omega_reversal.md)
  : When alpha exceeds CFA omega (Table S6)
- [`omega_collapse()`](https://jiesiguo.github.io/relESEM/reference/omega_collapse.md)
  : Origin of the apparent omega collapse (Table S7)

## Known populations and target rotation

- [`build_population()`](https://jiesiguo.github.io/relESEM/reference/populations.md)
  [`build_panel_b()`](https://jiesiguo.github.io/relESEM/reference/populations.md)
  [`build_fixed_uniqueness()`](https://jiesiguo.github.io/relESEM/reference/populations.md)
  : Known-population specifications used in the paper
- [`target_rotate()`](https://jiesiguo.github.io/relESEM/reference/target_rotate.md)
  : Alternative oblique target orientation of a population model

## Print methods

- [`print(`*`<cfa_reliability>`*`)`](https://jiesiguo.github.io/relESEM/reference/print.cfa_reliability.md)
  : Print method for CFA reliability results
- [`print(`*`<esem_reliability>`*`)`](https://jiesiguo.github.io/relESEM/reference/print.esem_reliability.md)
  : Print method for ESEM reliability results
- [`print(`*`<model_comparison>`*`)`](https://jiesiguo.github.io/relESEM/reference/print.model_comparison.md)
  : Print method for CFA-ESEM comparisons
