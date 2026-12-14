#' Known-population specifications used in the paper
#'
#' @description
#' Builders for the exact population models behind Table 3 and Figure 1 of
#' Marsh, Guo, and Olvera Astivia (2026). These are the reference functions
#' printed in Supplemental Section S4.5. Every population has three
#' standardized factors and 12 indicators, four designated indicators per
#' factor, target loadings of .70, and uncorrelated residuals.
#'
#' * `build_population()` gives the homogeneous conditions of Panel A: every
#'   nontarget loading equals `cross` (\eqn{\kappa}) and every factor
#'   correlation equals `rho` (\eqn{\rho}). The paper crosses
#'   \eqn{\kappa \in \{0, .10, .20\}} with \eqn{\rho \in \{0, .30, .50\}}.
#'   Uniquenesses are \eqn{\theta_i = 1 - \lambda_i'\Phi\lambda_i}, so every
#'   indicator has unit variance.
#' * `build_panel_b()` gives the two Panel B conditions, which have no exact
#'   independent-clusters equivalent. All factor correlations are .30. In the
#'   `"heterogeneous"` condition the nontarget loading pairs within each
#'   block are (.30, 0), (0, .30), (.10, 0), (0, .10); in the `"mixed"`
#'   (mixed-sign compensating) condition they are (.20, -.20), (-.20, .20),
#'   (.10, -.10), (-.10, .10).
#' * `build_fixed_uniqueness()` gives the Panel C sensitivity condition:
#'   \eqn{\kappa = .20}, \eqn{\rho = .50}, and every uniqueness fixed at .43,
#'   so the indicators are no longer standardized.
#'
#' These are exact population quantities. Nothing is simulated and there is
#' no sampling error.
#'
#' @param cross Nontarget (cross-) loading \eqn{\kappa}.
#' @param rho Factor correlation \eqn{\rho}.
#' @param type `"heterogeneous"` or `"mixed"`.
#' @param theta Fixed uniqueness of every indicator.
#'
#' @return A list with the matrices `Lambda` (12 x 3), `Phi` (3 x 3), `Theta`
#'   (12 x 12), and the implied covariance matrix `Sigma`.
#'
#' @references
#' Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
#' reliability paradox: Separating score reliability, construct
#' representation, and factor recoverability. *Structural Equation Modeling: A
#' Multidisciplinary Journal*. Manuscript conditionally accepted for
#' publication.
#'
#' @seealso [population_results()] for the full table, [target_rotate()] for
#'   the alternative orientation.
#'
#' @examples
#' # Central condition of the paper: kappa = .20, rho = .50
#' pop <- build_population(cross = .20, rho = .50)
#' w <- c(rep(1, 4), rep(0, 8))   # the four designated indicators of factor 1
#' round(score_quantities(pop$Lambda, pop$Phi, pop$Theta, w, focal = 1), 3)
#' # rho_CF = .970, D_F = .534, R_SF2 = .883, FD2 = .932
#'
#' @name populations
NULL

#' @rdname populations
#' @export
build_population <- function(cross, rho) {

  Lambda <- matrix(0, 12, 3)

  for (f in 1:3) {
    idx <- ((f - 1) * 4 + 1):(f * 4)
    Lambda[idx, ] <- cross
    Lambda[idx, f] <- .70
  }

  Phi <- matrix(rho, 3, 3)
  diag(Phi) <- 1

  communality <- rowSums((Lambda %*% Phi) * Lambda)

  Theta <- diag(1 - communality)

  Sigma <- Lambda %*% Phi %*% t(Lambda) + Theta

  .label_population(list(
    Lambda = Lambda,
    Phi = Phi,
    Theta = Theta,
    Sigma = Sigma
  ))
}

#' @rdname populations
#' @export
build_panel_b <- function(type = c("heterogeneous", "mixed")) {

  type <- match.arg(type)

  pairs <- if (type == "heterogeneous") {
    rbind(
      c(.30, 0),
      c(0, .30),
      c(.10, 0),
      c(0, .10)
    )
  } else {
    rbind(
      c(.20, -.20),
      c(-.20, .20),
      c(.10, -.10),
      c(-.10, .10)
    )
  }

  Phi <- matrix(.30, 3, 3)
  diag(Phi) <- 1

  Lambda <- matrix(0, 12, 3)

  for (f in 1:3) {
    idx <- ((f - 1) * 4 + 1):(f * 4)
    nonfocal <- setdiff(1:3, f)
    Lambda[idx, f] <- .70
    Lambda[idx, nonfocal] <- pairs
  }

  communality <- rowSums((Lambda %*% Phi) * Lambda)

  Theta <- diag(1 - communality)

  Sigma <- Lambda %*% Phi %*% t(Lambda) + Theta

  .label_population(list(
    Lambda = Lambda,
    Phi = Phi,
    Theta = Theta,
    Sigma = Sigma
  ))
}

#' @rdname populations
#' @export
build_fixed_uniqueness <- function(cross = .20, rho = .50, theta = .43) {

  Lambda <- matrix(0, 12, 3)

  for (f in 1:3) {
    idx <- ((f - 1) * 4 + 1):(f * 4)
    Lambda[idx, ] <- cross
    Lambda[idx, f] <- .70
  }

  Phi <- matrix(rho, 3, 3)
  diag(Phi) <- 1

  Theta <- diag(rep(theta, 12))

  Sigma <- Lambda %*% Phi %*% t(Lambda) + Theta

  .label_population(list(
    Lambda = Lambda,
    Phi = Phi,
    Theta = Theta,
    Sigma = Sigma
  ))
}

.label_population <- function(pop) {
  items <- paste0("y", 1:12)
  factors <- paste0("F", 1:3)
  dimnames(pop$Lambda) <- list(items, factors)
  dimnames(pop$Phi) <- list(factors, factors)
  dimnames(pop$Theta) <- list(items, items)
  dimnames(pop$Sigma) <- list(items, items)
  pop
}


#' Alternative oblique target orientation of a population model
#'
#' @description
#' Re-expresses a factor model in the alternative oblique target orientation
#' used for the right-hand columns of Table 3 and for Table S3A. This is the
#' routine printed in Supplemental Section S4.6. It searches over nonsingular
#' linear transformations \eqn{A} of the factors
#' (\eqn{\Lambda^* = \Lambda A}, \eqn{\Phi^* = A^{-1}\Phi A^{-T}}),
#' standardizes the transformed factors, and minimizes the unweighted sum of
#' squared nontarget loadings, using several random starts.
#'
#' The transformation preserves \eqn{\Lambda\Phi\Lambda'}. With \eqn{\Theta}
#' held fixed, the covariance matrix of the indicators and the common-factor
#' reliability of any fixed score are therefore unchanged, while `D_F`,
#' `R_SF2`, and `FD` can change because the focal factor is redefined.
#'
#' @details
#' This is the specific criterion used for the population comparisons in the
#' paper. Target rotation in other software can use different
#' standardization, row weighting, or optimization conventions and need not
#' return the same coordinates. When reproducing results, record the
#' convergence code, the number of converged starts, the attained objective,
#' and the covariance-reconstruction discrepancy, all of which are returned.
#'
#' With the default `target = NULL` the function expects the design of the
#' paper (12 indicators, 3 factors, four designated indicators per factor in
#' consecutive blocks) and reproduces the published values. Supply `target`
#' to use the same criterion with another design.
#'
#' The random-number state of the session is restored on exit, so calling the
#' function does not disturb later random draws.
#'
#' @param Lambda Loading matrix in the starting (for example generating)
#'   orientation.
#' @param Phi Factor covariance matrix in the starting orientation.
#' @param n_starts Number of starting values (the first is the identity
#'   transformation).
#' @param seed Random seed for the remaining starting values.
#' @param target Optional \eqn{p \times m} matrix that designates the target
#'   loadings: zero (or `FALSE`) for nontarget loadings, which are minimized,
#'   and anything else (nonzero, `TRUE`, or `NA`) for target loadings, which
#'   are left free. The default reproduces the design of the paper.
#'
#' @return A list with the rotated `Lambda` and `Phi` (factors standardized),
#'   `target_objective` (the attained sum of squared nontarget loadings),
#'   `convergence` (the `optim()` code of the best start), `n_converged`,
#'   `covariance_discrepancy` (the largest absolute difference between the
#'   original and the reconstructed common-factor covariance matrix), and
#'   `par`.
#'
#' @references
#' Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
#' reliability paradox: Separating score reliability, construct
#' representation, and factor recoverability. *Structural Equation Modeling: A
#' Multidisciplinary Journal*. Manuscript conditionally accepted for
#' publication.
#'
#' @examples
#' pop <- build_population(cross = .20, rho = .50)
#' w <- c(rep(1, 4), rep(0, 8))
#' z <- target_rotate(pop$Lambda, pop$Phi, n_starts = 5)
#' z$Phi[1, 2]                       # factor correlation .860, not .500
#' round(score_quantities(z$Lambda, z$Phi, pop$Theta, w, focal = 1), 3)
#' # rho_CF is still .970, but D_F = R_SF2 = .970 and FD2 = .973
#'
#' @export
target_rotate <- function(Lambda, Phi, n_starts = 20L, seed = 26023L,
                          target = NULL) {

  Lambda <- as.matrix(Lambda)
  Phi <- as.matrix(Phi)
  m <- ncol(Lambda)
  p <- nrow(Lambda)

  if (is.null(target)) {
    if (m != 3L || p != 12L) {
      stop("With 'target = NULL', 'Lambda' must be the 12 x 3 design of the ",
           "paper. Supply 'target' for other designs.", call. = FALSE)
    }
    target <- matrix(0, p, m)
    for (f in 1:3) {
      target[((f - 1L) * 4L + 1L):(f * 4L), f] <- 1
    }
  }
  target <- as.matrix(target)
  if (nrow(target) != p || ncol(target) != m) {
    stop("'target' must have the same dimensions as 'Lambda'.", call. = FALSE)
  }
  nontarget <- !is.na(target) & target == 0
  n_starts <- as.integer(n_starts)
  if (n_starts < 1L) {
    stop("'n_starts' must be at least 1.", call. = FALSE)
  }

  # leave the caller's random-number stream as we found it
  if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) {
    old_seed <- get(".Random.seed", envir = globalenv(), inherits = FALSE)
    on.exit(assign(".Random.seed", old_seed, envir = globalenv()), add = TRUE)
  } else {
    on.exit(rm(list = ".Random.seed", envir = globalenv()), add = TRUE)
  }
  set.seed(seed)

  off <- row(diag(m)) != col(diag(m))
  n_par <- sum(off)

  rotate <- function(x) {
    A <- diag(m)
    A[off] <- x
    if (abs(det(A)) < 1e-8) return(NULL)
    IA <- solve(A)
    P <- IA %*% Phi %*% t(IA)
    if (min(eigen(P, symmetric = TRUE, only.values = TRUE)$values) <= 0) {
      return(NULL)
    }
    sc <- sqrt(diag(P))
    L <- Lambda %*% A %*% diag(sc, nrow = m)
    R <- P / outer(sc, sc)
    list(Lambda = L, Phi = R)
  }

  objective <- function(x) {
    z <- tryCatch(rotate(x), error = function(e) NULL)
    if (is.null(z)) return(1e6)
    sum(z$Lambda[nontarget]^2)
  }

  starts <- c(
    list(rep(0, n_par)),
    replicate(n_starts - 1L, stats::rnorm(n_par, sd = .3), simplify = FALSE)
  )

  fits <- lapply(starts, function(st) {
    stats::optim(st, objective, method = "BFGS",
                 control = list(maxit = 10000, reltol = 1e-12))
  })

  best <- fits[[which.min(vapply(fits, function(z) z$value, numeric(1)))]]

  z <- rotate(best$par)
  dimnames(z$Lambda) <- dimnames(Lambda)
  dimnames(z$Phi) <- dimnames(Phi)
  z$target_objective <- best$value
  z$convergence <- best$convergence
  z$n_converged <- sum(vapply(
    fits, function(q) q$convergence == 0L, logical(1)
  ))
  z$covariance_discrepancy <- max(abs(
    Lambda %*% Phi %*% t(Lambda) -
      z$Lambda %*% z$Phi %*% t(z$Lambda)
  ))
  z$par <- best$par
  z
}
