# Empirical CFA-ESEM illustration with the Holzinger-Swineford data:
# Table 4 and Supplemental Tables S4A-S4C and S5 of Marsh, Guo, & Olvera
# Astivia (2026).

HS <- lavaan::HolzingerSwineford1939[, paste0("x", 1:9)]
factors <- list(
  Visual = c("x1", "x2", "x3"),
  Textual = c("x4", "x5", "x6"),
  Speed = c("x7", "x8", "x9")
)
cfa_res <- cfa_reliability(HS, factors)
esem_res <- esem_reliability(HS, factors)

# The manuscript computed Table 4 and the uniquenesses in Tables S4B/S4C from
# parameter matrices rounded to three decimals; the package uses unrounded
# estimates. Entries can therefore differ by one unit in the third decimal.
ms_tol <- .0011

# largest absolute difference from the published values
expect_close <- function(actual, expected, tol = ms_tol) {
  expect_lt(max(abs(unname(actual) - expected)), tol)
}

test_that("results carry their S3 class and print", {
  expect_s3_class(cfa_res, "cfa_reliability")
  expect_s3_class(esem_res, "esem_reliability")
  expect_output(print(cfa_res), "CFA MODEL RESULTS")
  expect_output(print(cfa_res), "omega_CFA = rho_CF = D_F = R_SF2 = T_F")
  expect_output(print(esem_res), "ESEM MODEL RESULTS")
  expect_output(print(esem_res), "R_SF2")
})

test_that("model fit matches Table 4, Panel A", {
  expect_equal(unname(round(unclass(cfa_res$fit_indices), 3)),
               c(.931, .896, .092, .065))
  expect_equal(unname(round(unclass(esem_res$fit_indices), 3)),
               c(.988, .963, .055, .017))
})

test_that("CFA solution matches Table S4B", {
  expect_close(cfa_res$loadings[cbind(1:9, rep(1:3, each = 3))],
               c(.772, .424, .581, .852, .855, .838, .570, .723, .665),
               tol = .00051)
  expect_equal(sum(cfa_res$loadings == 0), 18)
  expect_close(cfa_res$uniquenesses,
               c(.404, .820, .662, .274, .269, .298, .675, .477, .558))
  phi <- cfa_res$factor_correlations
  expect_close(c(phi[2, 1], phi[3, 1], phi[3, 2]), c(.459, .471, .283),
               tol = .00051)
})

test_that("target-rotated ESEM solution matches Table S4C", {
  expected <- rbind(
    c(.589, .174, .075), c(.510, .032, -.084), c(.676, -.089, .073),
    c(.020, .840, .008), c(-.068, .890, .004), c(.077, .805, -.005),
    c(-.229, .036, .736), c(.025, -.047, .732), c(.309, .017, .505)
  )
  expect_close(esem_res$loadings, expected, tol = .00051)
  expect_equal(colnames(esem_res$loadings), names(factors))
  expect_close(esem_res$uniquenesses,
               c(.513, .749, .543, .279, .243, .306, .502, .469, .543))
  phi <- esem_res$factor_correlations
  expect_close(c(phi[2, 1], phi[3, 1], phi[3, 2]), c(.340, .314, .260),
               tol = .00051)

  # standardized indicators: theta_i = 1 - lambda_i' Phi lambda_i (S6.7)
  L <- esem_res$loadings
  expect_equal(unname(esem_res$uniquenesses),
               unname(1 - rowSums((L %*% phi) * L)), tolerance = 1e-6)
})

test_that("the rotation target is partially specified", {
  tm <- esem_res$target_matrix
  expect_equal(dim(tm), c(9L, 3L))
  expect_true(all(is.na(tm[cbind(1:9, rep(1:3, each = 3))])))
  expect_equal(sum(tm == 0, na.rm = TRUE), 18)
})

test_that("score-level quantities match Table 4, Panel B and Table S5", {
  cmp <- compare_models(cfa_res, esem_res)
  expect_s3_class(cmp, "model_comparison")
  expect_output(print(cmp), "SAME SCORES")
  r <- cmp$reliability
  expect_equal(r$Factor, c("Visual", "Textual", "Speed"))

  expect_close(r$omega_CFA, c(.626, .885, .691))
  expect_close(r$rho_CF, c(.652, .887, .727))
  expect_close(r$D_F, c(.607, .879, .701))
  expect_close(r$R_SF2, c(.649, .887, .726))
  expect_close(r$T_F, c(.636, .886, .720))
  expect_close(r$FD, c(.839, .944, .860))
  expect_close(r$FD2, c(.704, .891, .740))
  # standardized alpha (the manuscript prints .689 for Speed; the value is
  # .6896)
  expect_close(r$alpha, c(.627, .885, .689))

  # unrounded values, to guard against regressions
  expect_equal(round(r$rho_CF, 4), c(.6525, .8869, .7274))
  expect_equal(round(r$D_F, 4), c(.6075, .8783, .7005))
  expect_equal(round(r$R_SF2, 4), c(.6491, .8868, .7255))
  expect_equal(round(r$FD2, 4), c(.7042, .8905, .7403))

  expect_equal(cmp$fit$Difference, cmp$fit$ESEM - cmp$fit$CFA)

  # relations stated in the paper
  expect_true(all(r$R_SF2 <= r$FD2))
  expect_true(all(r$D_F < r$rho_CF))
  chk <- check_quantities(esem_res)
  expect_true(all(chk$T_F_identity))
  expect_true(all(chk$R_SF2_le_FD2))
})

test_that("independent-clusters CFA: the score-level quantities coincide", {
  r <- cfa_res$reliability
  expect_equal(r$rho_CF, r$omega_CFA)
  expect_equal(r$D_F, r$omega_CFA)
  expect_equal(r$R_SF2, r$omega_CFA)
  expect_equal(r$T_F, r$omega_CFA)
  expect_true(all(r$FD2 >= r$R_SF2))
})

test_that("rho_CF does not depend on the rotation, focal quantities do", {
  esem_geomin <- suppressWarnings(
    esem_reliability(HS, factors, rotation = "geomin")
  )
  expect_null(esem_geomin$target_matrix)
  expect_equal(esem_geomin$reliability$rho_CF, esem_res$reliability$rho_CF,
               tolerance = 1e-4)
  expect_gt(max(abs(esem_geomin$reliability$D_F - esem_res$reliability$D_F)),
            .01)
  expect_warning(esem_reliability(HS, factors, rotation = "geomin"),
                 "not tied to the labels")
})

test_that("factor labels follow target_structure, whatever its order", {
  shuffled <- factors[c("Speed", "Visual", "Textual")]
  e2 <- esem_reliability(HS, shuffled)
  expect_equal(colnames(e2$loadings), names(shuffled))
  a <- e2$reliability[match(names(factors), e2$reliability$Factor), ]
  expect_equal(a$D_F, esem_res$reliability$D_F, tolerance = 1e-4)
  expect_equal(a$FD, esem_res$reliability$FD, tolerance = 1e-4)
})

test_that("score_reliability() works on any fitted lavaan model", {
  sr <- score_reliability(esem_res$model, factors)
  expect_equal(sr$rho_CF, esem_res$reliability$rho_CF)
  expect_named(sr, c("Score", "Focal", "alpha", "rho_CF", "D_F", "R_SF2",
                     "T_F", "FD", "FD2", "total_variance",
                     "uniqueness_variance"))

  # explicit weights and an explicit focal factor
  all9 <- score_reliability(esem_res$model,
                            list(All = stats::setNames(rep(1, 9),
                                                       paste0("x", 1:9))),
                            focal = "Visual")
  expect_equal(all9$Focal, "Visual")
  expect_gt(all9$rho_CF, all9$D_F)

  # averaging instead of summing leaves every ratio unchanged
  avg <- score_reliability(esem_res$model,
                           list(Visual = c(x1 = 1, x2 = 1, x3 = 1) / 3))
  expect_equal(avg$rho_CF, sr$rho_CF[1])
  expect_equal(avg$D_F, sr$D_F[1])
  expect_equal(avg$alpha, sr$alpha[1])

  # raw metric
  raw <- score_reliability(esem_res$model, factors, standardized = FALSE)
  S <- stats::cov(HS)
  expect_equal(raw$alpha[1], alpha_from_cov(S[1:3, 1:3]))
  expect_equal(raw$FD, sr$FD, tolerance = 1e-6)

  # bifactor model
  bf <- lavaan::cfa(
    "g =~ x1 + x2 + x3 + x4 + x5 + x6 + x7 + x8 + x9
     Textual =~ x4 + x5 + x6
     Speed =~ x7 + x8 + x9",
    data = HS, std.lv = TRUE, orthogonal = TRUE
  )
  b <- score_reliability(bf, list(Total = paste0("x", 1:9)), focal = "g")
  expect_equal(b$D_F, b$R_SF2)        # orthogonal factors
  expect_gt(b$rho_CF, b$D_F)

  expect_error(score_reliability(esem_res$model, list(Foo = c("x1", "x2"))),
               "Not a factor")
  expect_error(score_reliability(esem_res$model, list(Visual = c("x1", "zz"))),
               "not in the model")
  expect_error(score_reliability("nope", factors), "lavaan")
})

test_that("missing data are handled by lavaan as requested", {
  HM <- HS
  HM[cbind(c(1, 5, 9, 20, 33), c(1, 2, 4, 6, 9))] <- NA
  lw <- cfa_reliability(HM, factors)
  fi <- cfa_reliability(HM, factors, missing = "fiml")
  expect_equal(lavaan::lavInspect(lw$model, "nobs"), 296)
  expect_equal(lavaan::lavInspect(fi$model, "nobs"), 301)
  expect_false(anyNA(fi$reliability))
})

test_that("non-target items are modeled but not scored", {
  e <- esem_reliability(HS, factors[c("Visual", "Textual")],
                        non_target_items = c("x7", "x8", "x9"))
  expect_equal(nrow(e$loadings), 9)
  expect_equal(e$reliability$Factor, c("Visual", "Textual"))
  expect_true(all(is.na(e$target_matrix[c("x7", "x8", "x9"), ])))
  # labels stay with their designated items
  expect_gt(e$loadings["x4", "Textual"], e$loadings["x4", "Visual"])
  expect_gt(e$loadings["x1", "Visual"], e$loadings["x1", "Textual"])
})

test_that("helpers return consistent tables", {
  tab <- create_reliability_table(cfa_res, esem_res,
                                  model_names = c("CFA", "ESEM"), digits = 3)
  expect_equal(nrow(tab), 6)
  expect_named(tab, c("Model", "Factor", "alpha", "rho_CF", "D_F", "R_SF2",
                      "T_F", "FD", "FD2"))
  expect_error(create_reliability_table(cfa_res, model_names = c("a", "b")))

  ld <- extract_loadings(esem_res, cutoff = .1)
  expect_equal(dim(ld), c(9L, 4L))
  expect_equal(ld["x2", "Textual"], "")
  expect_equal(ld["x1", "Visual"], "0.589")

  base <- file.path(tempdir(), "relESEM_test.csv")
  expect_message(out <- export_results(esem_res, filename = base),
                 "exported")
  stem <- sub("\\.csv$", "", base)
  files <- paste0(stem, c("_fit.csv", "_reliability.csv",
                          "_correlations.csv", "_loadings.csv"))
  expect_true(all(file.exists(files)))
  expect_named(out, c("fit_indices", "reliability", "factor_correlations",
                      "loadings"))
  unlink(files)
})

test_that("input errors are informative", {
  expect_error(cfa_reliability(as.matrix(HS), factors), "data frame")
  expect_error(cfa_reliability(HS, list(c("x1", "x2", "x3"))), "named")
  expect_error(cfa_reliability(HS, list(A = c("x1", "nope"))), "not in the data")
  expect_error(esem_reliability(HS, list(A = c("x1", "x2", "x3"),
                                         B = c("x3", "x4", "x5"))),
               "only one factor")
  expect_error(compare_models(esem_res, cfa_res), "cfa_reliability")
})

test_that("empirical_illustration() returns the Table 4 comparison", {
  ill <- empirical_illustration()
  expect_named(ill, c("cfa", "esem", "comparison"))
  expect_equal(ill$comparison$reliability$rho_CF, esem_res$reliability$rho_CF,
               tolerance = 1e-5)
})
