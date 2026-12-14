# Numbers in these tests are the values printed in Marsh, Guo, & Olvera
# Astivia (2026), main text and Supplemental Materials.

worked <- function() {
  Lambda <- cbind(F1 = rep(.70, 3), F2 = rep(.20, 3))
  Phi <- matrix(c(1, .40, .40, 1), 2, 2)
  Theta <- diag(1 - rowSums((Lambda %*% Phi) * Lambda))
  list(Lambda = Lambda, Phi = Phi, Theta = Theta, w = rep(1, 3))
}

test_that("score_quantities() keeps the interface of Supplemental S4.5", {
  expect_identical(names(formals(score_quantities)),
                   c("Lambda", "Phi", "Theta", "w", "focal"))
  m <- worked()
  q <- score_quantities(m$Lambda, m$Phi, m$Theta, m$w, 1)
  expect_named(q, c("rho_CF", "D_F", "R_SF2", "T_F", "FD", "FD2",
                    "total_variance", "uniqueness_variance"))
})

test_that("worked two-factor illustration reproduces Table 2", {
  m <- worked()
  q <- score_quantities(m$Lambda, m$Phi, m$Theta, m$w, 1)
  expect_equal(q[["total_variance"]], 6.852)
  expect_equal(q[["uniqueness_variance"]], 1.074)
  expect_equal(round(q[["rho_CF"]], 3), .843)
  expect_equal(round(q[["D_F"]], 3), .644)
  expect_equal(round(q[["R_SF2"]], 3), .799)
  expect_equal(round(q[["T_F"]], 3), .804)

  # focal factor by name, uniquenesses as a vector
  q2 <- score_quantities(m$Lambda, m$Phi, diag(m$Theta), m$w, "F1")
  expect_equal(q2, q)

  ex <- worked_example()
  expect_equal(ex$decomposition$Variance,
               c(4.410, .360, 1.008, 5.778, 1.074, 6.852))
  expect_equal(round(ex$decomposition$Ratio, 3),
               c(.644, .053, .147, .843, .157, 1))
  expect_equal(unname(round(ex$pratt, 3)), c(.717, .126))
  expect_equal(sum(ex$pratt), ex$quantities[["rho_CF"]])
})

test_that("one-factor case: all score-level quantities coincide", {
  lambda <- c(.5, .6, .7, .8)
  q <- score_quantities(matrix(lambda), matrix(1), diag(1 - lambda^2),
                        rep(1, 4), 1)
  expect_equal(q[["D_F"]], q[["rho_CF"]])
  expect_equal(q[["R_SF2"]], q[["rho_CF"]])
  expect_equal(q[["T_F"]], q[["rho_CF"]])
  expect_equal(q[["rho_CF"]], omega_cfa(lambda, 1, diag(1 - lambda^2)))
})

test_that("focal quantities are invariant to rescaling the focal factor", {
  m <- worked()
  k <- 2.5
  A <- diag(c(1 / k, 1))
  L2 <- m$Lambda %*% A
  P2 <- solve(A) %*% m$Phi %*% t(solve(A))
  q1 <- score_quantities(m$Lambda, m$Phi, m$Theta, m$w, 1)
  q2 <- score_quantities(L2, P2, m$Theta, m$w, 1)
  expect_equal(q2, q1)
})

test_that("suppression boundary: D_F = 3.333 with R_SF2 = .033 (S4.4)", {
  # S = F1 - F2 + e, Corr(F1, F2) = .90, residual score variance .10
  q <- score_quantities(matrix(c(1, -1), 1), matrix(c(1, .9, .9, 1), 2),
                        matrix(.10), 1, 1)
  expect_equal(q[["total_variance"]], .30)
  expect_equal(round(q[["rho_CF"]], 3), .667)
  expect_equal(round(q[["D_F"]], 3), 3.333)
  expect_equal(round(q[["R_SF2"]], 3), .033)
  expect_equal(round(q[["T_F"]], 3), .909)
  expect_true(check_quantities(q)$D_F_above_1)
})

test_that("internal checks of S6.4 hold and are reported", {
  m <- worked()
  q <- score_quantities(m$Lambda, m$Phi, m$Theta, m$w, 1)
  chk <- check_quantities(q)
  expect_true(chk$T_F_identity)
  expect_true(chk$R_SF2_le_FD2)
  expect_false(chk$D_F_above_1)

  bad <- q
  bad[["T_F"]] <- .5
  expect_warning(check_quantities(bad), "T_F")
  bad <- q
  bad[["FD2"]] <- .1
  expect_warning(check_quantities(bad), "FD2")
})

test_that("R_SF2 <= FD2 for arbitrary scores, with equality at regression weights", {
  pop <- build_panel_b("heterogeneous")
  set.seed(1)
  for (i in 1:20) {
    w <- rnorm(12)
    q <- score_quantities(pop$Lambda, pop$Phi, pop$Theta, w, 2)
    expect_lte(q[["R_SF2"]], q[["FD2"]] + 1e-12)
  }
  w_reg <- solve(pop$Sigma, pop$Lambda %*% pop$Phi[, 2])
  q <- score_quantities(pop$Lambda, pop$Phi, pop$Theta, as.numeric(w_reg), 2)
  expect_equal(q[["R_SF2"]], q[["FD2"]])
})

test_that("alpha <= rho_CF under a correctly represented model (S1.14)", {
  for (pop in list(build_population(.2, .5), build_panel_b("mixed"),
                   build_fixed_uniqueness())) {
    w <- c(rep(1, 4), rep(0, 8))
    q <- score_quantities(pop$Lambda, pop$Phi, pop$Theta, w, 1)
    expect_lte(alpha_from_cov(pop$Sigma[1:4, 1:4]), q[["rho_CF"]] + 1e-12)
  }
})

test_that("alpha_from_cov() and omega_cfa() match their definitions", {
  R <- matrix(.5, 4, 4)
  diag(R) <- 1
  expect_equal(alpha_from_cov(R), 4 * .5 / (1 + 3 * .5))
  expect_true(is.na(alpha_from_cov(matrix(1))))
  expect_equal(round(omega_cfa(rep(.80, 5), 1, diag(.36, 5)), 3), .899)
  expect_equal(omega_cfa(rep(.80, 5), 1, rep(.36, 5)),
               omega_cfa(rep(.80, 5), 1, diag(.36, 5)))
})

test_that("inputs are validated", {
  m <- worked()
  expect_error(score_quantities(m$Lambda, m$Phi, m$Theta, c(1, 1), 1), "'w'")
  expect_error(score_quantities(m$Lambda, diag(3), m$Theta, m$w, 1), "'Phi'")
  expect_error(score_quantities(m$Lambda, m$Phi, diag(2), m$w, 1), "'Theta'")
  expect_error(score_quantities(m$Lambda, m$Phi, m$Theta, m$w, 3), "'focal'")
  expect_error(score_quantities(m$Lambda, m$Phi, m$Theta, m$w, "Fx"),
               "not a column name")
  expect_error(score_quantities(m$Lambda, m$Phi, m$Theta, rep(0, 3), 1),
               "variance")
})
