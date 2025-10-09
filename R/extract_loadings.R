#' Extract Loadings Matrix with Significance
#'
#' @description Extract and format the loadings matrix from CFA or ESEM results
#' with significance indicators
#'
#' @param results Results object from cfa_reliability or esem_reliability
#' @param cutoff Minimum absolute loading value to display (default = 0.1)
#' @param digits Number of decimal places (default = 3)
#'
#' @return A formatted loadings matrix
#' @export
#'
extract_loadings <- function(results, cutoff = 0.1, digits = 3) {

  if (!results$converged) {
    stop("Model did not converge")
  }

  loadings <- results$loadings

  # Format loadings
  formatted_loadings <- round(loadings, digits)

  # Replace small loadings with empty string for clarity
  formatted_loadings[abs(formatted_loadings) < cutoff] <- ""

  return(formatted_loadings)
}
