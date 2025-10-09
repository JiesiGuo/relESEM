#' Calculate Reliability Indices for CFA Model
#'
#' @description This function fits a CFA model and calculates various reliability
#' and replicability indices including Cronbach's Alpha, Omega, Factor Determinacy,
#' and Hancock's H for each factor.
#'
#' @param data A data frame containing the observed variables
#' @param factor_structure A named list where each element represents a factor.
#'   Names are factor labels and values are character vectors of item names.
#'   Example: list(f1 = c("item1", "item2", "item3"),
#'                 f2 = c("item4", "item5", "item6"))
#' @param std.lv Logical. Should latent variables be standardized? Default is TRUE.
#' @param estimator Character. Estimator to use (default is "ML").
#'   Options include "ML", "MLR", "WLSMV", etc. Note that lavaan will automatically
#'   use FIML (Full Information Maximum Likelihood) to handle missing data when
#'   using ML-based estimators.
#'
#' @return A list containing:
#'   \item{fit_indices}{Model fit indices (CFI, TLI, RMSEA, SRMR)}
#'   \item{reliability}{Data frame with reliability indices for each factor}
#'   \item{factor_correlations}{Factor correlation matrix}
#'   \item{loadings}{Standardized factor loadings}
#'   \item{model}{The fitted lavaan model object}
#'   \item{converged}{Logical indicating whether the model converged}
#'
#' @import lavaan
#' @importFrom stats var cov
#' @export
#'
#' @examples
#' # Example usage:
#' # data <- your_data_frame
#' # factors <- list(
#' #   Factor1 = c("item1", "item2", "item3"),
#' #   Factor2 = c("item4", "item5", "item6"),
#' #   Factor3 = c("item7", "item8", "item9")
#' # )
#' # results <- cfa_reliability(data, factors)
#'
cfa_reliability <- function(data,
                           factor_structure,
                           std.lv = TRUE,
                           estimator = "ML") {

  # Input validation
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame")
  }

  if (!is.list(factor_structure)) {
    stop("'factor_structure' must be a named list")
  }

  if (is.null(names(factor_structure))) {
    stop("'factor_structure' must have named elements (factor names)")
  }

  # Check if all items exist in the data
  all_items <- unlist(factor_structure)
  missing_items <- setdiff(all_items, names(data))
  if (length(missing_items) > 0) {
    stop(paste("The following items are not in the data:",
               paste(missing_items, collapse = ", ")))
  }

  # Build CFA model syntax
  model_syntax <- character()
  for (factor_name in names(factor_structure)) {
    items <- factor_structure[[factor_name]]
    model_syntax <- c(model_syntax,
                     paste0(factor_name, " =~ ", paste(items, collapse = " + ")))
  }
  model_syntax <- paste(model_syntax, collapse = "\n")

  # Fit CFA model
  cfa_fit <- lavaan::cfa(model_syntax,
                         data = data,
                         std.lv = std.lv,
                         estimator = estimator)

  # Check convergence
  converged <- lavaan::lavInspect(cfa_fit, "converged")

  if (!converged) {
    warning("Model did not converge")
    return(list(
      fit_indices = NULL,
      reliability = NULL,
      factor_correlations = NULL,
      loadings = NULL,
      model = cfa_fit,
      converged = FALSE
    ))
  }

  # Extract fit indices
  fit_indices <- lavaan::fitMeasures(cfa_fit, c("cfi", "tli", "rmsea", "srmr"))

  # Extract standardized parameters
  std_solution <- lavaan::lavInspect(cfa_fit, "std")
  lambda <- std_solution$lambda
  theta <- diag(std_solution$theta)
  psi <- std_solution$psi
  sigma <- lavaan::fitted(cfa_fit)$cov

  # Initialize results data frame
  n_factors <- length(factor_structure)
  reliability_results <- data.frame(
    Factor = names(factor_structure),
    Alpha = numeric(n_factors),
    Omega_CFA = numeric(n_factors),
    FD_CFA = numeric(n_factors),
    H_CFA = numeric(n_factors),
    stringsAsFactors = FALSE
  )

  # Calculate indices for each factor
  for (i in seq_along(factor_structure)) {
    factor_name <- names(factor_structure)[i]
    items <- factor_structure[[factor_name]]

    # Get data for these items
    items_data <- data[, items, drop = FALSE]

    # Cronbach's Alpha
    n_items <- length(items)
    if (n_items > 1) {
      item_vars <- apply(items_data, 2, var, na.rm = TRUE)
      total_var <- var(rowSums(items_data, na.rm = TRUE), na.rm = TRUE)
      reliability_results$Alpha[i] <- (n_items / (n_items - 1)) *
                                       (1 - sum(item_vars) / total_var)
    } else {
      reliability_results$Alpha[i] <- NA
    }

    # Get loadings and residuals for this factor
    lambda_f <- lambda[items, factor_name]
    theta_f <- theta[items]

    # Omega_CFA
    reliability_results$Omega_CFA[i] <- sum(lambda_f)^2 /
                                        (sum(lambda_f)^2 + sum(theta_f))

    # Factor Determinacy
    lambda_full <- lambda[, factor_name]
    sigma_inv <- solve(sigma)
    fd_squared <- (t(lambda_full) %*% sigma_inv %*% lambda_full) /
                  (1 + t(lambda_full) %*% sigma_inv %*% lambda_full)
    reliability_results$FD_CFA[i] <- sqrt(as.numeric(fd_squared))

    # Hancock's H
    theta_inv <- diag(1/theta)
    h_num <- t(lambda_full) %*% theta_inv %*% lambda_full
    reliability_results$H_CFA[i] <- as.numeric(1 / (1 + 1/h_num))
  }

  # Round results
  reliability_results[, 2:5] <- round(reliability_results[, 2:5], 3)

  # Return results
  return(list(
    fit_indices = fit_indices,
    reliability = reliability_results,
    factor_correlations = psi,
    loadings = lambda,
    model = cfa_fit,
    converged = TRUE
  ))
}

#' Print Method for CFA Reliability Results
#'
#' @param x Results object from cfa_reliability
#' @param ... Additional arguments (not used)
#'
#' @export
print.cfa_reliability <- function(x, ...) {
  if (!x$converged) {
    cat("Model did not converge\n")
    return(invisible(x))
  }

  cat("\n=== CFA MODEL RESULTS ===\n\n")

  cat("Model Fit Indices:\n")
  cat(sprintf("  CFI   = %.3f\n", x$fit_indices["cfi"]))
  cat(sprintf("  TLI   = %.3f\n", x$fit_indices["tli"]))
  cat(sprintf("  RMSEA = %.3f\n", x$fit_indices["rmsea"]))
  cat(sprintf("  SRMR  = %.3f\n", x$fit_indices["srmr"]))

  cat("\nReliability Indices by Factor:\n")
  print(x$reliability, row.names = FALSE)

  cat("\nFactor Correlations:\n")
  print(round(x$factor_correlations, 3))

  invisible(x)
}
