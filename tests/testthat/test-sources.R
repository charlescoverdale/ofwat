test_that("every source_id used in the data is documented", {
  src <- ofwat_sources()
  expect_false(anyDuplicated(src$source_id) > 0)
  used <- unique(c(ofwat_determinations()$source_id, ofwat_wacc()$source_id,
                   ofwat_companies(active = FALSE)$source_id,
                   ofwat_cost_panel()$source_id, ofwat_benchmark()$source_id,
                   ofwat_efficiency()$source_id))
  expect_true(all(used %in% src$source_id))
})

test_that("sources carry a URL, retrieval date, licence and checksum", {
  src <- ofwat_sources()
  expect_false(anyNA(src$url))
  expect_true(all(grepl("^https?://", src$url)))
  expect_false(anyNA(src$licence))
  expect_true(all(!is.na(as.Date(src$retrieved))))
  docs <- !is.na(src$sha256)
  expect_true(all(grepl("^[0-9a-f]{64}$", src$sha256[docs])))
})

test_that("dataset filter works", {
  expect_true(all(grepl("wacc", ofwat_sources("wacc")$datasets)))
  expect_equal(nrow(ofwat_sources("cost_panel")), 4)
  expect_equal(ofwat_sources("WACC"), ofwat_sources("wacc"))
  expect_error(ofwat_sources("nope"), "dataset")
  expect_error(ofwat_sources(NA), "dataset")
})
