#' Compare CFA and ESEM Results
#'
#' @description This function compares the results from CFA and ESEM models,
#' providing a side-by-side comparison of fit indices and reliability measures.
#'
#' @param cfa_results Results from cfa_reliability function
#' @param esem_results Results from esem_reliability function
#'
#' @return A list containing:
#'   \item{fit}{Data frame comparing fit indices between models}
#'   \item{reliability}{Data frame comparing reliability indices between models}
#'   
#' @export
#'
#' @examples
#' # cfa_results <- cfa_reliability(data, factors)
#' # esem_results <- esem_reliability(data, factors)
#' # comparison <- compare_models(cfa_results, esem_results)
#'
compare_models <- function(cfa_results, esem_results) {
  
  if (!cfa_results$converged || !esem_results$converged) {
    stop("One or both models did not converge")
  }
  
  # Compare fit indices
  fit_comparison <- data.frame(
    Index = c("CFI", "TLI", "RMSEA", "SRMR"),
    CFA = round(as.numeric(cfa_results$fit_indices), 3),
    ESEM = round(as.numeric(esem_results$fit_indices), 3),
    Difference = round(as.numeric(esem_results$fit_indices) - 
                      as.numeric(cfa_results$fit_indices), 3)
  )
  
  cat("\n=== MODEL COMPARISON ===\n\n")
  cat("Fit Indices:\n")
  print(fit_comparison, row.names = FALSE)
  
  # Compare reliability indices
  cat("\n\nReliability Comparison:\n")
  
  # Merge the two reliability data frames
  cfa_rel <- cfa_results$reliability
  esem_rel <- esem_results$reliability
  
  comparison <- merge(cfa_rel[, c("Factor", "Alpha", "Omega_CFA", "FD_CFA", "H_CFA")],
                     esem_rel[, c("Factor", "Omega_Target", "FD_ESEM", "H_ESEM")],
                     by = "Factor")
  
  print(comparison, row.names = FALSE)
  
  if (!is.null(esem_results$omega_esem2)) {
    cat(sprintf("\nComposite Omega (ESEM2): %.3f\n", esem_results$omega_esem2))
  }
  
  # Calculate improvement indices
  cat("\n\nModel Improvement Indices:\n")
  cfi_improvement <- fit_comparison[fit_comparison$Index == "CFI", "Difference"]
  tli_improvement <- fit_comparison[fit_comparison$Index == "TLI", "Difference"]
  rmsea_improvement <- -fit_comparison[fit_comparison$Index == "RMSEA", "Difference"] 
  srmr_improvement <- -fit_comparison[fit_comparison$Index == "SRMR", "Difference"]
  
  cat(sprintf("CFI improvement: %.3f %s\n", 
              cfi_improvement, 
              ifelse(cfi_improvement > 0.01, "(meaningful)", "")))
  cat(sprintf("TLI improvement: %.3f %s\n", 
              tli_improvement,
              ifelse(tli_improvement > 0.01, "(meaningful)", "")))
  cat(sprintf("RMSEA reduction: %.3f %s\n", 
              rmsea_improvement,
              ifelse(rmsea_improvement > 0.015, "(meaningful)", "")))
  cat(sprintf("SRMR reduction: %.3f %s\n", 
              srmr_improvement,
              ifelse(srmr_improvement > 0.01, "(meaningful)", "")))
  
  invisible(list(fit = fit_comparison, reliability = comparison))
}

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

#' Create Summary Table of Reliability Indices
#'
#' @description Create a publication-ready summary table of reliability indices
#'
#' @param ... Any number of results objects from cfa_reliability or esem_reliability
#' @param model_names Optional character vector of model names
#'
#' @return A data frame with all reliability indices
#' @export
#'
#' @examples
#' # table <- create_reliability_table(cfa_results, esem_results,
#' #                                   model_names = c("CFA", "ESEM"))
#'
create_reliability_table <- function(..., model_names = NULL) {
  
  results_list <- list(...)
  n_models <- length(results_list)
  
  if (is.null(model_names)) {
    model_names <- paste0("Model", 1:n_models)
  }
  
  # Initialize the combined table
  all_tables <- list()
  
  for (i in 1:n_models) {
    if (!results_list[[i]]$converged) {
      warning(paste("Model", model_names[i], "did not converge - skipping"))
      next
    }
    
    rel_data <- results_list[[i]]$reliability
    rel_data$Model <- model_names[i]
    
    # Determine which columns are available
    if ("Omega_CFA" %in% names(rel_data)) {
      # CFA model
      rel_data$Omega <- rel_data$Omega_CFA
      rel_data$FD <- rel_data$FD_CFA
      rel_data$H <- rel_data$H_CFA
      rel_data <- rel_data[, c("Model", "Factor", "Alpha", "Omega", "FD", "H")]
    } else if ("Omega_Target" %in% names(rel_data)) {
      # ESEM model
      rel_data$Omega <- rel_data$Omega_Target
      rel_data$FD <- rel_data$FD_ESEM
      rel_data$H <- rel_data$H_ESEM
      rel_data <- rel_data[, c("Model", "Factor", "Alpha", "Omega", "FD", "H")]
    }
    
    all_tables[[i]] <- rel_data
  }
  
  # Combine all tables
  combined_table <- do.call(rbind, all_tables)
  rownames(combined_table) <- NULL
  
  return(combined_table)
}

#' Check Reliability Thresholds
#'
#' @description Check if reliability indices meet conventional thresholds
#'
#' @param results Results object from cfa_reliability or esem_reliability
#' @param alpha_threshold Threshold for Cronbach's Alpha (default = 0.70)
#' @param omega_threshold Threshold for Omega (default = 0.70)
#' @param fd_threshold Threshold for Factor Determinacy (default = 0.80)
#' @param h_threshold Threshold for Hancock's H (default = 0.70)
#'
#' @return A data frame indicating which factors meet thresholds
#' @export
#'
check_reliability <- function(results, 
                             alpha_threshold = 0.70,
                             omega_threshold = 0.70,
                             fd_threshold = 0.80,
                             h_threshold = 0.70) {
  
  if (!results$converged) {
    stop("Model did not converge")
  }
  
  rel_data <- results$reliability
  
  # Determine which columns to check based on model type
  if ("Omega_CFA" %in% names(rel_data)) {
    # CFA model
    check_results <- data.frame(
      Factor = rel_data$Factor,
      Alpha_OK = rel_data$Alpha >= alpha_threshold,
      Omega_OK = rel_data$Omega_CFA >= omega_threshold,
      FD_OK = rel_data$FD_CFA >= fd_threshold,
      H_OK = rel_data$H_CFA >= h_threshold
    )
  } else {
    # ESEM model
    check_results <- data.frame(
      Factor = rel_data$Factor,
      Alpha_OK = rel_data$Alpha >= alpha_threshold,
      Omega_OK = rel_data$Omega_Target >= omega_threshold,
      FD_OK = rel_data$FD_ESEM >= fd_threshold,
      H_OK = rel_data$H_ESEM >= h_threshold
    )
  }
  
  # Add overall assessment
  check_results$All_OK <- apply(check_results[, -1], 1, all)
  
  # Print summary
  cat("\nReliability Threshold Check:\n")
  cat(sprintf("Alpha threshold: %.2f\n", alpha_threshold))
  cat(sprintf("Omega threshold: %.2f\n", omega_threshold))
  cat(sprintf("FD threshold: %.2f\n", fd_threshold))
  cat(sprintf("H threshold: %.2f\n", h_threshold))
  cat("\n")
  print(check_results)
  
  # Overall summary
  n_factors <- nrow(check_results)
  n_passing <- sum(check_results$All_OK)
  
  cat(sprintf("\n%d out of %d factors meet all reliability thresholds\n", 
              n_passing, n_factors))
  
  invisible(check_results)
}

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