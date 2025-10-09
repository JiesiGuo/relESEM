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
