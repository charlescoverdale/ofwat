test_that("ofwat_benchmark returns the documented columns", {
  b <- ofwat_benchmark()
  expect_named(b, c("area", "cost_group", "cost_group_name", "group_weight", "model",
                    "weight", "dependent", "variable", "description", "coefficient",
                    "sample", "source_id", "location"))
  expect_equal(length(unique(b$model)), 43)
  expect_equal(nrow(unique(b[, c("model", "variable")])), nrow(b))
  expect_false(anyNA(b))
})

test_that("model weights sum to one within each cost group", {
  b <- ofwat_benchmark()
  m <- b[!duplicated(b$model), ]
  expect_equal(as.vector(tapply(m$weight, paste(m$area, m$cost_group), sum)),
               rep(1, length(unique(paste(m$area, m$cost_group)))))
})

test_that("group weights are those in the workbooks' 'Controls' sheets", {
  g <- unique(ofwat_benchmark()[, c("cost_group", "group_weight")])
  expect_equal(stats::setNames(g$group_weight, g$cost_group)[
    c("WRP", "TWD", "WW", "SWC", "SWT", "WWNP", "BR", "RDC", "ROC", "RTC")],
    c(WRP = 0.5, TWD = 0.5, WW = 0.5, SWC = 0.5, SWT = 0.5, WWNP = 0.5, BR = 1,
      RDC = 0.25, ROC = 0.25, RTC = 0.75))
})

test_that("all 43 models re-estimate from the panel", {
  for (area in unique(ofwat_benchmark()$area)) {
    w <- panel_wide(area)
    models <- ofwat_benchmark(area)
    for (m in unique(models$model)) {
      b <- models[models$model == m, ]
      vars <- setdiff(b$variable, "(Intercept)")
      y <- model_cost(b, w)
      ok <- !is.na(y) & stats::complete.cases(w[, vars, drop = FALSE])
      est <- re_fit(log(y[ok]), as.matrix(w[ok, vars, drop = FALSE]), w$company[ok])
      gap <- max(abs(est[b$variable] - b$coefficient) / pmax(1, abs(b$coefficient)))
      expect_lt(gap, 1e-4, label = paste("largest gap in model", m))
    }
  }
})

test_that("pinned coefficients match the base cost modelling appendix", {
  b <- ofwat_benchmark(model = "WRP1")
  expect_equal(round(b$coefficient[b$variable == "lnproperties"], 3), 1.103)
  expect_equal(round(b$coefficient[b$variable == "(Intercept)"], 3), -4.573)
})

test_that("a model asked for in the wrong area gives no rows and says so", {
  expect_message(b <- ofwat_benchmark("water", model = "BR7"), "BR7")
  expect_equal(nrow(b), 0)
  expect_error(ofwat_benchmark(model = "BR99"), "Unknown")
})
