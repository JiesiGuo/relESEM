#' Export results as data frames or CSV files
#'
#' @description
#' Collects the fit indices, the score-level quantities, the factor
#' correlations, and (optionally) the loadings and uniquenesses of a
#' [cfa_reliability()] or [esem_reliability()] result, and optionally writes
#' each of them to a CSV file.
#'
#' @param results Results object from [cfa_reliability()] or
#'   [esem_reliability()].
#' @param filename Optional file name. If given, the files
#'   `<name>_fit.csv`, `<name>_reliability.csv`, `<name>_correlations.csv`,
#'   and (if requested) `<name>_loadings.csv` are written.
#' @param include_loadings Logical. Include the loading matrix with a
#'   `Uniqueness` column?
#' @param digits Number of decimal places.
#'
#' @return Invisibly, a list of the exported data frames/matrices.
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
#' out <- export_results(esem_results)
#' out$loadings
#'
#' # Write CSV files to a temporary directory
#' export_results(esem_results, filename = file.path(tempdir(), "esem.csv"))
#'
#' @export
export_results <- function(results, filename = NULL, include_loadings = TRUE,
                           digits = 3) {

  if (!results$converged) {
    stop("Model did not converge", call. = FALSE)
  }

  fit_df <- data.frame(
    Measure = c("CFI", "TLI", "RMSEA", "SRMR"),
    Value = round(as.numeric(results$fit_indices), digits)
  )

  rel_df <- results$reliability
  num <- vapply(rel_df, is.numeric, logical(1))
  rel_df[num] <- round(rel_df[num], digits)

  cor_df <- round(results$factor_correlations, digits)

  output <- list(
    fit_indices = fit_df,
    reliability = rel_df,
    factor_correlations = cor_df
  )

  if (include_loadings) {
    output$loadings <- round(
      cbind(results$loadings, Uniqueness = results$uniquenesses), digits
    )
  }

  if (!is.null(filename)) {
    base_name <- gsub("\\.csv$", "", filename)

    utils::write.csv(fit_df, paste0(base_name, "_fit.csv"),
                     row.names = FALSE)
    utils::write.csv(rel_df, paste0(base_name, "_reliability.csv"),
                     row.names = FALSE)
    utils::write.csv(cor_df, paste0(base_name, "_correlations.csv"),
                     row.names = TRUE)
    if (include_loadings) {
      utils::write.csv(output$loadings, paste0(base_name, "_loadings.csv"),
                       row.names = TRUE)
    }

    message(sprintf("Results exported to %s_*.csv files", base_name))
  }

  invisible(output)
}
