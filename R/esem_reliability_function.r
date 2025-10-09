#' Calculate Reliability Indices for ESEM Model with Target Rotation
#'
#' @description This function fits an ESEM model with target rotation and calculates 
#' various reliability and replicability indices including Cronbach's Alpha, 
#' Omega_target, Factor Determinacy (FD), and Hancock's H for each factor.
#'
#' @param data A data frame containing the observed variables
#' @param target_structure A named list where each element represents a factor.
#'   Names are factor labels and values are character vectors of TARGET item names.
#'   Example: list(f1 = c("item1", "item2", "item3"),
#'                 f2 = c("item4", "item5", "item6"))
#' @param non_target_items Optional. Character vector of non-target items to include 
#'   in the analysis. If NULL (default), only target items are used.
#' @param rotation Character. Rotation method (default is "target").
#' @param estimator Character. Estimator to use (default is "ML").
#'   Note that lavaan will automatically use FIML (Full Information Maximum Likelihood)
#'   to handle missing data when using ML-based estimators.
#'
#' @return A list containing:
#'   \item{fit_indices}{Model fit indices (CFI, TLI, RMSEA, SRMR)}
#'   \item{reliability}{Data frame with reliability indices for each factor}
#'   \item{omega_esem2}{Composite reliability for all items combined}
#'   \item{factor_correlations}{Factor correlation matrix}
#'   \item{loadings}{Standardized factor loadings}
#'   \item{target_matrix}{The target matrix used for rotation}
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
#' # target_factors <- list(
#' #   Factor1 = c("item1", "item2", "item3"),
#' #   Factor2 = c("item4", "item5", "item6"),
#' #   Factor3 = c("item7", "item8", "item9")
#' # )
#' # non_targets <- c("item10", "item11")  # Optional
#' # results <- esem_reliability(data, target_factors, non_targets)
#'
esem_reliability <- function(data,
                            target_structure,
                            non_target_items = NULL,
                            rotation = "target",
                            estimator = "ML") {
  
  # Input validation
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame")
  }
  
  if (!is.list(target_structure)) {
    stop("'target_structure' must be a named list")
  }
  
  if (is.null(names(target_structure))) {
    stop("'target_structure' must have named elements (factor names)")
  }
  
  # Get all items
  target_items <- unlist(target_structure)
  
  if (!is.null(non_target_items)) {
    all_items <- c(target_items, non_target_items)
  } else {
    all_items <- target_items
  }
  
  # Remove duplicates if any
  all_items <- unique(all_items)
  
  # Check if all items exist in the data
  missing_items <- setdiff(all_items, names(data))
  if (length(missing_items) > 0) {
    stop(paste("The following items are not in the data:", 
               paste(missing_items, collapse = ", ")))
  }
  
  # Create target matrix for rotation
  n_items <- length(all_items)
  n_factors <- length(target_structure)
  target_matrix <- matrix(0, n_items, n_factors)
  
  # Set target loadings
  for (f in seq_along(target_structure)) {
    factor_items <- target_structure[[f]]
    item_indices <- match(factor_items, all_items)
    target_matrix[item_indices, f] <- 1
  }
  
  # Build ESEM model syntax
  factor_names <- names(target_structure)
  
  # Create efa block syntax
  efa_factors <- paste0('efa("efa1")*', factor_names, collapse = " + \n    ")
  items_syntax <- paste(all_items, collapse = " + ")
  
  esem_model <- paste0(efa_factors, " =~ ", items_syntax)
  
  # Fit ESEM model
  esem_fit <- lavaan::sem(model = esem_model,
                          data = data[, all_items],
                          rotation = rotation,
                          rotation.args = list(target = target_matrix),
                          estimator = estimator)
  
  # Check convergence
  converged <- lavaan::lavInspect(esem_fit, "converged")
  
  if (!converged) {
    warning("Model did not converge")
    return(list(
      fit_indices = NULL,
      reliability = NULL,
      omega_esem2 = NULL,
      factor_correlations = NULL,
      loadings = NULL,
      target_matrix = target_matrix,
      model = esem_fit,
      converged = FALSE
    ))
  }
  
  # Extract fit indices
  fit_indices <- lavaan::fitMeasures(esem_fit, c("cfi", "tli", "rmsea", "srmr"))
  
  # Extract standardized parameters
  std_solution <- lavaan::lavInspect(esem_fit, "std")
  lambda <- std_solution$lambda
  theta <- diag(std_solution$theta)
  psi <- std_solution$psi
  sigma <- lavaan::fitted(esem_fit)$cov
  
  # Initialize results data frame
  reliability_results <- data.frame(
    Factor = factor_names,
    Alpha = numeric(n_factors),
    Omega_Target = numeric(n_factors),
    FD_ESEM = numeric(n_factors),
    H_ESEM = numeric(n_factors),
    stringsAsFactors = FALSE
  )
  
  # Calculate indices for each factor
  for (i in seq_along(target_structure)) {
    factor_name <- factor_names[i]
    target_items_f <- target_structure[[factor_name]]
    
    # Get data for target items
    items_data <- data[, target_items_f, drop = FALSE]
    
    # Cronbach's Alpha (calculated on target items only)
    n_items <- length(target_items_f)
    if (n_items > 1) {
      item_vars <- apply(items_data, 2, var, na.rm = TRUE)
      total_var <- var(rowSums(items_data, na.rm = TRUE), na.rm = TRUE)
      reliability_results$Alpha[i] <- (n_items / (n_items - 1)) * 
                                      (1 - sum(item_vars) / total_var)
    } else {
      reliability_results$Alpha[i] <- NA
    }
    
    # Get loadings for this factor
    lambda_f <- lambda[, factor_name]
    
    # Omega_Target (using only target items)
    target_indices <- match(target_items_f, all_items)
    lambda_target <- lambda[target_indices, factor_name]
    theta_target <- theta[target_indices]
    reliability_results$Omega_Target[i] <- sum(lambda_target)^2 / 
                                           (sum(lambda_target)^2 + sum(theta_target))
    
    # Factor Determinacy (Full ESEM)
    sigma_inv <- solve(sigma)
    fd_squared <- (t(lambda_f) %*% sigma_inv %*% lambda_f) / 
                  (1 + t(lambda_f) %*% sigma_inv %*% lambda_f)
    reliability_results$FD_ESEM[i] <- sqrt(as.numeric(fd_squared))
    
    # Hancock's H (Full ESEM)
    theta_inv <- diag(1/theta)
    h_num <- t(lambda_f) %*% theta_inv %*% lambda_f
    reliability_results$H_ESEM[i] <- as.numeric(1 / (1 + 1/h_num))
  }
  
  # Calculate Omega_ESEM2 (composite reliability for all items)
  lambda_sums <- colSums(lambda)
  numerator <- t(lambda_sums) %*% psi %*% lambda_sums
  error_var <- sum(theta)
  omega_esem2 <- as.numeric(numerator / (numerator + error_var))
  
  # Round results
  reliability_results[, 2:5] <- round(reliability_results[, 2:5], 3)
  
  # Set column names for lambda to match factor names
  colnames(lambda) <- factor_names
  rownames(lambda) <- all_items
  
  # Return results
  return(list(
    fit_indices = fit_indices,
    reliability = reliability_results,
    omega_esem2 = round(omega_esem2, 3),
    factor_correlations = psi,
    loadings = lambda,
    target_matrix = target_matrix,
    model = esem_fit,
    converged = TRUE
  ))
}

#' Print Method for ESEM Reliability Results
#'
#' @param x Results object from esem_reliability
#' @param ... Additional arguments (not used)
#'
#' @export
print.esem_reliability <- function(x, ...) {
  if (!x$converged) {
    cat("Model did not converge\n")
    return(invisible(x))
  }
  
  cat("\n=== ESEM MODEL RESULTS ===\n\n")
  
  cat("Model Fit Indices:\n")
  cat(sprintf("  CFI   = %.3f\n", x$fit_indices["cfi"]))
  cat(sprintf("  TLI   = %.3f\n", x$fit_indices["tli"]))
  cat(sprintf("  RMSEA = %.3f\n", x$fit_indices["rmsea"]))
  cat(sprintf("  SRMR  = %.3f\n", x$fit_indices["srmr"]))
  
  cat("\nReliability Indices by Factor:\n")
  print(x$reliability, row.names = FALSE)
  
  cat(sprintf("\nOmega_ESEM2 (Composite): %.3f\n", x$omega_esem2))
  
  cat("\nFactor Correlations:\n")
  print(round(x$factor_correlations, 3))
  
  invisible(x)
}