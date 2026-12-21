# Random effects as in Stata's xtreg, re (Swamy-Arora, harmonic mean of
# group sizes), the estimator Ofwat uses.
re_fit <- function(y, X, g) {
  X <- cbind(`(Intercept)` = 1, X)
  k <- ncol(X) - 1L; N <- length(y); n <- length(unique(g))
  gm <- function(v) stats::ave(v, g)
  Xw <- apply(X[, -1, drop = FALSE], 2, function(v) v - gm(v))
  se2 <- sum(stats::lm.fit(Xw, y - gm(y))$residuals^2) / (N - n - k)
  first <- !duplicated(g)
  eb <- stats::lm.fit(apply(X, 2, gm)[first, , drop = FALSE], gm(y)[first])$residuals
  Ti <- as.vector(table(g)[as.character(g)])
  su2 <- max(sum(eb^2) / (n - k - 1) - se2 * sum(1 / as.vector(table(g))) / n, 0)
  theta <- 1 - sqrt(se2 / (Ti * su2 + se2))
  stats::lm.fit(X - theta * apply(X, 2, gm), y - theta * gm(y))$coefficients
}

refit <- function(model) {
  b <- ofwat_benchmark(model = model)
  p <- ofwat_cost_panel(b$area[1], period = "actual")
  w <- stats::reshape(p[, c("company", "year", "variable", "value")],
                      idvar = c("company", "year"), timevar = "variable", direction = "wide")
  names(w) <- sub("^value\\.", "", names(w))
  y <- w[[b$dependent[1]]]
  vars <- setdiff(b$variable, "(Intercept)")
  ok <- !is.na(y) & stats::complete.cases(w[, vars, drop = FALSE])
  est <- re_fit(log(y[ok]), as.matrix(w[ok, vars, drop = FALSE]), w$company[ok])
  list(est = est, pub = stats::setNames(b$coefficient, b$variable)[names(est)])
}

test_that("ofwat_benchmark returns the documented columns", {
  b <- ofwat_benchmark()
  expect_named(b, c("area", "cost_group", "cost_group_name", "model", "weight",
                    "dependent", "variable", "description", "coefficient",
                    "sample", "reproduced", "source_id", "location"))
  expect_equal(length(unique(b$model)), 43)
  expect_false(anyNA(b$coefficient))
  expect_equal(sum(!b$reproduced[!duplicated(b$model)]), 6)
})

test_that("weights sum to one within each cost group", {
  b <- ofwat_benchmark()
  m <- b[!duplicated(b$model), ]
  expect_equal(as.vector(tapply(m$weight, paste(m$area, m$cost_group), sum)),
               rep(1, length(unique(paste(m$area, m$cost_group)))))
})

test_that("models re-estimate from the panel", {
  for (model in c("WRP1", "TWD3", "SWT1", "BR7")) {
    f <- refit(model)
    expect_lt(max(abs(f$est - f$pub) / pmax(1, abs(f$pub))), 1e-4)
  }
})

test_that("pinned coefficients match the base cost modelling appendix", {
  b <- ofwat_benchmark(model = "WRP1")
  expect_equal(round(b$coefficient[b$variable == "lnproperties"], 3), 1.103)
  expect_equal(round(b$coefficient[b$variable == "(Intercept)"], 3), -4.573)
})
