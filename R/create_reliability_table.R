#' Stack the score-level results of several models
#'
#' @description
#' Combines the `reliability` tables of any number of [cfa_reliability()] and
#' [esem_reliability()] results into one long table with a common set of
#' columns, for reporting or export.
#'
#' The rows are not interchangeable across models that define different
#' factors. `rho_CF` refers to the same fixed score in every model; `D_F`,
#' `R_SF2`, `T_F`, and `FD` refer to each model's own factors.
#'
#' @param ... Results objects from [cfa_reliability()] or
#'   [esem_reliability()].
#' @param model_names Optional character vector of model names.
#' @param digits Number of decimal places, or `NULL` (default) for no
#'   rounding.
#'
#' @return A data frame with the columns `Model`, `Factor`, `alpha`,
#'   `rho_CF`, `D_F`, `R_SF2`, `T_F`, `FD`, and `FD2`.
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
#' create_reliability_table(cfa_results, esem_results,
#'                          model_names = c("CFA", "ESEM"), digits = 3)
#'
#' @export
create_reliability_table <- function(..., model_names = NULL, digits = NULL) {

  results_list <- list(...)
  n_models <- length(results_list)
  if (n_models == 0L) {
    stop("Supply at least one results object", call. = FALSE)
  }

  if (is.null(model_names)) {
    model_names <- paste0("Model", seq_len(n_models))
  }
  if (length(model_names) != n_models) {
    stop("'model_names' must have one name per results object",
         call. = FALSE)
  }

  cols <- c("Factor", "alpha", "rho_CF", "D_F", "R_SF2", "T_F", "FD", "FD2")
  all_tables <- list()

  for (i in seq_len(n_models)) {
    res <- results_list[[i]]
    if (!inherits(res, c("cfa_reliability", "esem_reliability"))) {
      stop("Every object must come from cfa_reliability() or ",
           "esem_reliability()", call. = FALSE)
    }
    if (!res$converged) {
      warning(paste("Model", model_names[i], "did not converge - skipping"))
      next
    }
    all_tables[[length(all_tables) + 1L]] <- data.frame(
      Model = model_names[i],
      res$reliability[, cols],
      stringsAsFactors = FALSE
    )
  }

  combined_table <- do.call(rbind, all_tables)
  if (is.null(combined_table)) {
    return(NULL)
  }
  rownames(combined_table) <- NULL

  if (!is.null(digits)) {
    num <- vapply(combined_table, is.numeric, logical(1))
    combined_table[num] <- round(combined_table[num], digits)
  }

  combined_table
}
