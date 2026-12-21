# Bristol Water redeterminations: by the Competition Commission of PR09
# (2010-15, report of 4 August 2010) and by the CMA of PR14 (2015-20,
# report of 6 October 2015). Both reviews set price limits in RPI-real
# terms.

# Values in some tables are whole percentages without a "%" sign, and
# some columns hold ranges such as "3.6-6.6", so these tables are split on
# whitespace by column rather than parsed number by number.
column_tokens <- function(block, label, n) {
  txt <- trimws(block$text)
  idx <- which(startsWith(txt, label))
  if (length(idx) != 1L) stop("Expected one row '", label, "' in ", attr(block, "heading"))
  tok <- strsplit(trimws(substring(txt[idx], nchar(label) + 1L)), "\\s+")[[1]]
  if (length(tok) != n) stop("Row '", label, "' has ", length(tok), " columns, expected ", n)
  list(tokens = gsub("[*\u2020]", "", tok), page = block$page[idx])
}

build_cma_bristol <- function() {
  # PR14: CMA report, Table 11.7 (CMA final determination vs Ofwat FD14),
  # 2012-13 prices.
  l15 <- pdf_lines(fetch_source("cma_pr14_bristol"))
  t <- table_block(l15, "Table 11.7:")
  pb <- "2012-13 prices (RPI)"
  rows <- list(
    list("^Totex(?=\\s+[0-9])", "totex", "wholesale", "Totex"),
    list("^Total wholesale revenue", "allowed_revenue", "wholesale", "Total wholesale revenue"),
    list("^Total revenue", "allowed_revenue", "appointee", "Total revenue")
  )
  notes_ofwat <- c(
    totex = "Ofwat's PR14 FD after Bristol's menu choice, as reported by the CMA.",
    allowed_revenue = "Ofwat's PR14 FD as reported by the CMA; includes a menu adjustment of GBP -16.9m."
  )
  out <- list()
  for (r0 in rows) {
    r <- row_values(t, r0[[1]], n = 2, fixed_label = FALSE)
    loc <- paste0(page_ref("Table 11.7", r$page), ", row '", r0[[4]], "'")
    out[[length(out) + 1]] <- rbind(
      det_row("PR14", "Ofwat", "final_determination", "BRL", r0[[3]], r0[[2]], r$values[2],
              "GBP m", pb, "2015-20", "cma_pr14_bristol", paste0(loc, ", column 'Ofwat PR14'"),
              notes_ofwat[[r0[[2]]]]),
      det_row("PR14", "CMA", "redetermination", "BRL", r0[[3]], r0[[2]], r$values[1],
              "GBP m", pb, "2015-20", "cma_pr14_bristol",
              paste0(loc, ", column 'CMA final determination'"),
              if (r0[[3]] == "appointee") "Retail revenue unchanged from Ofwat's FD (indicative)." else NA_character_)
    )
  }

  # PR09: Competition Commission report, TABLE 2 (net capex) and the K
  # factors in paragraph 12.8, 2007-08 prices.
  l10 <- pdf_lines(fetch_source("cc_pr09_bristol"))
  t2 <- table_block(l10, "TABLE 2 Summary of capex figures")
  r <- row_values(t2, "Total net capex", n = 5)
  loc <- paste0(page_ref("Table 2", r$page), ", row 'Total net capex'")
  out[[length(out) + 1]] <- rbind(
    det_row("PR09", "Ofwat", "final_determination", "BRL", "appointee", "capex_net", r$values[3],
            "GBP m", "2007-08 prices (RPI)", "2010-15", "cc_pr09_bristol",
            paste0(loc, ", column 'Ofwat final determination'"),
            "Ofwat's FD09 as reported by the Competition Commission. Net of efficiencies and grants and contributions; before the capex incentive scheme adjustment."),
    det_row("PR09", "Competition Commission", "redetermination", "BRL", "appointee", "capex_net",
            r$values[4], "GBP m", "2007-08 prices (RPI)", "2010-15", "cc_pr09_bristol",
            paste0(loc, ", column 'CC'"),
            "Net of efficiencies and grants and contributions; before the capex incentive scheme adjustment.")
  )
  k_line <- which(grepl("We determined that K should be", l10$text))
  if (length(k_line) != 1L) stop("K paragraph not found in the CC report")
  nxt <- seq(k_line + 1, k_line + 6)
  nxt <- nxt[nzchar(trimws(l10$text[nxt]))]
  yrs <- regmatches(l10$text[nxt[1]], gregexpr("[0-9]{4}/[0-9]{2}", l10$text[nxt[1]]))[[1]]
  kv <- parse_numbers(l10$text[nxt[2]])
  stopifnot(length(yrs) == 5L, length(kv) == 5L)
  out[[length(out) + 1]] <- det_row(
    "PR09", "Competition Commission", "redetermination", "BRL", "appointee", "k_factor",
    kv / 100, "rate", "real (RPI + K)", sub("/", "-", yrs), "cc_pr09_bristol",
    paste0("Paragraph 12.8 (PDF page ", l10$page[k_line], ")"),
    "K is the annual change in average charges above RPI. The 2010-11 value matches Ofwat's FD09.")

  det <- do.call(rbind, out)
  stopifnot(
    det$value[det$review == "PR14" & det$decided_by == "CMA" & det$metric == "totex"] == 428.6,
    det$value[det$review == "PR09" & det$decided_by != "Ofwat" & det$metric == "capex_net"] == 243.5
  )
  det
}

build_cma_bristol_wacc <- function() {
  out <- list()

  # PR14: CMA report, Table 10.4, column 'CMA point estimate'. Percentages
  # are printed without "%"; the asset beta is a plain number.
  l15 <- pdf_lines(fetch_source("cma_pr14_bristol"))
  t <- table_block(l15, "Table 10.4:")
  rows <- c(notional_gearing = "Gearing", cost_of_debt = "Cost of debt",
            cost_of_equity = "Cost of equity", wacc_appointee = "Appointee WACC",
            cost_of_embedded_debt = "Cost of embedded debt", cost_of_new_debt = "Cost of new debt",
            rfr = "RFR", erp = "ERP", asset_beta = "Asset beta")
  for (m in names(rows)) {
    r <- column_tokens(t, rows[[m]], n = 5)
    v <- as.numeric(r$tokens[5])
    if (m != "asset_beta") v <- v / 100
    out[[length(out) + 1]] <- wacc_row(
      "PR14", "CMA", "BRL", m, v, "RPI-real", "cma_pr14_bristol",
      paste0(page_ref("Table 10.4", r$page), ", row '", rows[[m]], "', column 'CMA point estimate'"))
  }
  # Wholesale WACC: paragraph 10.230 states the CMA's wholesale cost of
  # capital after a -0.11 percentage point wholesale-appointee adjustment.
  j <- which(grepl("we decided that the wholesale cost of capital was 3\\.67%", l15$text))
  if (length(j) != 1L) stop("Wholesale cost of capital sentence not found")
  out[[length(out) + 1]] <- wacc_row(
    "PR14", "CMA", "BRL", "wacc_wholesale", 0.0367, "RPI-real", "cma_pr14_bristol",
    paste0("Paragraph 10.230 (PDF page ", l15$page[j], ")"))

  # PR09: Competition Commission report, TABLE 1. Columns: CC range, CC
  # projected, Ofwat original, Ofwat regeared to 60% gearing, Bristol.
  l10 <- pdf_lines(fetch_source("cc_pr09_bristol"))
  t <- table_block(l10, "TABLE 1 Estimated cost of capital")
  rows <- c(notional_gearing = "Gearing", cost_of_debt = "Cost of debt (pre-tax)",
            cost_of_equity = "Cost of equity (post-tax)", wacc_appointee = "WACC (vanilla WACC)",
            rfr = "Risk-free rate", erp = "ERP", equity_beta = "Equity beta")
  for (m in names(rows)) {
    r <- column_tokens(t, rows[[m]], n = 5)
    v <- as.numeric(r$tokens[2:3])
    if (m != "equity_beta") v <- v / 100
    loc <- paste0(page_ref("Table 1", r$page), ", row '", rows[[m]], "'")
    out[[length(out) + 1]] <- rbind(
      wacc_row("PR09", "Competition Commission", "BRL", m, v[1], "RPI-real", "cc_pr09_bristol",
               paste0(loc, ", column 'CC projected'")),
      wacc_row("PR09", "Ofwat", "BRL", m, v[2], "RPI-real", "cc_pr09_bristol",
               paste0(loc, ", column 'Ofwat original'"),
               "Ofwat's FD09 for Bristol as reported by the Competition Commission, at Ofwat's 52.5% gearing.")
    )
  }
  w <- do.call(rbind, out)
  stopifnot(
    isTRUE(all.equal(w$value[w$review == "PR14" & w$component == "wacc_appointee"], 0.0378)),
    isTRUE(all.equal(w$value[w$review == "PR09" & w$decided_by != "Ofwat" & w$component == "wacc_appointee"], 0.05))
  )
  w
}
