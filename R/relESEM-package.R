#' relESEM: score reliability, construct representation, and factor
#' recoverability for CFA and ESEM
#'
#' @description
#' Companion package to Marsh, Guo, and Olvera Astivia (2026), *Resolving the
#' reliability paradox: Separating score reliability, construct
#' representation, and factor recoverability*.
#'
#' A better-fitting multidimensional model can appear less reliable because
#' coefficients with the same label answer different questions. The package
#' keeps three questions apart, for an explicitly specified observed score
#' \eqn{S = w'X}:
#'
#' 1. **Score reliability.** How much of the variance of the score is
#'    modeled common-factor variance? \eqn{\rho_{CF}(S)} (`rho_CF`).
#' 2. **Focal construct representation.** What does the score say about its
#'    intended factor? The pattern-based direct focal variance ratio
#'    \eqn{D_F} (`D_F`) and the structure-based squared score-factor
#'    association \eqn{R^2_{SF}} (`R_SF2`). \eqn{T_F} (`T_F`) is an optional
#'    derived comparison.
#' 3. **Factor recoverability.** How well can the factor be predicted from
#'    all indicators? Regression factor determinacy (`FD`, `FD2`).
#'
#' @section Which function do I need?:
#' * You have raw data and want the CFA-versus-ESEM comparison:
#'   [cfa_reliability()], [esem_reliability()], then [compare_models()].
#' * You already have a fitted lavaan model (CFA, ESEM, bifactor, ...):
#'   [score_reliability()].
#' * You have parameter matrices (a population model, or estimates from
#'   other software): [score_quantities()].
#' * You want to reproduce the paper: [worked_example()] (Table 2),
#'   [population_results()] (Tables 3, S3, S3A), [plot_population_results()]
#'   (Figure 1), [empirical_illustration()] (Table 4),
#'   [alpha_omega_reversal()] (Table S6), [omega_collapse()] (Table S7).
#'
#' @section No cut-offs:
#' The paper proposes no thresholds for any of these quantities and argues
#' against ranking quantities that have different estimands. The package
#' therefore does not classify values as acceptable or not.
#'
#' @references
#' Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
#' reliability paradox: Separating score reliability, construct
#' representation, and factor recoverability. *Structural Equation Modeling: A
#' Multidisciplinary Journal*. Manuscript conditionally accepted for
#' publication.
#'
#' @keywords internal
"_PACKAGE"
