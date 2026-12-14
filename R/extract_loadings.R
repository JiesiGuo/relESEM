#' Extract a formatted loading matrix
#'
#' @description
#' Returns the loading matrix of a [cfa_reliability()] or
#' [esem_reliability()] result, rounded, with loadings smaller in absolute
#' value than `cutoff` blanked out for readability. The uniquenesses are
#' appended as a last column.
#'
#' The cut-off is a display choice only. Small cross-loadings still enter
#' every score-level quantity, and their combined contribution to a score can
#' be substantial.
#'
#' @param results Results object from [cfa_reliability()] or
#'   [esem_reliability()].
#' @param cutoff Minimum absolute loading to display (default 0.1). Use 0 to
#'   show everything.
#' @param digits Number of decimal places (default 3).
#'
#' @return A character matrix.
#'
#' @examples
#' library(lavaan)
#' HS <- HolzingerSwineford1939[, paste0("x", 1:9)]
#' factors <- list(
#'   Visual  = c("x1", "x2", "x3"),
#'   Textual = c("x4", "x5", "x6"),
#'   Speed   = c("x7", "x8", "x9")
#' )
#' esem_results <- esem_reliability(HS, factors)
#' noquote(extract_loadings(esem_results, cutoff = 0.1))
#'
#' @export
extract_loadings <- function(results, cutoff = 0.1, digits = 3) {

  if (!results$converged) {
    stop("Model did not converge", call. = FALSE)
  }

  loadings <- results$loadings

  formatted <- formatC(loadings, format = "f", digits = digits)
  formatted[abs(loadings) < cutoff] <- ""
  dim(formatted) <- dim(loadings)
  dimnames(formatted) <- dimnames(loadings)

  cbind(formatted,
        Uniqueness = formatC(results$uniquenesses, format = "f",
                             digits = digits))
}
