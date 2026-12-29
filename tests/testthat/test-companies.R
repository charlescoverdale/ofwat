test_that("the register lists the 16 current appointees", {
  co <- ofwat_companies()
  expect_s3_class(co, "data.frame")
  expect_equal(nrow(co), 16L)
  expect_setequal(co$code, c("AFW", "ANH", "HDD", "NES", "PRT", "SES", "SEW", "SRN",
                             "SSC", "SVE", "SWB", "TMS", "UUW", "WSH", "WSX", "YKY"))
  expect_equal(sum(co$type == "WaSC"), 11L)
  expect_equal(sum(co$type == "WoC"), 5L)
  expect_false(anyDuplicated(co$code) > 0)
})

test_that("Bristol Water is the one former company, with its successor", {
  all <- ofwat_companies(active = FALSE)
  old <- all[!all$active, ]
  expect_equal(old$code, "BRL")
  expect_equal(old$successor, "SWB")
  expect_true(all(old$successor %in% all$code))
  expect_true(all(is.na(all$successor[all$active])))
})

test_that("codes and types are sourced", {
  all <- ofwat_companies(active = FALSE)
  expect_false(anyNA(all$source_id))
  expect_false(anyNA(all$type))
  expect_true(all(all$type %in% c("WaSC", "WoC")))
})

test_that("company numbers keep their leading zeros", {
  co <- ofwat_companies(active = FALSE)
  expect_type(co$company_number, "character")
  expect_true(all(grepl("^[0-9]{8}$", co$company_number)))
  expect_equal(ofwat_companies("ANH")$company_number, "02366656")
  expect_equal(ofwat_companies("SWB")$company_number,
               co$company_number[co$code == "BRL"])
})

test_that("filters work", {
  expect_equal(ofwat_companies("anh")$code, "ANH")
  expect_true(all(ofwat_companies(type = "WoC")$type == "WoC"))
  expect_equal(ofwat_companies(factor(c("TMS", "ANH")))$code, c("ANH", "TMS"))
  expect_equal(ofwat_companies(" anh ")$code, "ANH")
  expect_error(ofwat_companies(character(0)), "is empty", class = "ofwat_bad_input")
})

test_that("bad arguments are errors", {
  expect_error(ofwat_companies(active = NA), "active")
  expect_error(ofwat_companies(active = "yes"), "active")
  expect_error(ofwat_companies("XXX"), "Unknown")
  expect_error(ofwat_companies(NA_character_), "missing")
  expect_error(ofwat_companies(1), "character")
  expect_error(ofwat_companies(type = "water"), "WaSC")
})

test_that("a former company is known, with a pointer to active = FALSE", {
  expect_message(b <- ofwat_companies("BRL"), "active = FALSE")
  expect_equal(nrow(b), 0)
  expect_message(b <- ofwat_companies(c("ANH", "BRL")), "BRL")
  expect_equal(b$code, "ANH")
  expect_no_message(ofwat_companies(c("ANH", "BRL"), active = FALSE))
})

test_that("pinned facts match Companies House and the companies' reports", {
  # Checked on 27 December 2026.
  num <- c(AFW = "02546950", ANH = "02366656", HDD = "03527628", NES = "02366703",
           PRT = "02536455", SES = "02447875", SEW = "02679874", SRN = "02366670",
           SSC = "02662742", SVE = "02366686", SWB = "02366665", TMS = "02366661",
           UUW = "02366678", WSH = "02366777", WSX = "02366648", YKY = "02366682")
  co <- ofwat_companies()
  expect_equal(stats::setNames(co$company_number, co$code)[names(num)], num)
  expect_match(co$owner[co$code == "SRN"], "Sandstone Bidco")
})
