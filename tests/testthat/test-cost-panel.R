test_that("ofwat_cost_panel returns the documented columns", {
  p <- ofwat_cost_panel()
  expect_s3_class(p, "data.frame")
  expect_named(p, c("area", "company", "year", "variable", "role", "description",
                    "value", "unit", "period", "source_id"))
  expect_setequal(unique(p$area), c("water", "wastewater", "bioresources", "retail"))
  expect_true(all(p$role %in% c("cost", "driver", "level")))
  expect_true(all(p$period %in% c("actual", "forecast")))
  expect_false(anyNA(p$value))
  expect_false(anyNA(p$description))
  key <- paste(p$area, p$company, p$year, p$variable)
  expect_false(anyDuplicated(key) > 0)
})

test_that("costs are actual years only and forecasts start in 2024-25", {
  p <- ofwat_cost_panel()
  expect_true(all(p$period[p$role == "cost"] == "actual"))
  expect_true(all(p$year[p$period == "forecast"] >= "2024-25"))
  expect_true(all(p$year[p$period == "actual"] <= "2023-24"))
  expect_equal(min(p$year[p$area == "retail"]), "2013-14")
  expect_equal(min(p$year[p$area == "water"]), "2011-12")
})

test_that("filters work and reject unknown values", {
  p <- ofwat_cost_panel("bioresources", company = "ANH", variable = "realbotexbr")
  expect_equal(nrow(p), 13)
  expect_true(all(p$unit == "GBP m"))
  expect_error(ofwat_cost_panel("gas"), "Unknown")
})

test_that("bioresources unit cost is total cost over sludge", {
  p <- ofwat_cost_panel("bioresources", period = "actual")
  w <- stats::reshape(p[p$variable %in% c("realbotexbr", "realbotexbr_unit", "sludge"),
                        c("company", "year", "variable", "value")],
                      idvar = c("company", "year"), timevar = "variable", direction = "wide")
  expect_equal(w$value.realbotexbr / w$value.sludge, w$value.realbotexbr_unit)
})
