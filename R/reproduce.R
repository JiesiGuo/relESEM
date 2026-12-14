#' Worked two-factor illustration (Table 2)
#'
#' @description
#' Reproduces Table 2 of Marsh, Guo, and Olvera Astivia (2026): one score,
#' four answers. The score is the unit-weighted sum of three standardized
#' indicators, each loading .70 on the focal factor and .20 on a correlated
#' nonfocal factor (factor correlation .40). The arguments let you vary the
#' illustration.
#'
#' @param target_loading Loading of every indicator on the focal factor.
#' @param cross_loading Loading of every indicator on the nonfocal factor.
#' @param rho Factor correlation.
#' @param n_items Number of indicators in the score.
#'
#' @return A list with
#'   \item{decomposition}{Panel A: the variance terms \eqn{a^2}, \eqn{b^2},
#'     \eqn{2ab\rho}, total modeled common-factor variance, uniqueness, and
#'     total score variance, with their ratios to total score variance.}
#'   \item{quantities}{Panel B: `rho_CF`, `D_F`, `R_SF2`, and `T_F`.}
#'   \item{pratt}{Pratt-type allocations for the focal and nonfocal factor
#'     (Supplemental Section S4.2); they sum to `rho_CF`.}
#'
#' @references
#' Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
#' reliability paradox: Separating score reliability, construct
#' representation, and factor recoverability. *Structural Equation Modeling: A
#' Multidisciplinary Journal*. Manuscript conditionally accepted for
#' publication.
#'
#' @examples
#' ex <- worked_example()
#' ex$decomposition
#' round(ex$quantities, 3)   # .843, .644, .799, .804
#' round(ex$pratt, 3)        # .717, .126
#'
#' @export
worked_example <- function(target_loading = .70, cross_loading = .20,
                           rho = .40, n_items = 3) {

  Lambda <- cbind(F1 = rep(target_loading, n_items),
                  F2 = rep(cross_loading, n_items))
  Phi <- matrix(c(1, rho, rho, 1), 2, 2,
                dimnames = list(c("F1", "F2"), c("F1", "F2")))
  Theta <- diag(1 - rowSums((Lambda %*% Phi) * Lambda), nrow = n_items)
  w <- rep(1, n_items)

  q <- score_quantities(Lambda, Phi, Theta, w, focal = 1)

  a <- n_items * target_loading
  b <- n_items * cross_loading
  variance <- c(a^2, b^2, 2 * a * b * rho, a^2 + b^2 + 2 * a * b * rho,
                q[["uniqueness_variance"]], q[["total_variance"]])

  decomposition <- data.frame(
    Term = c("Direct focal-factor variance",
             "Direct nonfocal-factor variance",
             "Shared focal-nonfocal covariance (unallocated)",
             "Total modeled common-factor variance",
             "Residual/uniqueness variance",
             "Total score variance"),
    Expression = c("a^2", "b^2", "2ab*rho", "a^2 + b^2 + 2ab*rho",
                   "theta_S", "a^2 + b^2 + 2ab*rho + theta_S"),
    Variance = variance,
    Ratio = variance / q[["total_variance"]],
    stringsAsFactors = FALSE
  )

  list(
    decomposition = decomposition,
    quantities = q[c("rho_CF", "D_F", "R_SF2", "T_F")],
    pratt = pratt_allocation(Lambda, Phi, Theta, w)
  )
}


#' Known-population results (Table 3, Table S3, Table S3A)
#'
#' @description
#' Reproduces the exact population quantities of Marsh, Guo, and Olvera
#' Astivia (2026) for the fixed four-item score of factor 1 in all twelve
#' conditions: the nine homogeneous cross-loading by factor-correlation
#' conditions (Panel A), the heterogeneous and mixed-sign conditions
#' (Panel B), and the fixed-uniqueness condition (Panel C).
#'
#' For each condition the function returns the common-factor reliability of
#' the score, the factor-specific quantities in the generating orientation,
#' and the same quantities in the alternative oblique target orientation
#' obtained with [target_rotate()]. `rho_CF` is identical in both
#' orientations; `D_F`, `R_SF2`, and `FD2` are not.
#'
#' @details
#' `alpha` is coefficient alpha of the four-item score. `omega_CFA` is
#' conventional CFA omega for that score from an independent-clusters CFA
#' fitted to the population covariance matrix (the pseudo-true parameters of
#' the restricted model). In the homogeneous and fixed-uniqueness conditions
#' the restricted model reproduces the covariance matrix exactly, so
#' `alpha = omega_CFA = rho_CF`.
#'
#' All values are exact population quantities; there is no sampling error.
#' The function takes a few seconds because of the multistart rotations.
#'
#' @param n_starts,seed Passed to [target_rotate()]. The defaults are the
#'   values used in the paper.
#' @param omega_CFA Logical. Compute the `omega_CFA` column? This fits twelve
#'   small models with lavaan.
#'
#' @return A data frame with one row per condition and the columns `Panel`,
#'   `Condition`, `kappa`, `rho`, `alpha`, `omega_CFA`, `rho_CF`, `D_F`,
#'   `R_SF2`, `T_F`, `FD`, `FD2` (generating orientation), `rho_star`,
#'   `D_F_target`, `R_SF2_target`, `FD2_target` (target orientation), and the
#'   rotation diagnostics `target_objective`, `n_converged`, and
#'   `covariance_discrepancy`. Values are not rounded.
#'
#' @references
#' Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
#' reliability paradox: Separating score reliability, construct
#' representation, and factor recoverability. *Structural Equation Modeling: A
#' Multidisciplinary Journal*. Manuscript conditionally accepted for
#' publication.
#'
#' @seealso [plot_population_results()] for Figure 1.
#'
#' @examples
#' \donttest{
#' tab <- population_results()
#' # Table 3
#' print(cbind(tab[2], round(tab[c("rho_CF", "D_F", "R_SF2", "FD2",
#'                               "rho_star", "D_F_target", "R_SF2_target",
#'                               "FD2_target")], 3)), row.names = FALSE)
#' }
#'
#' @export
population_results <- function(n_starts = 20L, seed = 26023L,
                               omega_CFA = TRUE) {

  conditions <- list()
  for (kappa in c(0, .10, .20)) {
    for (rho in c(0, .30, .50)) {
      conditions[[length(conditions) + 1L]] <- list(
        Panel = "A",
        Condition = sprintf("kappa = %.2f, rho = %.2f", kappa, rho),
        kappa = kappa, rho = rho,
        pop = build_population(kappa, rho)
      )
    }
  }
  conditions[[length(conditions) + 1L]] <- list(
    Panel = "B", Condition = "Heterogeneous positive",
    kappa = NA_real_, rho = .30, pop = build_panel_b("heterogeneous")
  )
  conditions[[length(conditions) + 1L]] <- list(
    Panel = "B", Condition = "Mixed-sign compensating",
    kappa = NA_real_, rho = .30, pop = build_panel_b("mixed")
  )
  conditions[[length(conditions) + 1L]] <- list(
    Panel = "C", Condition = "Fixed uniqueness (theta = .43)",
    kappa = .20, rho = .50, pop = build_fixed_uniqueness()
  )

  w <- c(rep(1, 4), rep(0, 8))

  rows <- lapply(conditions, function(cond) {
    pop <- cond$pop
    gen <- score_quantities(pop$Lambda, pop$Phi, pop$Theta, w, focal = 1)
    z <- target_rotate(pop$Lambda, pop$Phi, n_starts = n_starts, seed = seed)
    alt <- score_quantities(z$Lambda, z$Phi, pop$Theta, w, focal = 1)

    data.frame(
      Panel = cond$Panel,
      Condition = cond$Condition,
      kappa = cond$kappa,
      rho = cond$rho,
      alpha = alpha_from_cov(pop$Sigma[1:4, 1:4]),
      omega_CFA = if (omega_CFA) .population_cfa_omega(pop$Sigma) else NA_real_,
      rho_CF = gen[["rho_CF"]],
      D_F = gen[["D_F"]],
      R_SF2 = gen[["R_SF2"]],
      T_F = gen[["T_F"]],
      FD = gen[["FD"]],
      FD2 = gen[["FD2"]],
      rho_star = z$Phi[1, 2],
      D_F_target = alt[["D_F"]],
      R_SF2_target = alt[["R_SF2"]],
      FD2_target = alt[["FD2"]],
      target_objective = z$target_objective,
      n_converged = z$n_converged,
      covariance_discrepancy = z$covariance_discrepancy,
      stringsAsFactors = FALSE
    )
  })

  out <- do.call(rbind, rows)
  rownames(out) <- NULL
  out
}

# CFA omega of the factor-1 four-item score from an independent-clusters CFA
# fitted to a 12-indicator population covariance matrix.
.population_cfa_omega <- function(Sigma) {

  items <- rownames(Sigma)
  model <- paste(
    vapply(1:3, function(f) {
      paste0("F", f, " =~ ",
             paste(items[((f - 1) * 4 + 1):(f * 4)], collapse = " + "))
    }, character(1)),
    collapse = "\n"
  )
  fit <- lavaan::cfa(model, sample.cov = Sigma, sample.nobs = 1e6,
                     std.lv = TRUE, sample.cov.rescale = FALSE,
                     se = "none", test = "none", warn = FALSE)
  est <- lavaan::lavInspect(fit, "est")
  omega_cfa(est$lambda[1:4, 1], est$psi[1, 1], unclass(est$theta)[1:4, 1:4])
}


#' Figure 1: factor orientation changes focal quantities but not
#' common-factor reliability
#'
#' @description
#' Draws Figure 1 of Marsh, Guo, and Olvera Astivia (2026) from the exact
#' population results for the homogeneous \eqn{\kappa = .10} and
#' \eqn{\kappa = .20} conditions. Upper panels use the generating factor
#' orientation; lower panels use the oblique target-rotated, CFA-equivalent
#' orientation of the same covariance matrix. Within each column the score,
#' the covariance matrix, and the residual matrix are identical.
#'
#' @param results Output of [population_results()]. Computed if `NULL`.
#' @param ... Passed to [population_results()] when `results` is `NULL`.
#'
#' @return `results`, invisibly. Called for its side effect of drawing a
#'   2 x 2 figure with base graphics.
#'
#' @examples
#' \donttest{
#' plot_population_results()
#' }
#'
#' @export
plot_population_results <- function(results = NULL, ...) {

  if (is.null(results)) {
    results <- population_results(omega_CFA = FALSE, ...)
  }
  need <- c("Panel", "kappa", "rho", "rho_CF", "D_F", "R_SF2", "FD2",
            "D_F_target", "R_SF2_target", "FD2_target")
  if (!is.data.frame(results) || !all(need %in% names(results))) {
    stop("'results' must be the output of population_results()",
         call. = FALSE)
  }

  a <- results[results$Panel == "A", ]
  x_at <- c(0, .30, .50)
  x_lab <- c("0", ".30", ".50")
  ylim <- c(.46, 1.01)

  old_par <- graphics::par(mfrow = c(2, 2), mar = c(4.2, 4.2, 2.6, 1),
                           mgp = c(2.6, .8, 0))
  on.exit(graphics::par(old_par), add = TRUE)

  draw <- function(d, cols, labels, main) {
    graphics::plot(NA, xlim = c(-.02, .52), ylim = ylim, xaxt = "n",
                   las = 1, xlab = expression(
                     "Generating factor correlation, " * rho),
                   ylab = "Coefficient / squared association", main = main,
                   cex.main = 1)
    graphics::axis(1, at = x_at, labels = x_lab)
    graphics::abline(h = seq(.5, 1, .1), col = "grey88", lwd = .6)
    lty <- c(1, 2, 4, 3)[seq_along(cols)]
    pch <- c(16, 15, 17, 18)[seq_along(cols)]
    if (length(cols) == 3L) {
      lty <- c(1, 2, 3)
      pch <- c(16, 15, 18)
    }
    for (j in seq_along(cols)) {
      graphics::lines(d$rho, d[[cols[j]]], lty = lty[j], lwd = 2,
                      type = "b", pch = pch[j])
    }
    graphics::legend("bottomleft", legend = labels, lty = lty, pch = pch,
                     lwd = 2, bty = "n", cex = .85)
  }

  gen_labels <- c(expression(rho[CF](S)), expression(D[F]),
                  expression(R[SF]^2), expression(FD^2))
  alt_labels <- c(expression(rho[CF](S)),
                  expression(D[F] == R[SF]^2 * {phantom() == phantom()} *
                               rho[CF](S)),
                  expression(FD^2))

  for (orientation in c("gen", "alt")) {
    for (k in c(.10, .20)) {
      d <- a[abs(a$kappa - k) < 1e-8, ]
      d <- d[order(d$rho), ]
      kappa_label <- sub("^0", "", sprintf("%.2f", k))
      if (orientation == "gen") {
        draw(d, c("rho_CF", "D_F", "R_SF2", "FD2"), gen_labels,
             bquote(kappa == .(kappa_label) ~ "- Generating orientation"))
      } else {
        draw(d, c("rho_CF", "D_F_target", "FD2_target"), alt_labels,
             bquote(kappa == .(kappa_label) ~ "- Oblique target orientation"))
      }
    }
  }

  invisible(results)
}


#' When alpha exceeds CFA omega (Table S6)
#'
#' @description
#' Reproduces the exact population illustration in Supplemental Section S7
#' of Marsh, Guo, and Olvera Astivia (2026). Eight standardized indicators
#' load .60 on \eqn{F_1}; the first four load .60 and the last four -.60 on
#' an orthogonal \eqn{F_2}. For the eight-item sum the nonfocal loadings
#' cancel, so the correctly represented quantities coincide at .911, alpha is
#' .781, and omega from the misspecified one-factor CFA is only .692:
#' \eqn{\rho_{CF}(S) > \alpha > \omega_{CFA}}.
#'
#' The lesson is not that alpha beats omega. Coefficient orderings presume
#' that the score, the estimand, and the model representation are aligned.
#'
#' @param multistart Logical. Also run the dispersed multistart check of the
#'   population-ML one-factor solution described in Supplemental Section
#'   S7.5? This takes a few seconds.
#' @param n_start,seed Number of starts and random seed for the multistart
#'   check.
#'
#' @return A data frame with the columns `Quantity`, `Value`, and `Basis`.
#'   With `multistart = TRUE` it carries an attribute `"multistart"`: a list
#'   with the number of failed and converged starts, the range of the ML
#'   discrepancy, its closed-form value for the block-selection solutions,
#'   and the range of CFA omega across converged starts.
#'
#' @references
#' Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
#' reliability paradox: Separating score reliability, construct
#' representation, and factor recoverability. *Structural Equation Modeling: A
#' Multidisciplinary Journal*. Manuscript conditionally accepted for
#' publication.
#'
#' @examples
#' alpha_omega_reversal()
#'
#' @export
alpha_omega_reversal <- function(multistart = FALSE, n_start = 100L,
                                 seed = 12345L) {

  Lambda <- cbind(F1 = rep(.60, 8), F2 = c(rep(.60, 4), rep(-.60, 4)))
  Phi <- diag(2)
  Theta <- diag(.28, 8)
  Sigma <- Lambda %*% Phi %*% t(Lambda) + Theta
  w <- rep(1, 8)

  q <- score_quantities(Lambda, Phi, Theta, w, focal = 1)

  # Population-ML one-factor CFA: block-selection solution (S7.3)
  lambda_tilde <- c(rep(sqrt(.72), 4), rep(0, 4))
  theta_tilde <- c(rep(.28, 4), rep(1, 4))
  omega <- omega_cfa(lambda_tilde, 1, diag(theta_tilde))

  out <- data.frame(
    Quantity = c("rho_CF", "D_F", "R_SF2", "T_F", "alpha", "omega_CFA"),
    Value = c(q[["rho_CF"]], q[["D_F"]], q[["R_SF2"]], q[["T_F"]],
              alpha_from_cov(Sigma), omega),
    Basis = c(rep("Correct two-factor model", 4), "Population covariance",
              "Misspecified one-factor CFA"),
    stringsAsFactors = FALSE
  )

  if (multistart) {
    attr(out, "multistart") <- .alpha_omega_multistart(Sigma, n_start, seed)
  }

  out
}

.alpha_omega_multistart <- function(Sigma, n_start, seed) {

  if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) {
    old_seed <- get(".Random.seed", envir = globalenv(), inherits = FALSE)
    on.exit(assign(".Random.seed", old_seed, envir = globalenv()), add = TRUE)
  } else {
    on.exit(rm(list = ".Random.seed", envir = globalenv()), add = TRUE)
  }
  set.seed(seed)

  logdet <- function(A) as.numeric(determinant(A, logarithm = TRUE)$modulus)
  fml <- function(S, Shat) {
    logdet(Shat) + sum(diag(S %*% solve(Shat))) - logdet(S) - nrow(S)
  }
  obj <- function(par) {
    lambda <- par[1:8]
    theta <- exp(par[9:16])
    fml(Sigma, tcrossprod(lambda) + diag(theta))
  }

  fits <- vector("list", n_start)
  for (s in seq_len(n_start)) {
    lambda0 <- stats::rnorm(8, mean = 0, sd = .80)
    logtheta0 <- stats::rnorm(8, mean = log(.60), sd = .80)
    fits[[s]] <- tryCatch(
      stats::optim(c(lambda0, logtheta0), obj, method = "BFGS",
                   control = list(reltol = 1e-12, maxit = 10000)),
      error = function(e) list(error = conditionMessage(e))
    )
  }

  failed <- vapply(fits, function(x) !is.null(x$error), logical(1))
  ok <- fits[!failed]
  fvals <- vapply(ok, function(x) x$value, numeric(1))
  omega <- vapply(ok, function(x) {
    lambda <- x$par[1:8]
    theta <- exp(x$par[9:16])
    sum(lambda)^2 / (sum(lambda)^2 + sum(theta))
  }, numeric(1))

  list(
    n_start = n_start,
    failed_starts = which(failed),
    n_converged = sum(vapply(ok, function(x) x$convergence == 0L,
                             logical(1))),
    discrepancy_range = range(fvals),
    discrepancy_block_solution = -log(det(Sigma[1:4, 1:4])),
    omega_range = range(omega)
  )
}


#' Origin of the apparent omega collapse (Table S7)
#'
#' @description
#' Reconstructs the historical contrast discussed in the introduction and in
#' Supplemental Section S8 of Marsh, Guo, and Olvera Astivia (2026): a
#' "CFA omega" of .899 against an "ESEM omega" of .191. The population has
#' five orthogonal factors and 25 standardized indicators in five blocks,
#' with target loadings of .80 and cross-loadings of .10.
#'
#' The two numbers are not estimates of the same thing. The .191 is the
#' direct focal ratio \eqn{D_F} of the sum of *all 25* indicators, the .899
#' comes from a separate simple-structure population, and the common-factor
#' reliability of the intended five-item score in the multidimensional
#' population is .914.
#'
#' @return A data frame with the columns `Calculation`, `Target`, and
#'   `Value`.
#'
#' @references
#' Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
#' reliability paradox: Separating score reliability, construct
#' representation, and factor recoverability. *Structural Equation Modeling: A
#' Multidisciplinary Journal*. Manuscript conditionally accepted for
#' publication.
#'
#' @examples
#' omega_collapse()
#'
#' @export
omega_collapse <- function() {

  p <- 25
  m <- 5
  Lambda <- matrix(.10, p, m)
  for (f in 1:m) {
    Lambda[((f - 1) * 5 + 1):(f * 5), f] <- .80
  }
  Phi <- diag(m)
  Theta <- diag(.32, p)
  Sigma <- Lambda %*% Phi %*% t(Lambda) + Theta

  w_all <- rep(1, p)
  w_target <- c(rep(1, 5), rep(0, 20))

  q_all <- score_quantities(Lambda, Phi, Theta, w_all, focal = 1)
  q_target <- score_quantities(Lambda, Phi, Theta, w_target, focal = 1)

  # Covariance-equivalent independent-clusters CFA of the same population
  Lambda_cfa <- matrix(0, p, m)
  for (f in 1:m) {
    Lambda_cfa[((f - 1) * 5 + 1):(f * 5), f] <- sqrt(.68)
  }
  Phi_cfa <- matrix(.19 / .68, m, m)
  diag(Phi_cfa) <- 1
  Sigma_cfa <- Lambda_cfa %*% Phi_cfa %*% t(Lambda_cfa) + Theta
  stopifnot(max(abs(Sigma - Sigma_cfa)) < 1e-12)

  data.frame(
    Calculation = c(
      "Reference simple-structure CFA omega",
      "Historical 'full-pattern ESEM omega'",
      "All-item common-factor reliability",
      "Multidimensional score reliability",
      "Multidimensional direct focal ratio",
      "Optional target-restricted comparison",
      "Covariance-equivalent CFA omega"
    ),
    Target = c(
      "Designated five-item score; separate simple-structure population",
      "D_F of the sum of all 25 indicators",
      "rho_CF of the sum of all 25 indicators",
      "rho_CF of the designated five-item score",
      "D_F = R_SF2 of the designated five-item score (orthogonal factors)",
      "T_F of the designated five-item score",
      "Same multidimensional population, designated five items"
    ),
    Value = c(
      omega_cfa(rep(.80, 5), 1, diag(.36, 5)),
      q_all[["D_F"]],
      q_all[["rho_CF"]],
      q_target[["rho_CF"]],
      q_target[["D_F"]],
      q_target[["T_F"]],
      omega_cfa(Lambda_cfa[1:5, 1], 1, Theta[1:5, 1:5])
    ),
    stringsAsFactors = FALSE
  )
}


#' Empirical CFA-ESEM illustration (Table 4)
#'
#' @description
#' Reproduces the empirical illustration of Marsh, Guo, and Olvera Astivia
#' (2026) with the Holzinger-Swineford data distributed with lavaan
#' (N = 301): a three-factor independent-clusters CFA and a three-factor
#' target-rotated ESEM for nine indicators of Visual (x1-x3), Textual
#' (x4-x6), and Speed (x7-x9) abilities. The scores are unit-weighted sums of
#' the three standardized designated indicators.
#'
#' The package vignette walks through the same analysis step by step.
#'
#' @details
#' Small differences from the published values (about .001) are due to
#' rounding.
#'
#' @return A list with the elements `cfa` (from [cfa_reliability()]), `esem`
#'   (from [esem_reliability()]), and `comparison` (from [compare_models()];
#'   Table 4).
#'
#' @references
#' Marsh, H. W., Guo, J., & Olvera Astivia, O. L. (2026). Resolving the
#' reliability paradox: Separating score reliability, construct
#' representation, and factor recoverability. *Structural Equation Modeling: A
#' Multidisciplinary Journal*. Manuscript conditionally accepted for
#' publication.
#'
#' @examples
#' ill <- empirical_illustration()
#' ill$comparison
#'
#' @export
empirical_illustration <- function() {

  env <- new.env()
  utils::data("HolzingerSwineford1939", package = "lavaan", envir = env)
  HS <- env$HolzingerSwineford1939[, paste0("x", 1:9)]

  factors <- list(
    Visual = c("x1", "x2", "x3"),
    Textual = c("x4", "x5", "x6"),
    Speed = c("x7", "x8", "x9")
  )

  cfa_results <- cfa_reliability(HS, factors)
  esem_results <- esem_reliability(HS, factors)

  list(
    cfa = cfa_results,
    esem = esem_results,
    comparison = compare_models(cfa_results, esem_results)
  )
}
