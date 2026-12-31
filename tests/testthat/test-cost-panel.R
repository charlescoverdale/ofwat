test_that("ofwat_cost_panel returns the documented columns", {
  p <- ofwat_cost_panel()
  expect_s3_class(p, "data.frame")
  expect_named(p, c("area", "company", "year", "variable", "role", "description",
                    "value", "unit", "period", "source_id", "location"))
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
  expect_error(ofwat_cost_panel(variable = "cost"), "Unknown")
})

test_that("a known value is not called unknown because of another filter", {
  # Costs have no forecasts; SBB appears only in the retail forecasts.
  expect_message(p <- ofwat_cost_panel("water", variable = "realbotexww_plus",
                                       period = "forecast"), "No rows")
  expect_equal(nrow(p), 0)
  expect_named(p, names(ofwat_cost_panel("retail", company = "ANH")))
  expect_message(ofwat_cost_panel("water", company = "SBB"), "SBB")
  # Some of the values have rows: they come back, and the rest are named.
  expect_message(p <- ofwat_cost_panel("wastewater", company = c("ANH", "SVE")), "SVE")
  expect_equal(unique(p$company), "ANH")
})

test_that("pinned values match the workbooks", {
  # Read from the 'Costs' and 'Cost drivers' sheets with another tool.
  v <- function(area, company, year, variable) {
    p <- ofwat_cost_panel(area, company = company, variable = variable)
    p$value[p$year == year]
  }
  expect_equal(v("water", "ANH", "2023-24", "realbotexww_plus"), 345.1901277105757)
  expect_equal(v("water", "TMS", "2011-12", "realbotextwd_plus"), 443.123215033949)
  expect_equal(v("water", "TMS", "2011-12", "lnproperties"), 15.11199891348238)
  expect_equal(v("water", "ANH", "2023-24", "properties"), 2313356)
  expect_equal(v("retail", "ANH", "2023-24", "TC_tr"), 96.43769603439424)
  expect_equal(v("retail", "ANH", "2023-24", "rev_hh"), 378.2903847283439)
  expect_equal(v("retail", "ANH", "2023-24", "hh_t"), 2977.333)
  expect_equal(v("bioresources", "ANH", "2023-24", "realbotexbr_unit"), 0.7536813554157666)
  expect_equal(v("bioresources", "TMS", "2011-12", "sludge"), 380.708724493417)
})

test_that("logs and squared logs agree with the levels", {
  for (area in c("water", "wastewater", "bioresources", "retail")) {
    p <- ofwat_cost_panel(area)
    d <- unique(p[, c("variable", "role", "unit")])
    expect_true(all(d$unit[grepl("^ln.*[^0-9]$", d$variable)] == "log"))
    id <- paste(p$company, p$year)
    for (v in d$variable[d$unit == "log"]) {
      level <- p[p$variable == sub("^ln", "", v), ]
      lg <- p[p$variable == v, ]
      scale <- if (v == "lnhh_t") 1000 else 1
      x <- level$value[match(paste(lg$company, lg$year), paste(level$company, level$year))]
      expect_equal(log(x * scale), lg$value, tolerance = 1e-6, info = v)
    }
  }
})

test_that("bioresources unit cost is total cost over sludge", {
  p <- ofwat_cost_panel("bioresources", period = "actual")
  w <- stats::reshape(p[p$variable %in% c("realbotexbr", "realbotexbr_unit", "sludge"),
                        c("company", "year", "variable", "value")],
                      idvar = c("company", "year"), timevar = "variable", direction = "wide")
  expect_equal(w$value.realbotexbr / w$value.sludge, w$value.realbotexbr_unit)
})
