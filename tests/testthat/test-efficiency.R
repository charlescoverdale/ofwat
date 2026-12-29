test_that("ofwat_efficiency returns the documented columns", {
  e <- ofwat_efficiency()
  expect_named(e, c("area", "level", "level_name", "company", "period",
                    "efficiency_score", "catch_up", "location", "benchmark", "source_id"))
  expect_false(anyNA(e$efficiency_score))
  expect_true(all(is.na(e$benchmark[!e$catch_up])))
  expect_false(anyNA(e$benchmark[e$catch_up]))
})

test_that("scores cover the years in the workbooks' 'Controls' sheets", {
  e <- unique(ofwat_efficiency()[, c("area", "period")])
  expect_equal(e$period[e$area == "bioresources"], "2011-12 to 2023-24")
  expect_equal(e$period[e$area != "bioresources"], rep("2019-20 to 2023-24", 3))
})

test_that("every score follows from the panel, coefficients and weights", {
  # The help page describes how; this does what it says.
  for (area in unique(ofwat_efficiency()$area)) {
    w <- panel_wide(area)
    b <- ofwat_benchmark(area)
    groups <- unique(b$cost_group)
    modelled <- lapply(groups, function(g) {
      cost <- 0
      for (m in unique(b$model[b$cost_group == g])) {
        x <- b[b$model == m, ]
        design <- cbind(`(Intercept)` = 1, as.matrix(w[, setdiff(x$variable, "(Intercept)"), drop = FALSE]))
        cost <- cost + x$weight[1] * exp(drop(design[, x$variable] %*% x$coefficient))
      }
      if (area == "retail") cost * w$hh_t / 1000 else cost
    })
    names(modelled) <- groups
    actual <- lapply(groups, function(g) w[[sub(" .*", "", b$dependent[b$cost_group == g][1])]])
    names(actual) <- groups
    group_weight <- b$group_weight[match(groups, b$cost_group)]
    top <- intersect(groups, c("WW", "WWNP", "BR", "RTC"))
    bottom <- setdiff(groups, top)

    e <- ofwat_efficiency(area)
    years <- strsplit(e$period[1], " to ", fixed = TRUE)[[1]]
    use <- w$year >= years[1] & w$year <= years[2]
    for (level in unique(e$level)) {
      s <- e[e$level == level, ]
      if (level %in% groups) {
        num <- actual[[level]]
        den <- modelled[[level]]
      } else {
        num <- actual[[top]]
        den <- if (s$catch_up[1]) {
          Reduce(`+`, Map(`*`, group_weight, modelled))
        } else {
          Reduce(`+`, modelled[bottom])
        }
      }
      score <- tapply(num[use], w$company[use], sum) / tapply(den[use], w$company[use], sum)
      expect_equal(as.vector(score[s$company]), s$efficiency_score,
                   tolerance = 1e-10, info = paste(area, level))
    }
  }
})

test_that("the benchmark is the upper quartile of the triangulated scores", {
  e <- ofwat_efficiency(catch_up = TRUE)
  for (a in unique(e$area)) {
    x <- e[e$area == a, ]
    expect_equal(unique(x$benchmark),
                 stats::quantile(x$efficiency_score, 0.25, type = 7, names = FALSE))
  }
  # 'Controls' sheets, "Within sector catch-up - historical".
  b <- unique(e[, c("area", "benchmark")])
  expect_equal(round(stats::setNames(b$benchmark, b$area), 5)[
    c("water", "wastewater", "bioresources", "retail")],
    c(water = 0.98666, wastewater = 0.99407, bioresources = 0.92599, retail = 0.91716))
  expect_equal(nrow(e[e$area == "water", ]), 17)
  expect_equal(nrow(e[e$area == "wastewater", ]), 10)
})

test_that("a score's location names its own column of the workbook", {
  # 'Efficiency' sheets, headings two rows above the first company. In CA12 the
  # retail scores run from column C (RDC) to column G (Triangulated).
  e <- unique(ofwat_efficiency()[, c("area", "level", "location")])
  col <- sub(".*column ([A-Z]) .*", "\\1", e$location)
  expect_equal(stats::setNames(col, e$level)[e$area == "retail"],
               c(RDC = "C", ROC = "D", RDC_ROC = "E", RTC = "F", residential_retail = "G"))
  expect_equal(col[e$area == "water"], c("C", "D", "E", "H"))
  expect_equal(col[e$area == "wastewater"], c("C", "D", "E", "F", "G"))
  expect_equal(col[e$area == "bioresources"], "D")
})

test_that("arguments are checked", {
  expect_error(ofwat_efficiency(catch_up = NA), "catch_up")
  expect_error(ofwat_efficiency(catch_up = "yes"), "catch_up")
  expect_error(ofwat_efficiency(company = "XXX"), "Unknown")
  # Severn Trent is modelled with Hafren Dyfrdwy for wastewater, and SVT is a
  # code of the panel only.
  expect_message(e <- ofwat_efficiency("wastewater", company = "SVE"), "SVH")
  expect_equal(nrow(e), 0)
  expect_message(ofwat_efficiency(company = "SVT"), "SVT")
})
