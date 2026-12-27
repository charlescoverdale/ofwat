# The cost model panel of an area, one row per company and year and one
# column per variable.
panel_wide <- function(area) {
  p <- ofwat_cost_panel(area, period = "actual")
  w <- stats::reshape(p[, c("company", "year", "variable", "value")],
                      idvar = c("company", "year"), timevar = "variable", direction = "wide")
  names(w) <- sub("^value\\.", "", names(w))
  w
}

# Random effects as in Stata's xtreg, re (Swamy-Arora, harmonic mean of
# group sizes, degrees of freedom from the rank of each regression).
re_fit <- function(y, X, g) {
  X <- cbind(`(Intercept)` = 1, X)
  gm <- function(v) stats::ave(v, g)
  size <- table(g)
  n <- length(size)
  Xw <- apply(X[, -1, drop = FALSE], 2, function(v) v - gm(v))
  within <- stats::lm.fit(Xw, y - gm(y))
  se2 <- sum(within$residuals^2) / (length(y) - n - within$rank)
  first <- !duplicated(g)
  between <- stats::lm.fit(apply(X, 2, gm)[first, , drop = FALSE], gm(y)[first])
  su2 <- max(sum(between$residuals^2) / (n - between$rank) - se2 * mean(1 / size), 0)
  theta <- 1 - sqrt(se2 / (as.vector(size[g]) * su2 + se2))
  stats::lm.fit(X - theta * apply(X, 2, gm), y - theta * gm(y))$coefficients
}

# What a model explains, in levels: "x" or "x per household".
model_cost <- function(b, w) {
  y <- w[[sub(" .*", "", b$dependent[1])]]
  if (b$area[1] == "retail") y * 1000 / w$hh_t else y
}
