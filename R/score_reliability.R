#' Score-level quantities for a fitted lavaan model
#'
#' @description
#' Computes model-based common-factor reliability \eqn{\rho_{CF}(S)}, the
#' direct focal variance ratio \eqn{D_F}, the squared score-factor
#' association \eqn{R^2_{SF}}, the optional derived comparison \eqn{T_F}, and
#' regression factor determinacy (FD and FD\eqn{^2}) for one or more
#' prespecified scores, from any fitted single-group lavaan measurement
#' model: independent-clusters or correlated-factor CFA, ESEM/EFA, bifactor,
#' or higher-order models.
#'
#' Use this function when you already have a fitted model.
#' [cfa_reliability()] and [esem_reliability()] fit the model for you and
#' then call it.
#'
#' @details
#' **The score comes first.** Each element of `scores` defines one observed
#' score \eqn{S = w'X}: which indicators are summed and with which weights.
#' Scores are never inferred from the estimated loadings. The fitted model is
#' used only to explain the variance of the score you specified.
#'
#' **Metric.** With `standardized = TRUE` (the default, and the metric used
#' in the paper) the score is the weighted sum of *standardized* indicators,
#' and the completely standardized solution is used. With
#' `standardized = FALSE` the score is the weighted sum of the indicators in
#' their raw metric, and the unstandardized solution is used. The two can
#' differ when item variances differ. Averaging instead of summing rescales
#' the score and leaves every quantity unchanged.
#'
#' **Alpha.** `alpha` is coefficient alpha for the same score: standardized
#' alpha when `standardized = TRUE`, raw alpha otherwise. It is computed from
#' the sample covariance matrix that lavaan analysed, so with
#' `missing = "fiml"` it is based on the EM estimate rather than on listwise
#' or person-mean scores.
#'
#' **Ordinal indicators.** For models with ordered-categorical indicators the
#' parameters refer to the underlying continuous response variables. The
#' quantities then describe a sum of those latent responses, not a sum of the
#' observed categories (Supplemental Section S6.6), and a warning is issued.
#'
#' **Factor orientation.** `D_F`, `R_SF2`, `T_F`, and `FD` are conditional on
#' the factor orientation of the fitted solution. `rho_CF` is unchanged by
#' any rotation that preserves \eqn{\Lambda\Phi\Lambda'} and \eqn{\Theta}.
#'
#' **Higher-order factors.** A higher-order factor has no direct loadings on
#' the indicators in lavaan's parameterization, so its `D_F` and `T_F` are 0.
#' Its `R_SF2` and `FD` are computed from the model-implied covariances and
#' remain meaningful.
#'
#' @param fit A fitted single-group [lavaan::lavaan] object.
#' @param scores A named list that defines the scores. Each element is either
#'   a character vector of indicator names (unit weights) or a named numeric
#'   vector of weights whose names are indicator names.
#' @param focal Character vector giving the focal factor of each score, in
#'   the order of `scores`. By default the names of `scores` are used, so
#'   each score must be named after its focal factor.
#' @param standardized Logical. Use the completely standardized solution
#'   (sum of standardized indicators)? Default `TRUE`.
#'
#' @return A data frame with one row per score and the columns `Score`,
#'   `Focal`, `alpha`, `rho_CF`, `D_F`, `R_SF2`, `T_F`, `FD`, `FD2`,
#'   `total_variance`, and `uniqueness_variance`. Values are not rounded.
#'
#' @references
#' Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
#' reliability paradox: Separating score reliability, construct
#' representation, and factor recoverability. *Structural Equation Modeling: A
#' Multidisciplinary Journal*. Manuscript conditionally accepted for
#' publication.
#'
#' @seealso [score_quantities()] for the matrix-level function.
#'
#' @examples
#' library(lavaan)
#' model <- "
#'   Visual  =~ x1 + x2 + x3
#'   Textual =~ x4 + x5 + x6
#'   Speed   =~ x7 + x8 + x9
#' "
#' fit <- cfa(model, data = HolzingerSwineford1939, std.lv = TRUE)
#'
#' scores <- list(
#'   Visual  = c("x1", "x2", "x3"),
#'   Textual = c("x4", "x5", "x6"),
#'   Speed   = c("x7", "x8", "x9")
#' )
#' score_reliability(fit, scores)
#'
#' # A score that is not named after a factor: say which factor is focal
#' score_reliability(fit, list(All9 = paste0("x", 1:9)), focal = "Visual")
#'
#' @export
score_reliability <- function(fit, scores, focal = NULL,
                              standardized = TRUE) {

  if (!inherits(fit, "lavaan")) {
    stop("'fit' must be a fitted lavaan object.", call. = FALSE)
  }
  if (lavaan::lavInspect(fit, "ngroups") > 1L) {
    stop("Multiple-group models are not supported. Fit the model separately ",
         "in each group.", call. = FALSE)
  }
  if (lavaan::lavInspect(fit, "nlevels") > 1L) {
    stop("Multilevel models are not supported.", call. = FALSE)
  }
  if (!isTRUE(lavaan::lavInspect(fit, "converged"))) {
    stop("Model did not converge", call. = FALSE)
  }

  mats <- .lavaan_matrices(fit, standardized = standardized)
  Lambda <- mats$Lambda
  items <- rownames(Lambda)
  factors <- colnames(Lambda)

  if (!is.list(scores) || is.null(names(scores)) ||
      any(!nzchar(names(scores)))) {
    stop("'scores' must be a named list.", call. = FALSE)
  }
  if (is.null(focal)) {
    focal <- names(scores)
  }
  if (length(focal) != length(scores)) {
    stop("'focal' must name one focal factor per score.", call. = FALSE)
  }
  bad <- setdiff(focal, factors)
  if (length(bad)) {
    stop("Not a factor in the fitted model: ", paste(bad, collapse = ", "),
         ". Name each score after its focal factor, or use 'focal'.",
         call. = FALSE)
  }

  if (isTRUE(lavaan::lavInspect(fit, "categorical"))) {
    warning("The model has ordered-categorical indicators. The quantities ",
            "refer to sums of the underlying continuous response variables, ",
            "not to sums of the observed categories.", call. = FALSE)
  }

  rows <- lapply(seq_along(scores), function(i) {
    w <- .scoring_vector(scores[[i]], items, names(scores)[i])
    q <- score_quantities(Lambda, mats$Phi, mats$Theta, w, focal[i])
    used <- w != 0
    alpha <- if (sum(used) > 1L) {
      d <- w[used]
      alpha_from_cov(mats$S[used, used, drop = FALSE] * outer(d, d))
    } else {
      NA_real_
    }
    data.frame(
      Score = names(scores)[i],
      Focal = focal[i],
      alpha = alpha,
      as.data.frame(as.list(q)),
      stringsAsFactors = FALSE
    )
  })

  out <- do.call(rbind, rows)
  rownames(out) <- NULL
  out
}


# ---- internal helpers --------------------------------------------------------

# Parameter matrices of a fitted lavaan model in the requested metric.
# Phi is the model-implied covariance (correlation) matrix of the latent
# variables, so higher-order and structural models are handled as well.
.lavaan_matrices <- function(fit, standardized = TRUE) {

  est <- lavaan::lavInspect(fit, if (standardized) "std" else "est")
  Lambda <- unclass(est$lambda)
  Theta <- unclass(est$theta)
  Phi <- unclass(lavaan::lavInspect(
    fit, if (standardized) "cor.lv" else "cov.lv"
  ))
  Phi <- Phi[colnames(Lambda), colnames(Lambda), drop = FALSE]

  S <- unclass(lavaan::lavInspect(fit, "sampstat")$cov)
  S <- S[rownames(Lambda), rownames(Lambda), drop = FALSE]
  if (standardized) {
    S <- stats::cov2cor(S)
  }

  list(Lambda = Lambda, Phi = Phi, Theta = Theta, S = S)
}


# Turn one element of 'scores' into a full scoring vector over 'items'.
.scoring_vector <- function(x, items, label = "score") {

  if (is.character(x)) {
    nm <- x
    wt <- rep(1, length(x))
  } else if (is.numeric(x) && !is.null(names(x))) {
    nm <- names(x)
    wt <- as.numeric(x)
  } else {
    stop("Score '", label, "' must be a character vector of indicator ",
         "names or a named numeric vector of weights.", call. = FALSE)
  }
  if (!length(nm)) {
    stop("Score '", label, "' has no indicators.", call. = FALSE)
  }
  if (anyDuplicated(nm)) {
    stop("Score '", label, "' lists an indicator more than once.",
         call. = FALSE)
  }
  bad <- setdiff(nm, items)
  if (length(bad)) {
    stop("Score '", label, "' uses indicators that are not in the model: ",
         paste(bad, collapse = ", "), call. = FALSE)
  }

  w <- stats::setNames(rep(0, length(items)), items)
  w[nm] <- wt
  w
}


.fit_indices <- function(fit) {
  lavaan::fitMeasures(fit, c("cfi", "tli", "rmsea", "srmr"))
}


.check_structure <- function(x, data, arg) {

  if (!is.data.frame(data)) {
    stop("'data' must be a data frame", call. = FALSE)
  }
  if (!is.list(x)) {
    stop("'", arg, "' must be a named list", call. = FALSE)
  }
  if (is.null(names(x)) || any(!nzchar(names(x)))) {
    stop("'", arg, "' must have named elements (factor names)", call. = FALSE)
  }
  if (anyDuplicated(names(x))) {
    stop("'", arg, "' has duplicated factor names", call. = FALSE)
  }
  if (!all(vapply(x, is.character, logical(1)))) {
    stop("Each element of '", arg, "' must be a character vector of item ",
         "names", call. = FALSE)
  }
  invisible(TRUE)
}


.check_items <- function(items, data) {
  missing_items <- setdiff(items, names(data))
  if (length(missing_items) > 0) {
    stop(paste("The following items are not in the data:",
               paste(missing_items, collapse = ", ")), call. = FALSE)
  }
  invisible(TRUE)
}
