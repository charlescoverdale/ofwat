test_that("ofwat_wacc returns the documented columns", {
  w <- ofwat_wacc()
  expect_named(w, c("review", "regulator", "decided_by", "company", "component",
                    "value", "basis", "source_id", "location", "notes"))
  expect_false(anyNA(w$value))
  expect_true(all(w$basis %in% c("RPI-real", "CPIH-real")))
})

test_that("the basis follows the review", {
  w <- ofwat_wacc()
  expect_true(all(w$basis[w$review %in% c("PR09", "PR14")] == "RPI-real"))
  expect_true(all(w$basis[w$review %in% c("PR19", "PR24")] == "CPIH-real"))
})

test_that("pinned allowed returns match the source tables", {
  appt <- ofwat_wacc(component = "wacc_appointee")
  get <- function(rev, by, co = NA) {
    appt$value[appt$review == rev & appt$decided_by == by &
                 (if (is.na(co)) is.na(appt$company) else appt$company %in% co)]
  }
  expect_equal(get("PR24", "CMA"), 0.042)   # CMA PR24 vol 4, Table 7.1
  expect_equal(get("PR24", "Ofwat"), 0.0403)
  expect_equal(get("PR19", "CMA"), 0.032)   # CMA PR19 final report, Table 9-37
  expect_equal(get("PR19", "Ofwat"), 0.0296)
  expect_equal(get("PR19", "CMA", "BRL"), 0.0337) # Table 13-5
  expect_equal(get("PR14", "Ofwat"), 0.0374) # Table 9-39
  expect_equal(get("PR14", "CMA", "BRL"), 0.0378) # CMA 2015, Table 10.4
  expect_equal(get("PR09", "Competition Commission", "BRL"), 0.05) # CC 2010, Table 1
})

test_that("wholesale WACC equals appointee WACC plus the retail adjustment", {
  w <- ofwat_wacc()
  key <- paste(w$review, w$decided_by, w$company)
  for (k in unique(key[w$component == "retail_margin_adjustment"])) {
    s <- w[key == k, ]
    expect_equal(s$value[s$component == "wacc_wholesale"],
                 s$value[s$component == "wacc_appointee"] +
                   s$value[s$component == "retail_margin_adjustment"],
                 tolerance = 1e-9, info = k)
  }
})

test_that("another company's name leads to the rows without one", {
  expect_message(w <- ofwat_wacc("PR24", company = "ANH"), "company = NA")
  expect_equal(nrow(w), 0)
  # Portsmouth got more than the sector at PR19, so the rows without a name are not its own
  expect_message(ofwat_wacc("PR19", company = "PRT"), "A few companies got more")
  expect_equal(unique(ofwat_wacc(company = "brl")$company), "BRL")
  expect_error(ofwat_wacc(company = "XXX"), "Unknown")
  expect_error(ofwat_wacc(component = "wacc"), "wacc_appointee")
  # PR09 has no value that applies beyond Bristol Water.
  expect_true(all(ofwat_wacc("PR09")$company == "BRL"))
})

test_that("components are unique within a decision", {
  w <- ofwat_wacc()
  key <- paste(w$review, w$decided_by, w$company, w$component, w$basis)
  expect_false(anyDuplicated(key) > 0)
})
