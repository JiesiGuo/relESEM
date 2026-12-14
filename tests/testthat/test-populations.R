# Known-population results: Table 3, Table S2A/S2B, Table S3, Table S3A,
# Supplemental S7 and S8 of Marsh, Guo, & Olvera Astivia (2026).

test_that("population builders reproduce Tables S2A and S2B", {
  theta_i <- function(k, r) build_population(k, r)$Theta[1, 1]
  expect_equal(theta_i(0, 0), .510)
  expect_equal(theta_i(.1, 0), .490)
  expect_equal(theta_i(.1, .3), .400)
  expect_equal(theta_i(.1, .5), .340)
  expect_equal(theta_i(.2, 0), .430)
  expect_equal(theta_i(.2, .3), .238)
  expect_equal(theta_i(.2, .5), .110)

  het <- build_panel_b("heterogeneous")
  expect_equal(unname(het$Lambda[1, ]), c(.70, .30, 0))
  expect_equal(unname(het$Lambda[5, ]), c(.30, .70, 0))
  expect_equal(unname(het$Lambda[10, ]), c(0, .30, .70))
  expect_equal(unname(round(diag(het$Theta)[1:4], 3)),
               c(.294, .294, .458, .458))

  mix <- build_panel_b("mixed")
  expect_equal(unname(mix$Lambda[2, ]), c(.70, -.20, .20))
  expect_equal(unname(round(diag(mix$Theta)[1:4], 3)),
               c(.454, .454, .496, .496))

  expect_equal(unname(diag(het$Sigma)), rep(1, 12))
  expect_equal(unname(diag(build_population(.2, .5)$Sigma)), rep(1, 12))

  fix <- build_fixed_uniqueness()
  w <- c(rep(1, 4), rep(0, 8))
  expect_equal(as.numeric(t(fix$Lambda) %*% w), c(2.80, .80, .80))
  q <- score_quantities(fix$Lambda, fix$Phi, fix$Theta, w, 1)
  expect_equal(q[["total_variance"]], 15.960)
  expect_equal(q[["uniqueness_variance"]], 1.720)
})

test_that("central result: same reliability, different focal quantities", {
  pop <- build_population(.20, .50)
  w <- c(rep(1, 4), rep(0, 8))

  gen <- score_quantities(pop$Lambda, pop$Phi, pop$Theta, w, 1)
  expect_equal(round(gen[c("rho_CF", "D_F", "R_SF2", "FD2")], 3),
               c(rho_CF = .970, D_F = .534, R_SF2 = .883, FD2 = .932))

  z <- target_rotate(pop$Lambda, pop$Phi, n_starts = 3)
  expect_lt(z$covariance_discrepancy, 1e-7)
  expect_lt(z$target_objective, 1e-8)
  expect_equal(round(z$Phi[1, 2], 3), .860)

  alt <- score_quantities(z$Lambda, z$Phi, pop$Theta, w, 1)
  expect_equal(alt[["rho_CF"]], gen[["rho_CF"]])
  expect_equal(round(alt[c("D_F", "R_SF2", "FD2")], 3),
               c(D_F = .970, R_SF2 = .970, FD2 = .973))
})

test_that("target_rotate() leaves the random-number stream untouched", {
  pop <- build_population(.10, .30)
  set.seed(99)
  expected <- runif(1)
  set.seed(99)
  target_rotate(pop$Lambda, pop$Phi, n_starts = 2)
  expect_identical(runif(1), expected)
})

test_that("target_rotate() accepts other designs through 'target'", {
  Lambda <- cbind(c(.7, .7, .7, .2, .2, .2), c(.2, .2, .2, .7, .7, .7))
  Phi <- matrix(c(1, .3, .3, 1), 2, 2)
  expect_error(target_rotate(Lambda, Phi), "12 x 3")
  target <- cbind(c(1, 1, 1, 0, 0, 0), c(0, 0, 0, 1, 1, 1))
  z <- target_rotate(Lambda, Phi, n_starts = 3, target = target)
  expect_lt(z$covariance_discrepancy, 1e-7)
  expect_lt(z$target_objective, 1e-8)
  expect_equal(z$Lambda[4:6, 1], rep(0, 3), tolerance = 1e-4)
})

test_that("population_results() reproduces Table 3, Table S3 and Table S3A", {
  skip_on_cran()
  tab <- population_results()
  expect_equal(nrow(tab), 12)

  r4 <- function(x) round(x, 4)

  # Table S3 (generating orientation), four decimals
  expect_equal(r4(tab$alpha),
               c(.7935, .7935, .7935, .8063, .8571, .8859, .8413, .9276,
                 .9700, .8530, .7858, .8922))
  expect_equal(r4(tab$omega_CFA),
               c(.7935, .7935, .7935, .8063, .8571, .8859, .8413, .9276,
                 .9700, .8522, .7859, .8922))
  expect_equal(r4(tab$rho_CF),
               c(.7935, .7935, .7935, .8063, .8571, .8859, .8413, .9276,
                 .9700, .8646, .8049, .8922))
  expect_equal(r4(tab$D_F),
               c(.7935, .7935, .7935, .7747, .7000, .6577, .7232, .5965,
                 .5341, .7061, .8049, .4912))
  expect_equal(r4(tab$R_SF2),
               c(.7935, .7935, .7935, .7747, .8251, .8591, .7232, .8185,
                 .8828, .8323, .8049, .8120))
  expect_equal(r4(tab$T_F),
               c(.7935, .7935, .7935, .8000, .8305, .8522, .8201, .8917,
                 .9469, .8390, .8049, .8201))
  expect_equal(r4(tab$FD),
               c(.8908, .8938, .8995, .8871, .9106, .9273, .8788, .9304,
                 .9656, .9235, .9070, .9042))
  expect_equal(r4(tab$FD2),
               c(.7935, .7989, .8092, .7870, .8292, .8598, .7723, .8657,
                 .9324, .8529, .8227, .8175))

  # Table 3, right-hand columns (target orientation), three decimals
  r3 <- function(x) round(x, 3)
  expect_equal(r3(tab$rho_star),
               c(0, .300, .500, .294, .580, .727, .561, .770, .860, .467,
                 .172, .860))
  expect_equal(r3(tab$D_F_target),
               c(.794, .794, .794, .806, .857, .886, .841, .928, .970, .771,
                 .768, .892))
  expect_equal(r3(tab$R_SF2_target),
               c(.794, .794, .794, .806, .857, .886, .841, .928, .970, .859,
                 .799, .892))
  expect_equal(r3(tab$FD2_target),
               c(.794, .799, .809, .811, .869, .901, .854, .936, .973, .873,
                 .814, .918))

  # Panel B, four decimals (Table S3A)
  expect_equal(r4(tab$D_F_target[10:11]), c(.7707, .7678))
  expect_equal(r4(tab$R_SF2_target[10:11]), c(.8589, .7991))
  expect_equal(r4(tab$FD2_target[10:11]), c(.8734, .8142))

  # Rotation diagnostics reported in Supplemental S4.6
  expect_equal(round(tab$target_objective[10:11], 5), c(.49837, .54574))
  expect_true(all(tab$target_objective[-(10:11)] < 1e-8))
  expect_true(all(tab$covariance_discrepancy < 1e-7))

  # Figure 1 draws from the same results
  pdf(NULL)
  on.exit(dev.off())
  expect_silent(plot_population_results(tab))
})

test_that("alpha_omega_reversal() reproduces Table S6", {
  tab <- alpha_omega_reversal()
  expect_equal(round(tab$Value, 3), c(.911, .911, .911, .911, .781, .692))
  expect_null(attr(tab, "multistart"))

  ms <- attr(alpha_omega_reversal(multistart = TRUE, n_start = 10),
             "multistart")
  expect_equal(round(ms$discrepancy_block_solution, 6), 2.668325)
  expect_equal(ms$discrepancy_range,
               rep(ms$discrepancy_block_solution, 2), tolerance = 1e-5)
  expect_equal(round(ms$omega_range, 4), c(.6923, .6923))
})

test_that("omega_collapse() reproduces Table S7", {
  tab <- omega_collapse()
  expect_equal(round(tab$Value, 3),
               c(.899, .191, .957, .914, .860, .909, .914))
  expect_equal(tab$Value[2], 36 / 188)
  expect_equal(tab$Value[4], 17 / 18.6)
  expect_equal(tab$Value[7], tab$Value[4])
})
