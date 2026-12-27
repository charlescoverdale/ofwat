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
  # Orders under the Water Industry Act (SI 2000/969, 1031, 2630 and 2631).
  merged <- ofwat_company_events(event = "licence merger")
  expect_equal(merged$date[1:4], c(rep("2000-04-01", 3), "2000-10-01"))
  expect_true(any(grepl("The York Waterworks Limited", merged$companies)))
  # OFT decisions ME/2714/06 and ME/5254/11.
  bought <- ofwat_company_events(event = "acquisition")
  expect_equal(bought$date[bought$code == "SEW"], "2006-10-02")
  expect_equal(bought$date[bought$code == "SSC"], "2011-10-03")
})

test_that("a rename leads to the next name, down to today's", {
  # Each new name is the old name of the next change or the name now held.
  today <- ofwat_companies(active = FALSE)
  ren <- ofwat_company_events(event = "rename")
  parts <- strsplit(ren$companies, "; ", fixed = TRUE)
  expect_equal(lengths(parts), rep(2L, nrow(ren)))
  uuw <- ofwat_company_events("UUW", "rename")
  expect_equal(uuw$companies, c("North West Water Limited; United Utilities Water PLC",
                                "United Utilities Water PLC; United Utilities Water Limited"))
  expect_equal(today$legal_name[today$code == "UUW"], "United Utilities Water Limited")
})

test_that("filters validate their input", {
  expect_error(ofwat_company_events("XXX"), "Unknown")
  expect_error(ofwat_company_events(event = "merger"), "Unknown")
  expect_error(ofwat_company_events(code = 1), "character")
  expect_error(ofwat_company_events(NA_character_), "missing")
  expect_message(none <- ofwat_company_events("SES", event = "rename"), "SES")
  expect_equal(nrow(none), 0L)
  expect_equal(ofwat_company_events(factor("brl")), ofwat_company_events("BRL"))
})
