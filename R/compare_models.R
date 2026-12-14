#' Compare CFA and ESEM results for the same scores
#'
#' @description
#' Puts the results of [cfa_reliability()] and [esem_reliability()] side by
#' side in the layout of Table 4 of Marsh, Guo, and Olvera Astivia (2026):
#' model fit for both models (Panel A), and for each score alpha, CFA omega,
#' and the ESEM-based quantities `rho_CF`, `D_F`, `R_SF2`, `T_F`, `FD`, and
#' `FD2` (Panel B).
#'
#' @details
#' How to read the comparison:
#'
#' * `omega_CFA` and `rho_CF` are two estimates of the *same* estimand, the
#'   common-factor reliability of the same fixed score, under a restrictive
#'   and a less restrictive measurement model. A difference between them is a
#'   revised estimate, not a change in the score.
#' * `rho_CF` versus `D_F` or `R_SF2` is a comparison of *different*
#'   estimands. A smaller `D_F` is not evidence that reliability has fallen.
#' * `R_SF2` cannot exceed `FD2`: the designated-item sum cannot recover the
#'   factor better than the regression factor score based on all items.
#'
#' Better fit of the ESEM model does not by itself make its factor
#' orientation uniquely correct. The function reports the fit indices and
#' their differences but does not label differences as meaningful or not;
#' the paper proposes no cut-offs.
#'
#' Both models must have been fitted to the same items with the same scoring
#' rules and the same metric.
#'
#' @param cfa_results Results from [cfa_reliability()].
#' @param esem_results Results from [esem_reliability()].
#'
#' @return An object of class `model_comparison`: a list with
#'   \item{fit}{Data frame comparing CFI, TLI, RMSEA, and SRMR.}
#'   \item{reliability}{Data frame with one row per score and the columns
#'     `Factor`, `alpha`, `omega_CFA`, `rho_CF`, `D_F`, `R_SF2`, `T_F`, `FD`,
#'     and `FD2` (unrounded). `omega_CFA` comes from the CFA; the remaining
#'     model-based columns come from the ESEM.}
#'
#' @references
#' Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
#' reliability paradox: Separating score reliability, construct
#' representation, and factor recoverability. *Structural Equation Modeling: A
#' Multidisciplinary Journal*. Manuscript conditionally accepted for
#' publication.
#'
#' @examples
#' library(lavaan)
#' HS <- HolzingerSwineford1939[, paste0("x", 1:9)]
#' factors <- list(
#'   Visual  = c("x1", "x2", "x3"),
#'   Textual = c("x4", "x5", "x6"),
#'   Speed   = c("x7", "x8", "x9")
#' )
#' cfa_results <- cfa_reliability(HS, factors)
#' esem_results <- esem_reliability(HS, factors)
#' compare_models(cfa_results, esem_results)
#'
#' @export
compare_models <- function(cfa_results, esem_results) {

  if (!inherits(cfa_results, "cfa_reliability")) {
    stop("'cfa_results' must come from cfa_reliability()", call. = FALSE)
  }
  if (!inherits(esem_results, "esem_reliability")) {
    stop("'esem_results' must come from esem_reliability()", call. = FALSE)
  }
  if (!cfa_results$converged || !esem_results$converged) {
    stop("One or both models did not converge", call. = FALSE)
  }
  if (!identical(cfa_results$standardized, esem_results$standardized)) {
    stop("The two models use different score metrics ('standardized')",
         call. = FALSE)
  }

  cfa_rel <- cfa_results$reliability
  esem_rel <- esem_results$reliability

  common <- intersect(cfa_rel$Factor, esem_rel$Factor)
  if (!length(common)) {
    stop("The two models have no factor names in common", call. = FALSE)
  }
  same_score <- vapply(common, function(f) {
    setequal(cfa_results$scores[[f]], esem_results$scores[[f]])
  }, logical(1))
  if (!all(same_score)) {
    stop("The scored items differ between the models for: ",
         paste(common[!same_score], collapse = ", "), call. = FALSE)
  }

  fit_comparison <- data.frame(
    Index = c("CFI", "TLI", "RMSEA", "SRMR"),
    CFA = as.numeric(cfa_results$fit_indices),
    ESEM = as.numeric(esem_results$fit_indices),
    stringsAsFactors = FALSE
  )
  fit_comparison$Difference <- fit_comparison$ESEM - fit_comparison$CFA

  i_cfa <- match(common, cfa_rel$Factor)
  i_esem <- match(common, esem_rel$Factor)
  reliability <- data.frame(
    Factor = common,
    alpha = esem_rel$alpha[i_esem],
    omega_CFA = cfa_rel$omega_CFA[i_cfa],
    esem_rel[i_esem, c("rho_CF", "D_F", "R_SF2", "T_F", "FD", "FD2")],
    stringsAsFactors = FALSE
  )
  rownames(reliability) <- NULL

  structure(list(fit = fit_comparison,
                 reliability = reliability,
                 standardized = esem_results$standardized),
            class = "model_comparison")
}

#' Print method for CFA-ESEM comparisons
#'
#' @param x Object returned by [compare_models()].
#' @param digits Number of decimal places.
#' @param ... Not used.
#'
#' @return `x`, invisibly.
#' @export
print.model_comparison <- function(x, digits = 3, ...) {

  cat("\n=== CFA vs. ESEM: SAME SCORES, TWO MEASUREMENT MODELS ===\n\n")

  cat("Model fit (Difference = ESEM - CFA):\n")
  fit <- x$fit
  fit[-1] <- round(fit[-1], digits)
  print(fit, row.names = FALSE)

  cat("\n", .score_label(x$standardized), ":\n", sep = "")
  rel <- x$reliability
  num <- vapply(rel, is.numeric, logical(1))
  rel[num] <- round(rel[num], digits)
  print(rel, row.names = FALSE)

  cat("\n",
      "omega_CFA is from the CFA; rho_CF, D_F, R_SF2, T_F, FD, FD2 are from ",
      "the ESEM.\n",
      "omega_CFA vs. rho_CF: two estimates of the reliability of the same ",
      "score.\n",
      "rho_CF vs. D_F or R_SF2: different questions, not a change in ",
      "reliability.\n", sep = "")

  invisible(x)
}
