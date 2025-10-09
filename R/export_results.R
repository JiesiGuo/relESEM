#' Export Results to Excel-Ready Format
#'
#' @description Export CFA or ESEM results to a format suitable for Excel
#'
#' @param results Results object from cfa_reliability or esem_reliability
#' @param filename Optional filename to save CSV file
#' @param include_loadings Logical, whether to include loadings matrix
#'
#' @return A list of data frames suitable for export
#' @export
#'
export_results <- function(results, filename = NULL, include_loadings = TRUE) {

  if (!results$converged) {
    stop("Model did not converge")
  }

  # Prepare fit indices
  fit_df <- data.frame(
    Measure = c("CFI", "TLI", "RMSEA", "SRMR"),
    Value = round(as.numeric(results$fit_indices), 3)
  )

  # Prepare reliability indices
  rel_df <- results$reliability

  # Prepare factor correlations
  cor_df <- round(results$factor_correlations, 3)

  # Prepare output list
  output <- list(
    fit_indices = fit_df,
    reliability = rel_df,
    factor_correlations = cor_df
  )

  if (include_loadings) {
    output$loadings <- round(results$loadings, 3)
  }

  # Save to CSV if filename provided
  if (!is.null(filename)) {
    # Save each component to a separate sheet-like CSV
    base_name <- gsub("\\.csv$", "", filename)

    write.csv(fit_df,
              paste0(base_name, "_fit.csv"),
              row.names = FALSE)

    write.csv(rel_df,
              paste0(base_name, "_reliability.csv"),
              row.names = FALSE)

    write.csv(cor_df,
              paste0(base_name, "_correlations.csv"),
              row.names = TRUE)

    if (include_loadings) {
      write.csv(results$loadings,
                paste0(base_name, "_loadings.csv"),
                row.names = TRUE)
    }

    cat(sprintf("Results exported to %s_*.csv files\n", base_name))
  }

  invisible(output)
}
