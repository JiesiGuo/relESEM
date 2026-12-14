#' Score reliability, construct representation, and factor recoverability
#' under target-rotated ESEM
#'
#' @description
#' Fits an exploratory structural equation model (ESEM) with oblique target
#' rotation, in which every item may load on every factor, and reports for
#' the unit-weighted sum of each factor's designated items the quantities of
#' Marsh, Guo, and Olvera Astivia (2026):
#'
#' * `rho_CF`: model-based common-factor reliability of the score;
#' * `D_F`: pattern-based direct focal variance ratio;
#' * `R_SF2`: structure-based squared score-factor association;
#' * `T_F`: optional derived target-restricted focal comparison;
#' * `FD`, `FD2`: regression factor determinacy and its square;
#'
#' together with coefficient alpha for the same score and model fit.
#'
#' @details
#' **Scores.** The score for each factor is the unit-weighted sum of that
#' factor's designated (target) items. ESEM changes the measurement
#' representation, not the observed score: the scored items, weights, and
#' metric are the same as in [cfa_reliability()], so the two sets of results
#' can be compared score by score. With `standardized = TRUE` (the default,
#' and the metric used in the paper) the score is the sum of standardized
#' items. For other scoring rules, call [score_reliability()] on the `model`
#' element of the result.
#'
#' **Target rotation.** The rotation target is partially specified: the
#' loadings of every item on the factors it is *not* designated to are
#' rotated toward zero, and designated loadings are left free. This is the
#' criterion described in the paper. The target is passed to lavaan with `NA`
#' for the free elements, which gives the same solution in every lavaan
#' version; a 0/1 target is interpreted differently by lavaan versions before
#' and after 0.6-20. Items listed in `non_target_items` are free on all
#' factors and do not enter the rotation criterion. The matrix that was used
#' is returned as `target_matrix`. The factors are kept in the order of
#' `target_structure` (lavaan's `order.lv.by = "none"`), so each factor label
#' stays attached to the factor it was designated for.
#'
#' **Interpretation.** `rho_CF` does not depend on the rotation. `D_F`,
#' `R_SF2`, `T_F`, and `FD` do: they describe the factors of this particular
#' target-rotated solution. Good fit does not make that orientation uniquely
#' correct. If other substantively defensible orientations are plausible,
#' report how the factor-specific quantities change.
#'
#' lavaan's rotation uses random starts, so call `set.seed()` first if you
#' need results that are reproducible to the last digit.
#'
#' Missing data: lavaan deletes incomplete cases listwise unless told
#' otherwise. Pass `missing = "fiml"` through `...` for full-information
#' maximum likelihood.
#'
#' @param data A data frame containing the observed variables.
#' @param target_structure A named list. Names are factor labels and values
#'   are character vectors of the designated (target) items of each factor,
#'   for example `list(f1 = c("item1", "item2", "item3"), f2 = c("item4",
#'   "item5", "item6"))`. These item sets also define the scores.
#' @param non_target_items Optional character vector of additional items to
#'   include in the model. They are not designated to any factor, are free to
#'   load on all factors, and are not part of any score.
#' @param rotation Rotation method passed to lavaan. Default `"target"`. For
#'   any other method (for example `"geomin"`) no target matrix is used, the
#'   factor labels are not tied to the designated items, and a warning is
#'   issued.
#' @param estimator Estimator passed to lavaan. Default `"ML"`.
#' @param standardized Logical. Evaluate sums of standardized items (`TRUE`,
#'   default) or sums of raw items (`FALSE`)?
#' @param rotation.args Optional list of further rotation arguments passed to
#'   lavaan (for example `list(rstarts = 100)`). A `target` element overrides
#'   the target matrix built from `target_structure`.
#' @param ... Further arguments passed to [lavaan::sem()], for example
#'   `missing = "fiml"`.
#'
#' @return An object of class `esem_reliability`: a list with
#'   \item{fit_indices}{CFI, TLI, RMSEA, and SRMR.}
#'   \item{reliability}{Data frame with one row per factor/score and the
#'     columns `Factor`, `alpha`, `rho_CF`, `D_F`, `R_SF2`, `T_F`, `FD`, and
#'     `FD2` (unrounded).}
#'   \item{factor_correlations}{Factor correlation matrix.}
#'   \item{loadings}{Standardized loadings, including cross-loadings (or
#'     unstandardized loadings if `standardized = FALSE`).}
#'   \item{uniquenesses}{Residual variances in the same metric.}
#'   \item{target_matrix}{The rotation target: 0 = rotated toward zero,
#'     `NA` = free.}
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
#' @seealso [cfa_reliability()], [compare_models()], [score_reliability()].
#'
#' @examples
#' library(lavaan)
#' HS <- HolzingerSwineford1939[, paste0("x", 1:9)]
#' targets <- list(
#'   Visual  = c("x1", "x2", "x3"),
#'   Textual = c("x4", "x5", "x6"),
#'   Speed   = c("x7", "x8", "x9")
#' )
#' esem_results <- esem_reliability(HS, targets)
#' esem_results
#'
#' # Internal computational checks (Supplemental Section S6.4)
#' check_quantities(esem_results)
#'
#' @export
esem_reliability <- function(data,
                             target_structure,
                             non_target_items = NULL,
                             rotation = "target",
                             estimator = "ML",
                             standardized = TRUE,
                             rotation.args = list(),
                             ...) {

  .check_structure(target_structure, data, "target_structure")

  target_items <- unlist(target_structure, use.names = FALSE)
  if (anyDuplicated(target_items)) {
    stop("Each item can be designated to only one factor in ",
         "'target_structure'", call. = FALSE)
  }
  if (!is.null(non_target_items) && !is.character(non_target_items)) {
    stop("'non_target_items' must be a character vector of item names",
         call. = FALSE)
  }
  all_items <- unique(c(target_items, non_target_items))
  .check_items(all_items, data)

  factor_names <- names(target_structure)
  n_items <- length(all_items)
  n_factors <- length(target_structure)

  # Partially specified target: 0 = rotate toward zero, NA = free.
  target_matrix <- matrix(NA_real_, n_items, n_factors,
                          dimnames = list(all_items, factor_names))
  target_matrix[target_items, ] <- 0
  for (f in factor_names) {
    target_matrix[target_structure[[f]], f] <- NA_real_
  }

  # Build ESEM model syntax
  efa_factors <- paste0('efa("efa1")*', factor_names, collapse = " + \n    ")
  items_syntax <- paste(all_items, collapse = " + ")
  esem_model <- paste0(efa_factors, " =~ ", items_syntax)

  if (!is.list(rotation.args)) {
    stop("'rotation.args' must be a list", call. = FALSE)
  }
  if (rotation %in% c("target", "target.strict", "pst")) {
    if (is.null(rotation.args$target)) {
      rotation.args$target <- unname(target_matrix)
    } else {
      target_matrix <- rotation.args$target
    }
    # Keep the factors in the order of 'target_structure'. Older lavaan
    # versions otherwise reorder the columns after rotation, which would
    # attach the factor labels to the wrong factors.
    if (is.null(rotation.args$order.lv.by)) {
      rotation.args$order.lv.by <- "none"
    }
  } else {
    target_matrix <- NULL
    warning("Without target rotation the factors are not tied to the labels ",
            "in 'target_structure'. Check the loadings to confirm that each ",
            "factor is the one its label says before interpreting D_F, ",
            "R_SF2, T_F, or FD.", call. = FALSE)
  }

  esem_fit <- lavaan::sem(model = esem_model,
                          data = data[, all_items, drop = FALSE],
                          rotation = rotation,
                          rotation.args = rotation.args,
                          estimator = estimator,
                          ...)

  converged <- lavaan::lavInspect(esem_fit, "converged")

  if (!converged) {
    warning("Model did not converge")
    return(structure(list(
      fit_indices = NULL,
      reliability = NULL,
      factor_correlations = NULL,
      loadings = NULL,
      uniquenesses = NULL,
      target_matrix = target_matrix,
      scores = target_structure,
      standardized = standardized,
      model = esem_fit,
      converged = FALSE
    ), class = "esem_reliability"))
  }

  mats <- .lavaan_matrices(esem_fit, standardized = standardized)
  rel <- score_reliability(esem_fit, scores = target_structure,
                           standardized = standardized)

  reliability <- data.frame(
    Factor = rel$Score,
    rel[, c("alpha", "rho_CF", "D_F", "R_SF2", "T_F", "FD", "FD2")],
    stringsAsFactors = FALSE
  )

  structure(list(
    fit_indices = .fit_indices(esem_fit),
    reliability = reliability,
    factor_correlations = stats::cov2cor(mats$Phi),
    loadings = mats$Lambda,
    uniquenesses = diag(mats$Theta),
    target_matrix = target_matrix,
    scores = target_structure,
    standardized = standardized,
    model = esem_fit,
    converged = TRUE
  ), class = "esem_reliability")
}

#' Print method for ESEM reliability results
#'
#' @param x Results object from [esem_reliability()].
#' @param digits Number of decimal places.
#' @param ... Not used.
#'
#' @return `x`, invisibly.
#' @export
print.esem_reliability <- function(x, digits = 3, ...) {

  if (!x$converged) {
    cat("Model did not converge\n")
    return(invisible(x))
  }

  cat("\n=== ESEM MODEL RESULTS ===\n\n")
  .print_fit(x$fit_indices)

  rel <- x$reliability
  num <- vapply(rel, is.numeric, logical(1))
  rel[num] <- round(rel[num], digits)

  cat("\n", .score_label(x$standardized), ":\n", sep = "")
  print(rel, row.names = FALSE)

  cat("\n",
      "rho_CF  common-factor reliability of the score (all modeled factors)\n",
      "D_F     direct focal variance ratio (pattern-based; not a proportion)\n",
      "R_SF2   squared score-factor association (structure-based)\n",
      "T_F     derived from D_F and rho_CF; not score reliability\n",
      "FD      regression factor determinacy (a factor property); FD2 = FD^2\n",
      "D_F, R_SF2, T_F, and FD are conditional on this factor orientation.\n",
      sep = "")

  cat("\nFactor correlations:\n")
  print(round(x$factor_correlations, digits))

  invisible(x)
}
