#' Score reliability under an independent-clusters CFA
#'
#' @description
#' Fits a confirmatory factor model in which every item loads only on its
#' designated factor, and reports, for the unit-weighted sum of each factor's
#' items: coefficient alpha, conventional CFA omega, the score-level
#' quantities of Marsh, Guo, and Olvera Astivia (2026), and regression factor
#' determinacy.
#'
#' Use it as the restrictive reference model for [esem_reliability()], or on
#' its own when independent clusters is a defensible representation.
#'
#' @details
#' The score for each factor is the unit-weighted sum of the items listed for
#' that factor. With `standardized = TRUE` (the default, and the metric used
#' in the paper) it is the sum of the standardized items; with
#' `standardized = FALSE` it is the sum of the raw items.
#'
#' In an independent-clusters CFA the scored items have no modeled nonfocal
#' pathways, so \eqn{\omega_{CFA} = \rho_{CF}(S) = D_F = R^2_{SF} = T_F} by
#' construction. All columns are returned so that the table has the same
#' layout as the one from [esem_reliability()]; the print method shows the
#' collapsed version. The equality says nothing about whether the restricted
#' model is adequate: if it is misspecified, \eqn{\omega_{CFA}} need not
#' estimate the common-factor reliability of the score at all (Supplemental
#' Section S7). Check model fit first.
#'
#' Missing data: lavaan deletes incomplete cases listwise unless told
#' otherwise. Pass `missing = "fiml"` through `...` for full-information
#' maximum likelihood.
#'
#' @param data A data frame containing the observed variables.
#' @param factor_structure A named list. Names are factor labels and values
#'   are character vectors of item names, for example
#'   `list(f1 = c("item1", "item2", "item3"), f2 = c("item4", "item5",
#'   "item6"))`. These item sets also define the scores.
#' @param std.lv Logical. Identify the model by fixing factor variances to 1?
#'   Default `TRUE`.
#' @param estimator Estimator passed to lavaan. Default `"ML"`.
#' @param standardized Logical. Evaluate sums of standardized items (`TRUE`,
#'   default) or sums of raw items (`FALSE`)?
#' @param ... Further arguments passed to [lavaan::cfa()], for example
#'   `missing = "fiml"` or `ordered = TRUE`.
#'
#' @return An object of class `cfa_reliability`: a list with
#'   \item{fit_indices}{CFI, TLI, RMSEA, and SRMR.}
#'   \item{reliability}{Data frame with one row per factor/score and the
#'     columns `Factor`, `alpha`, `omega_CFA`, `rho_CF`, `D_F`, `R_SF2`,
#'     `T_F`, `FD`, and `FD2` (unrounded).}
#'   \item{factor_correlations}{Factor correlation matrix.}
#'   \item{loadings}{Standardized loadings (or unstandardized loadings if
#'     `standardized = FALSE`).}
#'   \item{uniquenesses}{Residual variances in the same metric.}
#'   \item{scores}{The scoring rules that were evaluated.}
#'   \item{standardized}{The metric that was used.}
#'   \item{model}{The fitted lavaan object.}
#'   \item{converged}{Logical.}
#'
#' @references
#' Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
#' reliability paradox: Separating score reliability, construct
#' representation, and factor recoverability. *Structural Equation Modeling: A
#' Multidisciplinary Journal*. Manuscript conditionally accepted for
#' publication.
#'
#' @seealso [esem_reliability()], [compare_models()], [score_reliability()].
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
#' cfa_results
#'
#' @export
cfa_reliability <- function(data,
                            factor_structure,
                            std.lv = TRUE,
                            estimator = "ML",
                            standardized = TRUE,
                            ...) {

  .check_structure(factor_structure, data, "factor_structure")
  .check_items(unlist(factor_structure), data)

  # Build CFA model syntax
  model_syntax <- character()
  for (factor_name in names(factor_structure)) {
    items <- factor_structure[[factor_name]]
    model_syntax <- c(model_syntax,
                      paste0(factor_name, " =~ ",
                             paste(items, collapse = " + ")))
  }
  model_syntax <- paste(model_syntax, collapse = "\n")

  cfa_fit <- lavaan::cfa(model_syntax,
                         data = data,
                         std.lv = std.lv,
                         estimator = estimator,
                         ...)

  converged <- lavaan::lavInspect(cfa_fit, "converged")

  if (!converged) {
    warning("Model did not converge")
    return(structure(list(
      fit_indices = NULL,
      reliability = NULL,
      factor_correlations = NULL,
      loadings = NULL,
      uniquenesses = NULL,
      scores = factor_structure,
      standardized = standardized,
      model = cfa_fit,
      converged = FALSE
    ), class = "cfa_reliability"))
  }

  mats <- .lavaan_matrices(cfa_fit, standardized = standardized)
  rel <- score_reliability(cfa_fit, scores = factor_structure,
                           standardized = standardized)

  # Conventional CFA omega (Supplemental Section S1.13)
  omega <- vapply(names(factor_structure), function(f) {
    items <- factor_structure[[f]]
    omega_cfa(mats$Lambda[items, f], mats$Phi[f, f],
              mats$Theta[items, items, drop = FALSE])
  }, numeric(1))

  reliability <- data.frame(
    Factor = rel$Score,
    alpha = rel$alpha,
    omega_CFA = unname(omega),
    rel[, c("rho_CF", "D_F", "R_SF2", "T_F", "FD", "FD2")],
    stringsAsFactors = FALSE
  )

  structure(list(
    fit_indices = .fit_indices(cfa_fit),
    reliability = reliability,
    factor_correlations = stats::cov2cor(mats$Phi),
    loadings = mats$Lambda,
    uniquenesses = diag(mats$Theta),
    scores = factor_structure,
    standardized = standardized,
    model = cfa_fit,
    converged = TRUE
  ), class = "cfa_reliability")
}

#' Print method for CFA reliability results
#'
#' @param x Results object from [cfa_reliability()].
#' @param digits Number of decimal places.
#' @param ... Not used.
#'
#' @return `x`, invisibly.
#' @export
print.cfa_reliability <- function(x, digits = 3, ...) {

  if (!x$converged) {
    cat("Model did not converge\n")
    return(invisible(x))
  }

  cat("\n=== CFA MODEL RESULTS ===\n\n")
  .print_fit(x$fit_indices)

  rel <- x$reliability
  num <- vapply(rel, is.numeric, logical(1))
  score_cols <- c("omega_CFA", "rho_CF", "D_F", "R_SF2", "T_F")
  collapsed <- all(abs(as.matrix(rel[score_cols]) - rel$omega_CFA) < 1e-8)

  cat("\n", .score_label(x$standardized), ":\n", sep = "")
  shown <- rel
  shown[num] <- round(shown[num], digits)
  if (collapsed) {
    print(shown[c("Factor", "alpha", "omega_CFA", "FD", "FD2")],
          row.names = FALSE)
    cat("\nNo scored item loads on a nonfocal factor, so\n",
        "omega_CFA = rho_CF = D_F = R_SF2 = T_F for every score.\n", sep = "")
  } else {
    print(shown, row.names = FALSE)
  }

  cat("\nFactor correlations:\n")
  print(round(x$factor_correlations, digits))

  invisible(x)
}


# ---- shared print helpers ----------------------------------------------------

.print_fit <- function(fit_indices) {
  cat("Model fit:\n")
  cat(sprintf("  CFI   = %.3f\n", fit_indices["cfi"]))
  cat(sprintf("  TLI   = %.3f\n", fit_indices["tli"]))
  cat(sprintf("  RMSEA = %.3f\n", fit_indices["rmsea"]))
  cat(sprintf("  SRMR  = %.3f\n", fit_indices["srmr"]))
}

.score_label <- function(standardized) {
  if (isTRUE(standardized)) {
    "Scores: unit-weighted sums of standardized items"
  } else {
    "Scores: unit-weighted sums of raw items"
  }
}
