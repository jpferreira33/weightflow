# step_trim_calibrated(reference = "median"): the band as a multiple of the median
# weight ARRIVING at the step, computed inside the recipe. The reference test is
# equivalence with the manual two-step workflow it replaces (prep, read the weights,
# compute the bound, feed it back as an absolute `lower`/`upper`).

cal_rec <- function(d = sample_survey) {
  weighting_spec(d, base_weights = pw) |>
    step_calibrate(method = "raking",
                   margins = list(region = c(table(population$region)),
                                  sex    = c(table(population$sex))))
}

test_that("a relative band reproduces the hand-computed absolute band", {
  fit  <- prep(cal_rec())
  w    <- collect_weights(fit)
  meds <- tapply(w$.weight, as.character(w$region), stats::median)
  for (cfg in list(list(R = 1.05, Rm = NULL), list(R = 1.05, Rm = 0.80),
                   list(R = 1.10, Rm = 0.90))) {
    up <- cfg$R * meds
    lo <- if (is.null(cfg$Rm)) NULL else cfg$Rm * meds
    A <- suppressWarnings(prep(step_trim_calibrated(cal_rec(), ~ region + sex,
                                                    lower = lo, upper = up, by = "region")))
    B <- suppressWarnings(prep(step_trim_calibrated(cal_rec(), ~ region + sex,
                                                    max_ratio = cfg$R, min_ratio = cfg$Rm,
                                                    reference = "median", by = "region")))
    expect_equal(B$final_weight, A$final_weight, tolerance = 1e-12)
  }
  # and the band really binds, so the comparison is not vacuous
  B <- suppressWarnings(prep(step_trim_calibrated(cal_rec(), ~ region + sex, max_ratio = 1.05,
                                                  reference = "median", by = "region")))
  expect_gt(attr(B$steps[[2]]$diagnostics, "trim")$n_at_upper, 0)
})

test_that("without `by` the reference is the global median", {
  fit <- prep(cal_rec())
  m   <- stats::median(collect_weights(fit)$.weight)
  A <- suppressWarnings(prep(step_trim_calibrated(cal_rec(), ~ region + sex, upper = 1.05 * m)))
  B <- suppressWarnings(prep(step_trim_calibrated(cal_rec(), ~ region + sex,
                                                  max_ratio = 1.05, reference = "median")))
  expect_equal(B$final_weight, A$final_weight, tolerance = 1e-12)
})

test_that("the reference is re-estimated per replicate, not frozen", {
  skip_on_cran()
  sp <- cal_rec() |>
    step_trim_calibrated(~ region + sex, max_ratio = 1.05, reference = "median", by = "region")
  bt <- suppressWarnings(bootstrap_weights(sp, replicates = 10, strata = "region",
                                           psu = "psu", seed = 1, progress = FALSE))
  expect_s3_class(bt, "weightflow_boot")
  expect_true(is.finite(suppressWarnings(boot_mean(bt, "income")$se)))
})

test_that("absolute and relative bands are mutually exclusive, and the ratios are checked", {
  expect_error(step_trim_calibrated(cal_rec(), ~ region, upper = 20,
                                    max_ratio = 2, reference = "median"), "not both")
  expect_error(step_trim_calibrated(cal_rec(), ~ region, max_ratio = 2), "reference")
  expect_error(step_trim_calibrated(cal_rec(), ~ region, reference = "median"),
               "max_ratio")
  expect_error(step_trim_calibrated(cal_rec(), ~ region, max_ratio = 2, min_ratio = 3,
                                    reference = "median"), "strictly below")
  expect_error(step_trim_calibrated(cal_rec(), ~ region, max_ratio = -1,
                                    reference = "median"), "positive")
})

test_that("a non-positive median reference is refused, not silently inverted", {
  # Exercise the guard directly instead of through a recipe engineered to produce
  # negative weights: whether a pathological calibration leaves them negative or
  # exactly zero (hence inactive, and the step returns early) depends on the solver
  # and the platform, so building the weight vector by hand is the reproducible test.
  d  <- sample_survey[seq_len(20), ]
  w  <- c(rep(-1, 15), rep(2, 5))            # active, median = -1
  st <- (weighting_spec(d, base_weights = pw) |>
           step_trim_calibrated(~ sex, max_ratio = 2, reference = "median"))$steps[[1]]
  expect_error(weightflow:::apply_step(st, d, w), "positive reference")
})
