test_that("events are dated, typed and sourced", {
  ev <- ofwat_company_events()
  expect_s3_class(ev, "data.frame")
  expect_named(ev, c("date", "event", "code", "companies", "description", "source_url", "retrieved"))
  expect_false(anyNA(as.Date(ev$date)))
  expect_true(all(ev$event %in% c("licence merger", "licence variation", "rename", "acquisition")))
  expect_true(all(grepl("^https://", ev$source_url)))
  expect_false(is.unsorted(ev$date))
})

test_that("every event code is in the company register", {
  codes <- unlist(strsplit(ofwat_company_events()$code, "; ", fixed = TRUE))
  expect_true(all(codes %in% ofwat_companies(active = FALSE)$code))
})

test_that("known events are recorded", {
  bristol <- ofwat_company_events("BRL", event = "licence merger")
  expect_equal(bristol$date, "2023-02-01")
  expect_match(bristol$code, "SWB")
  hdd <- ofwat_company_events("hdd")
  expect_true("2018-07-01" %in% hdd$date)
  expect_equal(nrow(ofwat_company_events("SVE")), 1L)
})

test_that("filters validate their input", {
  expect_error(ofwat_company_events("XXX"), "Unknown")
  expect_error(ofwat_company_events(event = "merger"), "Unknown")
  expect_error(ofwat_company_events(code = 1), "character")
  expect_equal(nrow(ofwat_company_events("SES", event = "rename")), 0L)
})
