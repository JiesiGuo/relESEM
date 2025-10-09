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
