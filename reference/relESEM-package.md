# relESEM: score reliability, construct representation, and factor recoverability for CFA and ESEM

Companion package to Marsh, Guo, and Olvera Astivia (2026), *Resolving
the reliability paradox: Separating score reliability, construct
representation, and factor recoverability*.

A better-fitting multidimensional model can appear less reliable because
coefficients with the same label answer different questions. The package
keeps three questions apart, for an explicitly specified observed score
\\S = w'X\\:

1.  **Score reliability.** How much of the variance of the score is
    modeled common-factor variance? \\\rho\_{CF}(S)\\ (`rho_CF`).

2.  **Focal construct representation.** What does the score say about
    its intended factor? The pattern-based direct focal variance ratio
    \\D_F\\ (`D_F`) and the structure-based squared score-factor
    association \\R^2\_{SF}\\ (`R_SF2`). \\T_F\\ (`T_F`) is an optional
    derived comparison.

3.  **Factor recoverability.** How well can the factor be predicted from
    all indicators? Regression factor determinacy (`FD`, `FD2`).

## Which function do I need?

- You have raw data and want the CFA-versus-ESEM comparison:
  [`cfa_reliability()`](https://jiesiguo.github.io/relESEM/reference/cfa_reliability.md),
  [`esem_reliability()`](https://jiesiguo.github.io/relESEM/reference/esem_reliability.md),
  then
  [`compare_models()`](https://jiesiguo.github.io/relESEM/reference/compare_models.md).

- You already have a fitted lavaan model (CFA, ESEM, bifactor, ...):
  [`score_reliability()`](https://jiesiguo.github.io/relESEM/reference/score_reliability.md).

- You have parameter matrices (a population model, or estimates from
  other software):
  [`score_quantities()`](https://jiesiguo.github.io/relESEM/reference/score_quantities.md).

- You want to reproduce the paper:
  [`worked_example()`](https://jiesiguo.github.io/relESEM/reference/worked_example.md)
  (Table 2),
  [`population_results()`](https://jiesiguo.github.io/relESEM/reference/population_results.md)
  (Tables 3, S3, S3A),
  [`plot_population_results()`](https://jiesiguo.github.io/relESEM/reference/plot_population_results.md)
  (Figure 1),
  [`empirical_illustration()`](https://jiesiguo.github.io/relESEM/reference/empirical_illustration.md)
  (Table 4),
  [`alpha_omega_reversal()`](https://jiesiguo.github.io/relESEM/reference/alpha_omega_reversal.md)
  (Table S6),
  [`omega_collapse()`](https://jiesiguo.github.io/relESEM/reference/omega_collapse.md)
  (Table S7).

## No cut-offs

The paper proposes no thresholds for any of these quantities and argues
against ranking quantities that have different estimands. The package
therefore does not classify values as acceptable or not.

## References

Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
reliability paradox: Separating score reliability, construct
representation, and factor recoverability. *Structural Equation
Modeling: A Multidisciplinary Journal*. Manuscript conditionally
accepted for publication.

## See also

Useful links:

- <https://jiesiguo.github.io/relESEM/>

- <https://github.com/JiesiGuo/relESEM>

- Report bugs at <https://github.com/JiesiGuo/relESEM/issues>

## Author

**Maintainer**: Jiesi Guo <jiesi.guo@acu.edu.au>
([ORCID](https://orcid.org/0000-0003-2102-803X))

Authors:

- Herbert W. Marsh ([ORCID](https://orcid.org/0000-0002-1078-9717))

- Oscar L. Olvera Astivia
  ([ORCID](https://orcid.org/0000-0002-5744-2403))
