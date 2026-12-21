test_that("ofwat_efficiency returns the documented columns", {
  e <- ofwat_efficiency()
  expect_named(e, c("area", "level", "level_name", "company", "efficiency_score",
                    "catch_up", "location", "benchmark", "source_id"))
  expect_false(anyNA(e$efficiency_score))
  expect_true(all(is.na(e$benchmark[!e$catch_up])))
  expect_false(anyNA(e$benchmark[e$catch_up]))
})

test_that("the benchmark is the upper quartile of the triangulated scores", {
  e <- ofwat_efficiency(catch_up = TRUE)
  for (a in unique(e$area)) {
    x <- e[e$area == a, ]
    expect_equal(unique(x$benchmark),
                 stats::quantile(x$efficiency_score, 0.25, type = 7, names = FALSE))
  }
  expect_equal(round(unique(e$benchmark[e$area == "water"]), 5), 0.98666)
  expect_equal(nrow(e[e$area == "water", ]), 17)
  expect_equal(nrow(e[e$area == "wastewater", ]), 10)
})

test_that("catch_up is validated", {
  expect_error(ofwat_efficiency(catch_up = NA), "catch_up")
})
