# Changelog

## relESEM 1.0.0

The package was aligned with Marsh, Guo, and Olvera Astivia (2026),
“Resolving the reliability paradox: Separating score reliability,
construct representation, and factor recoverability”. This changes what
the package reports and breaks code written for the earlier version.

### What the package now reports

For an explicitly defined observed score the package reports the
quantities defined in the paper:

- `rho_CF`: model-based common-factor reliability of the score.
- `D_F`: pattern-based direct focal variance ratio.
- `R_SF2`: structure-based squared score-factor association.
- `T_F`: optional derived target-restricted comparison (not
  reliability).
- `FD`, `FD2`: regression factor determinacy and its square.
- `alpha` and `omega_CFA` as comparators.

### Breaking changes

- Output columns were renamed and redefined. `Alpha`, `Omega_CFA`,
  `Omega_Target`, `FD_CFA`, `FD_ESEM`, `H_CFA`, and `H_ESEM` no longer
  exist.
- `Omega_Target` was algebraically the paper’s `T_F`, which is not a
  reliability coefficient. It is now reported as `T_F`.
- Factor determinacy now uses the standard regression formula,
  `FD^2 = [Phi Lambda' Sigma^-1 Lambda Phi]_ff / phi_ff`. The earlier
  formula mixed standardized loadings with an unstandardized covariance
  matrix and ignored factor correlations, so earlier `FD` values were
  wrong.
- `alpha` is standardized alpha when scores are sums of standardized
  items (the default), and raw alpha with `standardized = FALSE`.
  Earlier versions always reported raw alpha.
- Hancock’s H and the all-item `omega_esem2` were removed; neither is
  part of the paper’s framework. The common-factor reliability of an
  all-item score is available from
  [`score_reliability()`](https://jiesiguo.github.io/relESEM/reference/score_reliability.md).
- `check_reliability()` was removed, together with every cut-off and
  “meaningful difference” flag. The paper proposes no cut-offs and
  argues against pass/fail use of these quantities.
  [`check_quantities()`](https://jiesiguo.github.io/relESEM/reference/check_quantities.md)
  checks the two algebraic identities from the paper instead.
- [`cfa_reliability()`](https://jiesiguo.github.io/relESEM/reference/cfa_reliability.md)
  and
  [`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md)
  return objects of class `cfa_reliability` and `esem_reliability`. The
  print methods existed before but were never used, because the results
  had no class.
- [`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md):
  items listed in `non_target_items` are now free on every factor, as
  documented. Earlier code rotated them toward zero on every factor.

### Fixes

- [`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md)
  passes a partially specified target (free designated loadings, zero
  nontarget loadings) to lavaan explicitly and keeps the factors in the
  order given. Earlier results depended on the lavaan version: a 0/1
  target is treated as fully specified before lavaan 0.6-20, and lavaan
  0.6-17 could reorder the factors after rotation.
- Missing data: the documentation claimed that full-information maximum
  likelihood was used automatically. lavaan’s default is listwise
  deletion. Pass `missing = "fiml"`; further arguments are now forwarded
  to lavaan.
- [`export_results()`](https://jiesiguo.github.io/relESEM/reference/export_results.md)
  no longer fails for want of
  [`utils::write.csv`](https://rdrr.io/r/utils/write.table.html).

### New functions

- [`score_reliability()`](https://jiesiguo.github.io/relESEM/reference/score_reliability.md):
  all quantities for any score from any single-group fitted lavaan
  model.
- [`score_quantities()`](https://jiesiguo.github.io/relESEM/reference/score_quantities.md),
  [`alpha_from_cov()`](https://jiesiguo.github.io/relESEM/reference/alpha_from_cov.md),
  [`omega_cfa()`](https://jiesiguo.github.io/relESEM/reference/omega_cfa.md):
  the reference functions of Supplemental Section S4.5, with the same
  names and arguments.
- [`pratt_allocation()`](https://jiesiguo.github.io/relESEM/reference/pratt_allocation.md),
  [`check_quantities()`](https://jiesiguo.github.io/relESEM/reference/check_quantities.md).
- [`build_population()`](https://jiesiguo.github.io/relESEM/reference/populations.md),
  [`build_panel_b()`](https://jiesiguo.github.io/relESEM/reference/populations.md),
  [`build_fixed_uniqueness()`](https://jiesiguo.github.io/relESEM/reference/populations.md),
  [`target_rotate()`](https://jiesiguo.github.io/relESEM/reference/target_rotate.md):
  the known-population designs and the multistart target rotation of
  Supplemental Sections S2 and S4.6.
- Reproduction of the paper:
  [`worked_example()`](https://jiesiguo.github.io/relESEM/reference/worked_example.md)
  (Table 2),
  [`population_results()`](https://jiesiguo.github.io/relESEM/reference/population_results.md)
  (Table 3, Tables S3 and S3A),
  [`plot_population_results()`](https://jiesiguo.github.io/relESEM/reference/plot_population_results.md)
  (Figure 1),
  [`empirical_illustration()`](https://jiesiguo.github.io/relESEM/reference/empirical_illustration.md)
  (Table 4),
  [`alpha_omega_reversal()`](https://jiesiguo.github.io/relESEM/reference/alpha_omega_reversal.md)
  (Table S6),
  [`omega_collapse()`](https://jiesiguo.github.io/relESEM/reference/omega_collapse.md)
  (Table S7).

### Documentation

- New README and two vignettes: “Getting started”
  ([`vignette("relESEM")`](https://jiesiguo.github.io/relESEM/articles/relESEM.md)),
  which takes applied researchers from their own data to a write-up,
  with a guide to which quantity to report and common mistakes; and a
  walk-through of the paper’s Holzinger-Swineford illustration
  ([`vignette("empirical-illustration")`](https://jiesiguo.github.io/relESEM/articles/empirical-illustration.md)).
- A package website built with pkgdown,
  <https://jiesiguo.github.io/relESEM/>.
- A test suite and `citation("relESEM")`.
