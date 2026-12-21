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

test_that("former companies point to a current successor", {
  all <- ofwat_companies(active = FALSE)
  old <- all[!all$active, ]
  expect_true("BRL" %in% old$code)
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
  expect_error(ofwat_companies(active = NA), "active")
  expect_error(ofwat_companies("XXX"), "Unknown")
})
