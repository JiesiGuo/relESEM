#' Score reliability, focal construct representation, and factor recoverability
#'
#' @description
#' Computes the quantities defined in Marsh, Guo, and Olvera Astivia (2026)
#' for one prespecified observed/composite score \eqn{S = w'X} and one focal
#' factor \eqn{f}, given the parameter matrices of a common-factor model
#' \eqn{\Sigma = \Lambda \Phi \Lambda' + \Theta}. This is the reference
#' function printed in Supplemental Section S4.5 of the paper; the argument
#' names, the order of the arguments, and the names of the returned elements
#' are the same.
#'
#' @details
#' Let \eqn{c = \Lambda' w} (score-level loadings), \eqn{a_f = c_f},
#' \eqn{V_S = w' \Sigma w}, and \eqn{\phi_{ff} = Var(F_f)}. Then
#'
#' \describe{
#'   \item{`rho_CF`}{Model-based common-factor reliability of the specified
#'     score, \eqn{\rho_{CF}(S) = w'\Lambda\Phi\Lambda'w / w'\Sigma w}. All
#'     modeled common-factor pathways (focal and nonfocal) enter the
#'     numerator.}
#'   \item{`D_F`}{Pattern-based direct focal variance ratio,
#'     \eqn{D_F = a_f^2 \phi_{ff} / V_S}. Shared focal-nonfocal covariance is
#'     left unallocated. It is a ratio, not a bounded proportion: it can
#'     exceed 1 under suppression, and it depends on the factor orientation.}
#'   \item{`R_SF2`}{Structure-based score-factor association,
#'     \eqn{R^2_{SF} = Corr^2(S, F_f) = [(\Phi c)_f]^2 / (V_S \phi_{ff})}.
#'     Bounded between 0 and 1, but not evidence of construct specificity.}
#'   \item{`T_F`}{Optional derived target-restricted focal comparison,
#'     \eqn{T_F = a_f^2\phi_{ff} / (a_f^2\phi_{ff} + w'\Theta w)}. It is not
#'     the reliability of the score, and it carries no information beyond
#'     `D_F` and `rho_CF` because
#'     \eqn{T_F = D_F / [D_F + 1 - \rho_{CF}(S)]}.}
#'   \item{`FD`, `FD2`}{Regression factor determinacy of the focal factor and
#'     its square, \eqn{FD_f^2 = [\Phi\Lambda'\Sigma^{-1}\Lambda\Phi]_{ff} /
#'     \phi_{ff}}. A property of the factor and the full indicator system,
#'     not of the score. For any linear score of the same indicators,
#'     \eqn{R^2_{SF} \le FD_f^2}.}
#' }
#'
#' The scoring vector must be supplied explicitly. It is never inferred from
#' the loading pattern (Supplemental Section S6.1): the scoring rule defines
#' the score, and the measurement model explains its variance.
#'
#' The formulas apply to the variables and metric represented in `Lambda`,
#' `Phi`, and `Theta`. With standardized loadings and correlated factors, the
#' uniquenesses must be \eqn{\theta_i = 1 - \lambda_i'\Phi\lambda_i}, not one
#' minus the sum of squared loadings (Supplemental Section S6.7).
#'
#' @param Lambda Numeric \eqn{p \times m} matrix of factor loadings (rows are
#'   indicators, columns are factors).
#' @param Phi Numeric \eqn{m \times m} factor covariance (or correlation)
#'   matrix.
#' @param Theta Numeric \eqn{p \times p} residual/uniqueness covariance
#'   matrix. It need not be diagonal. A vector of length \eqn{p} is treated
#'   as the diagonal of a diagonal matrix.
#' @param w Numeric scoring vector of length \eqn{p} that defines the score
#'   \eqn{S = w'X}; for a unit-weighted subscale, 1 for scored indicators and
#'   0 otherwise.
#' @param focal The focal factor: a column index of `Lambda`, or a column
#'   name if `Lambda` has column names.
#'
#' @return A named numeric vector with elements `rho_CF`, `D_F`, `R_SF2`,
#'   `T_F`, `FD`, `FD2`, `total_variance` (\eqn{V_S}), and
#'   `uniqueness_variance` (\eqn{w'\Theta w}).
#'
#' @references
#' Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
#' reliability paradox: Separating score reliability, construct
#' representation, and factor recoverability. *Structural Equation Modeling: A
#' Multidisciplinary Journal*. Manuscript conditionally accepted for
#' publication.
#'
#' @seealso [score_reliability()] to compute the same quantities from a
#'   fitted lavaan model; [pratt_allocation()]; [check_quantities()].
#'
#' @examples
#' # Worked two-factor illustration (Table 2 of the paper): three
#' # unit-weighted standardized indicators, each loading .70 on the focal
#' # factor and .20 on a nonfocal factor; factor correlation .40.
#' Lambda <- cbind(F1 = rep(.70, 3), F2 = rep(.20, 3))
#' Phi <- matrix(c(1, .40, .40, 1), 2, 2)
#' Theta <- diag(1 - rowSums((Lambda %*% Phi) * Lambda))
#' round(score_quantities(Lambda, Phi, Theta, w = c(1, 1, 1), focal = 1), 3)
#' # rho_CF = .843, D_F = .644, R_SF2 = .799, T_F = .804
#'
#' @export
score_quantities <- function(Lambda, Phi, Theta, w, focal) {

  inp <- .check_model_matrices(Lambda, Phi, Theta, w)
  Lambda <- inp$Lambda
  Phi <- inp$Phi
  Theta <- inp$Theta
  w <- inp$w
  focal <- .resolve_focal(focal, Lambda)

  Sigma <- Lambda %*% Phi %*% t(Lambda) + Theta

  total <- as.numeric(t(w) %*% Sigma %*% w)
  if (!is.finite(total) || total <= 0) {
    stop("The specified score has zero or negative model-implied variance.",
         call. = FALSE)
  }

  common <- as.numeric(t(w) %*% Lambda %*% Phi %*% t(Lambda) %*% w)
  thetaS <- as.numeric(t(w) %*% Theta %*% w)

  cvec <- as.numeric(t(Lambda) %*% w)
  a_f <- cvec[focal]
  phi_ff <- Phi[focal, focal]

  rho_CF <- common / total
  D_F <- (a_f^2 * phi_ff) / total

  cov_SF <- as.numeric((Phi %*% cvec)[focal])
  R_SF2 <- cov_SF^2 / (total * phi_ff)

  T_F <- (a_f^2 * phi_ff) / (a_f^2 * phi_ff + thetaS)

  M <- Phi %*% t(Lambda) %*% solve(Sigma) %*% Lambda %*% Phi
  FD2 <- M[focal, focal] / phi_ff
  FD <- sqrt(FD2)

  c(
    rho_CF = rho_CF,
    D_F = D_F,
    R_SF2 = R_SF2,
    T_F = T_F,
    FD = FD,
    FD2 = FD2,
    total_variance = total,
    uniqueness_variance = thetaS
  )
}


#' Coefficient alpha from a covariance matrix
#'
#' @description
#' Coefficient alpha for the unit-weighted sum of \eqn{k} items,
#' \eqn{\alpha = [k/(k-1)]\{1 - tr(\Sigma_S) / 1'\Sigma_S 1\}}
#' (Supplemental Section S1.13). Supplying a correlation matrix gives
#' standardized alpha, which is the version reported in Table 4 of the paper
#' because the scores there are sums of standardized indicators.
#'
#' @param Sigma_score Covariance (or correlation) matrix of the scored items
#'   only.
#'
#' @return A single number.
#'
#' @examples
#' R <- matrix(.5, 4, 4); diag(R) <- 1
#' alpha_from_cov(R)
#'
#' @export
alpha_from_cov <- function(Sigma_score) {

  Sigma_score <- as.matrix(Sigma_score)
  if (nrow(Sigma_score) != ncol(Sigma_score)) {
    stop("'Sigma_score' must be a square matrix.", call. = FALSE)
  }

  k <- nrow(Sigma_score)
  if (k < 2) {
    return(NA_real_)
  }

  k / (k - 1) * (1 - sum(diag(Sigma_score)) / sum(Sigma_score))
}


#' Conventional CFA omega for a target-item score
#'
#' @description
#' \eqn{\omega_{CFA}(S) = (w'\lambda_f)^2\phi_{ff} / [(w'\lambda_f)^2\phi_{ff}
#' + w'\Theta w]} (Supplemental Section S1.13).
#'
#' Under a correctly specified independent-clusters CFA this is the
#' common-factor reliability of the score, \eqn{\rho_{CF}(S)}. The algebra is
#' the same as \eqn{T_F}, but the interpretation is not: when the scored
#' items also load on other factors, this expression sets those pathways
#' aside and is no longer the reliability of the score.
#'
#' @param lambda_f Loadings of the scored items on the focal factor.
#' @param phi_ff Variance of the focal factor.
#' @param Theta Residual covariance matrix of the scored items (a vector is
#'   treated as the diagonal of a diagonal matrix).
#' @param w Scoring weights for the scored items; unit weights by default.
#'
#' @return A single number.
#'
#' @examples
#' # Simple-structure reference in Supplemental Section S8.3: five loadings
#' # of .80 and uniquenesses of .36 give omega = .899
#' omega_cfa(rep(.80, 5), 1, diag(.36, 5))
#'
#' @export
omega_cfa <- function(lambda_f, phi_ff, Theta,
                      w = rep(1, length(lambda_f))) {

  lambda_f <- as.numeric(lambda_f)
  w <- as.numeric(w)
  if (is.null(dim(Theta))) {
    Theta <- diag(as.numeric(Theta), nrow = length(Theta))
  }
  Theta <- as.matrix(Theta)
  if (length(w) != length(lambda_f) || nrow(Theta) != length(lambda_f) ||
      ncol(Theta) != length(lambda_f)) {
    stop("'lambda_f', 'w', and 'Theta' must refer to the same items.",
         call. = FALSE)
  }

  a_f <- sum(w * lambda_f)
  focal_var <- a_f^2 * phi_ff
  unique_var <- as.numeric(t(w) %*% Theta %*% w)

  focal_var / (focal_var + unique_var)
}


#' Pratt-type allocation of modeled common-factor variance
#'
#' @description
#' \eqn{P_f = c_f (\Phi c)_f / V_S} for every factor, where
#' \eqn{c = \Lambda'w} (Supplemental Sections S1.7 and S4.2). The allocations
#' sum to \eqn{\rho_{CF}(S)}.
#'
#' This is an additive allocation obtained by imposing an attribution
#' convention. It does not reveal factor ownership of the shared covariance,
#' it can be negative under suppression, and it depends on the factor
#' orientation. The paper uses it as an illustration only; it is not one of
#' the principal quantities.
#'
#' @inheritParams score_quantities
#'
#' @return A numeric vector with one allocation per factor.
#'
#' @examples
#' Lambda <- cbind(F1 = rep(.70, 3), F2 = rep(.20, 3))
#' Phi <- matrix(c(1, .40, .40, 1), 2, 2)
#' Theta <- diag(1 - rowSums((Lambda %*% Phi) * Lambda))
#' p <- pratt_allocation(Lambda, Phi, Theta, w = c(1, 1, 1))
#' round(p, 3)       # .717 and .126
#' round(sum(p), 3)  # .843 = rho_CF
#'
#' @export
pratt_allocation <- function(Lambda, Phi, Theta, w) {

  inp <- .check_model_matrices(Lambda, Phi, Theta, w)
  Sigma <- inp$Lambda %*% inp$Phi %*% t(inp$Lambda) + inp$Theta
  total <- as.numeric(t(inp$w) %*% Sigma %*% inp$w)
  cvec <- as.numeric(t(inp$Lambda) %*% inp$w)

  out <- cvec * as.numeric(inp$Phi %*% cvec) / total
  names(out) <- colnames(inp$Lambda)
  out
}


#' Internal computational checks
#'
#' @description
#' Verifies the two identities that every correct implementation must
#' satisfy (Supplemental Section S6.4):
#' \eqn{T_F = D_F / [D_F + 1 - \rho_{CF}(S)]} and \eqn{R^2_{SF} \le FD^2}.
#' It also reports whether \eqn{D_F} exceeds 1, which is admissible under
#' suppression and signals that \eqn{D_F} must not be read as a proportion.
#'
#' These are checks on the arithmetic. They are not quality thresholds: the
#' paper does not propose cut-offs for any of the quantities.
#'
#' @param x Output of [score_quantities()], or a data frame with columns
#'   `rho_CF`, `D_F`, `R_SF2`, `T_F`, and `FD2` (for example the
#'   `reliability` element returned by [esem_reliability()], or the output of
#'   [score_reliability()]). A result object from [cfa_reliability()] or
#'   [esem_reliability()] is also accepted.
#' @param tol Numerical tolerance.
#'
#' @return A data frame with logical columns `T_F_identity`,
#'   `R_SF2_le_FD2`, and `D_F_above_1`, one row per score. A warning is
#'   issued if an identity fails.
#'
#' @examples
#' Lambda <- cbind(F1 = rep(.70, 3), F2 = rep(.20, 3))
#' Phi <- matrix(c(1, .40, .40, 1), 2, 2)
#' Theta <- diag(1 - rowSums((Lambda %*% Phi) * Lambda))
#' check_quantities(score_quantities(Lambda, Phi, Theta, c(1, 1, 1), 1))
#'
#' @export
check_quantities <- function(x, tol = 1e-8) {

  if (inherits(x, c("cfa_reliability", "esem_reliability"))) {
    if (!isTRUE(x$converged)) {
      stop("Model did not converge", call. = FALSE)
    }
    x <- x$reliability
  }
  if (is.numeric(x) && is.null(dim(x))) {
    x <- as.data.frame(as.list(x))
  }
  need <- c("rho_CF", "D_F", "R_SF2", "T_F", "FD2")
  if (!is.data.frame(x) || !all(need %in% names(x))) {
    stop("'x' must contain: ", paste(need, collapse = ", "), call. = FALSE)
  }

  denom <- x$D_F + 1 - x$rho_CF
  out <- data.frame(
    T_F_identity = abs(x$T_F - x$D_F / denom) < tol,
    R_SF2_le_FD2 = x$R_SF2 <= x$FD2 + tol,
    D_F_above_1 = x$D_F > 1 + tol
  )
  label <- intersect(c("Score", "Factor"), names(x))
  if (length(label)) {
    out <- cbind(x[label[1]], out)
  }

  if (!all(out$T_F_identity, na.rm = TRUE)) {
    warning("T_F does not equal D_F / (D_F + 1 - rho_CF) for at least one ",
            "score.", call. = FALSE)
  }
  if (!all(out$R_SF2_le_FD2, na.rm = TRUE)) {
    warning("R_SF2 exceeds FD2 for at least one score.", call. = FALSE)
  }

  out
}


# ---- internal helpers --------------------------------------------------------

.check_model_matrices <- function(Lambda, Phi, Theta, w) {

  Lambda <- as.matrix(Lambda)
  Phi <- as.matrix(Phi)
  p <- nrow(Lambda)
  m <- ncol(Lambda)

  if (is.null(dim(Theta))) {
    if (length(Theta) != p) {
      stop("'Theta' must be a p x p matrix or a vector of length p.",
           call. = FALSE)
    }
    Theta <- diag(as.numeric(Theta), nrow = p)
  }
  Theta <- as.matrix(Theta)

  if (!is.numeric(Lambda) || !is.numeric(Phi) || !is.numeric(Theta)) {
    stop("'Lambda', 'Phi', and 'Theta' must be numeric.", call. = FALSE)
  }
  if (nrow(Phi) != m || ncol(Phi) != m) {
    stop("'Phi' must be an m x m matrix, where m = ncol(Lambda).",
         call. = FALSE)
  }
  if (nrow(Theta) != p || ncol(Theta) != p) {
    stop("'Theta' must be a p x p matrix, where p = nrow(Lambda).",
         call. = FALSE)
  }
  if (!is.numeric(w) || length(w) != p) {
    stop("'w' must be a numeric scoring vector with one weight per ",
         "indicator (length nrow(Lambda)).", call. = FALSE)
  }
  if (anyNA(Lambda) || anyNA(Phi) || anyNA(Theta) || anyNA(w)) {
    stop("Missing values are not allowed in 'Lambda', 'Phi', 'Theta', or ",
         "'w'.", call. = FALSE)
  }

  list(Lambda = Lambda, Phi = Phi, Theta = Theta, w = as.numeric(w))
}


.resolve_focal <- function(focal, Lambda) {

  if (length(focal) != 1L) {
    stop("'focal' must identify exactly one factor.", call. = FALSE)
  }
  if (is.character(focal)) {
    idx <- match(focal, colnames(Lambda))
    if (is.na(idx)) {
      stop("Focal factor '", focal, "' is not a column name of 'Lambda'.",
           call. = FALSE)
    }
    return(idx)
  }
  if (!is.numeric(focal) || focal < 1 || focal > ncol(Lambda) ||
      focal != round(focal)) {
    stop("'focal' must be a column index of 'Lambda' or a column name.",
         call. = FALSE)
  }
  as.integer(focal)
}
