test_that("ofwat_determinations returns the documented columns", {
  d <- ofwat_determinations()
  expect_s3_class(d, "data.frame")
  expect_named(d, c("review", "regulator", "decided_by", "stage", "company",
                    "price_control", "metric", "period", "value", "unit",
                    "price_base", "source_id", "location", "notes"))
  expect_true(all(d$review %in% c("PR09", "PR14", "PR19", "PR24")))
  expect_true(all(d$decided_by %in% c("Ofwat", "CMA", "Competition Commission")))
  expect_true(all(d$company %in% ofwat_companies(active = FALSE)$code))
  expect_false(anyNA(d$value))
  expect_false(anyNA(d$source_id))
  expect_false(anyNA(d$location))
})

test_that("every row has a unique key", {
  d <- ofwat_determinations()
  key <- paste(d$review, d$decided_by, d$stage, d$company, d$price_control,
               d$metric, d$period)
  expect_false(anyDuplicated(key) > 0)
})

test_that("pinned values match the CMA documents", {
  pr24 <- ofwat_determinations("PR24", company = "ANH", metric = "allowed_revenue")
  appt <- pr24[pr24$price_control == "appointee", ]
  # CMA PR24 FD summary, Table 1.
  expect_equal(appt$value[appt$decided_by == "CMA"], 9797)
  # Ofwat's own figure (Key Dataset 2), which the CMA rounds to 9634.
  expect_equal(round(appt$value[appt$stage == "final_determination"], 1), 9634.4)
  # CMA PR24 FD volume 5, Table 13.3 (Southern totex).
  srn <- ofwat_determinations("PR24", company = "SRN", metric = "totex", decided_by = "CMA")
  expect_equal(srn$value, 8864)
  # CMA PR19 final report, Table 15-2 (Yorkshire totex).
  yky <- ofwat_determinations("PR19", company = "YKY", metric = "totex")
  expect_equal(yky$value[yky$decided_by == "Ofwat"], 4053)
  expect_equal(yky$value[yky$decided_by == "CMA"], 4211)
  # CMA Bristol Water 2015 report, Table 11.7.
  brl <- ofwat_determinations("PR14", company = "BRL", metric = "totex")
  expect_equal(brl$value[brl$decided_by == "CMA"], 428.6)
  # Competition Commission 2010 report, paragraph 12.8.
  k <- ofwat_determinations("PR09", metric = "k_factor")
  expect_equal(k$value, c(0.006, 0.039, 0.039, 0.039, 0.038))
})

test_that("the PR24 CMA revenue uplift matches the published total", {
  d <- ofwat_determinations("PR24", metric = "allowed_revenue")
  d <- d[d$price_control == "appointee", ]
  uplift <- sum(d$value[d$decided_by == "CMA"]) -
    sum(d$value[d$stage == "final_determination_updated"])
  expect_equal(uplift, 463)
})

test_that("PR14 Ofwat totex is the pre-menu baseline the CMA compared with", {
  # CMA Bristol Water 2015 report, Table 7.4 and Table 11.7.
  d <- ofwat_determinations("PR14", company = "BRL", decided_by = "Ofwat")
  expect_equal(d$value[d$metric == "totex"], 409)
  expect_equal(d$value[d$metric == "totex_menu"], 437.8)
  expect_equal(d$value[d$metric == "totex_base"] + d$value[d$metric == "totex_enhancement"],
               d$value[d$metric == "totex"])
  cma <- ofwat_determinations("PR14", metric = c("totex", "totex_base", "totex_enhancement"),
                              decided_by = "CMA")
  expect_equal(sum(cma$value[cma$metric != "totex"]), cma$value[cma$metric == "totex"])
})

test_that("PR24 gated funding is separate and flagged in the CMA totex", {
  # CMA PR24 Volume 5, Tables 10.2 to 14.2, row 'Potential further funding'.
  g <- ofwat_determinations("PR24", metric = "totex_enhancement_gated")
  expect_equal(g$company, c("ANH", "NES", "SEW", "SRN", "WSX"))
  expect_equal(g$value, c(184, 450, 40, 223, 0))
  expect_true(all(g$decided_by == "CMA"))
  cma <- ofwat_determinations("PR24", metric = c("totex", "totex_enhancement"),
                              decided_by = "CMA")
  flagged <- grepl("potential further funding", cma$notes)
  expect_equal(sort(unique(cma$company[flagged])), c("ANH", "NES", "SEW", "SRN"))
  expect_false(any(flagged[cma$company == "WSX"]))
})

test_that("filters are case-insensitive and reject unknown values", {
  expect_equal(nrow(ofwat_determinations(review = "pr24")),
               nrow(ofwat_determinations(review = "PR24")))
  expect_error(ofwat_determinations(review = "PR99"), "Unknown")
  expect_error(ofwat_determinations(company = 1), "character")
  # Thames did not appeal at PR19, so the table has nothing for it.
  expect_message(d <- ofwat_determinations("PR19", company = "TMS"), "redetermination")
  expect_equal(nrow(d), 0)
})

test_that("retail totex covers all retail and Bristol is apart from South West", {
  d <- ofwat_determinations("PR24", decided_by = "Ofwat")
  tx <- d[d$metric == "totex" & d$stage == "final_determination", ]
  expect_setequal(unique(tx$price_control),
                  c("wholesale_water", "wastewater_network_plus", "bioresources",
                    "retail", "appointee"))
  expect_true(all(grepl("Excludes Bristol Water", tx$notes[tx$company == "SWB"])))
  expect_equal(sum(grepl("Excludes Bristol Water", d$notes)), sum(tx$company == "SWB") +
                 sum(d$company == "SWB" & d$metric %in% c("totex_base", "totex_enhancement")) +
                 2) # revenue from the two water controls
  # The controls add up to the appointee total.
  parts <- tx[tx$price_control != "appointee", ]
  all <- tx[tx$price_control == "appointee", ]
  expect_equal(as.vector(tapply(parts$value, parts$company, sum)[all$company]), all$value)
})

test_that("the notes say where the delivery mechanism is counted", {
  # Expenditure allowances summary tables, sheet 'Allow by cost sharing category'
  d <- ofwat_determinations("PR24", c("SRN", "TMS"), decided_by = "Ofwat")
  d <- d[d$stage == "final_determination", ]
  tx <- d[d$metric %in% c("totex", "totex_enhancement") & d$price_control == "appointee", ]
  expect_match(tx$notes[tx$company == "SRN"], "Includes the delivery mechanism (GBP 537.7m", fixed = TRUE)
  expect_match(tx$notes[tx$company == "TMS"], "Includes the delivery mechanism (GBP 1183.7m", fixed = TRUE)
  expect_match(d$notes[d$metric %in% c("allowed_revenue", "average_bill")], "Excludes the delivery mechanism")
  expect_no_match(d$notes[d$metric == "totex_base"], "delivery mechanism")

  # CMA, Volume 5: GBP 392.4m moved into the allowances (paragraph 9.9), about GBP
  # 155m was left (footnote 464), which would add GBP 14m to revenue (paragraph 13.33)
  cma <- ofwat_determinations("PR24", "SRN", metric = "allowed_revenue", decided_by = "CMA")
  cma <- cma[cma$price_control != "appointee", ]
  expect_identical(nrow(cma), 5L)
  expect_match(cma$notes, "about GBP 155m of totex\\).*About GBP 392m.*about GBP 14m")
})

test_that("an empty filter is an error", {
  expect_error(ofwat_determinations(company = character(0)), "is empty", class = "ofwat_bad_input")
  expect_error(ofwat_wacc(review = character(0)), "is empty", class = "ofwat_bad_input")
})

test_that("the CMA's PR24 increase splits as its report says", {
  # CMA PR24 final determinations, Volume 5, Tables 10.2 to 14.2: GBP 897m of
  # the higher enhancement is potential further funding.
  g <- ofwat_determinations("PR24", metric = "totex_enhancement_gated")
  expect_equal(sum(g$value), 897)
})

test_that("Ofwat's PR24 figures cover all 17 companies and add up", {
  d <- ofwat_determinations("PR24", decided_by = "Ofwat")
  d <- d[d$stage == "final_determination", ]
  expect_setequal(unique(d$company), ofwat_companies(active = FALSE)$code)
  tx <- d[d$metric %in% c("totex", "totex_base", "totex_enhancement") &
            d$price_control == "appointee", ]
  expect_equal(nrow(tx), 3 * 17)
  w <- stats::reshape(tx[, c("company", "metric", "value")], idvar = "company",
                      timevar = "metric", direction = "wide")
  expect_equal(w$value.totex_base + w$value.totex_enhancement, w$value.totex)
  # Expenditure allowances summary tables, Table 1: sector total after
  # frontier shift and real price effects.
  expect_equal(round(sum(w$value.totex), 2), 103666.98)
  rev <- d[d$metric == "allowed_revenue", ]
  appt <- rev[rev$price_control == "appointee", ]
  parts <- rev[rev$price_control %in% c("wholesale", "residential_retail", "business_retail"), ]
  expect_equal(as.vector(tapply(parts$value, parts$company, sum)[appt$company]), appt$value)
  # Bristol Water's total revenue and bills sit under South West Water, and its
  # two wholesale water controls under its own code.
  brl <- rev[rev$company == "BRL", ]
  expect_setequal(brl$price_control, c("water_resources", "water_network_plus"))
  # South West Water's performance report for 2025-26, table 2M: water resources
  # is 17.7% of the two caps in the Bristol area (page 235) and 13.0% in the
  # South West area (page 145)
  share <- function(co) {
    x <- rev[rev$company == co & rev$price_control %in% brl$price_control, ]
    x$value[x$price_control == "water_resources"] / sum(x$value)
  }
  expect_equal(share("BRL"), 24.316 / (24.316 + 113.133), tolerance = 0.005)
  expect_equal(share("SWB"), 46.235 / (46.235 + 309.464), tolerance = 0.005)
  # The controls add up to wholesale revenue, Bristol's to South West's.
  controls <- rev[!rev$price_control %in% c("appointee", "wholesale", "residential_retail", "business_retail"), ]
  whole <- rev[rev$price_control == "wholesale", ]
  owner <- ifelse(controls$company == "BRL", "SWB", controls$company)
  expect_equal(as.vector(tapply(controls$value, owner, sum)[whole$company]), whole$value)
  bills <- d[d$metric == "average_bill", ]
  amp <- bills[bills$period == "2025-30", ]
  ann <- bills[bills$period != "2025-30", ]
  expect_equal(as.vector(tapply(ann$value, ann$company, mean)[amp$company]), amp$value)
})
