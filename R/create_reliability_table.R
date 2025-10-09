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
