# CMA redeterminations of PR19 (2020-25) for Anglian, Bristol, Northumbrian
# and Yorkshire. Final report dated 17 March 2021. Also the source, as
# reported by the CMA, of Ofwat's PR14 allowed return components.

pr19_companies <- data.frame(
  label = c("Anglian", "Bristol", "Northumbrian", "Yorkshire"),
  code = c("ANH", "BRL", "NES", "YKY"),
  chapter = 12:15,
  # Table numbers differ in chapter 15, which has no ODI rates table.
  revenue_table = c("12-7", "13-7", "14-7", "15-6"),
  bills_table = c("12-8", "13-8", "14-8", "15-7"),
  stringsAsFactors = FALSE
)

pb_pr19 <- "2017-18 CPIH-deflated"

build_cma_pr19 <- function() {
  lines <- pdf_lines(fetch_source("cma_pr19_final"))
  full <- paste(lines$text, collapse = " ")
  out <- list()

  totex_rows <- c(
    totex_base_modelled = "Modelled base allowance (including CAC)",
    totex_base_unmodelled = "Unmodelled base allowance",
    totex_enhancement = "Enhancement allowance",
    totex_other = "Other totex allowances",
    totex = "Total totex"
  )
  for (i in seq_len(nrow(pr19_companies))) {
    code <- pr19_companies$code[i]
    tab <- paste0(pr19_companies$chapter[i], "-2")
    tt <- table_block(lines, paste0("Table ", tab, ":"))
    for (m in names(totex_rows)) {
      r <- row_values(tt, totex_rows[[m]], n = 3)
      loc <- paste0(page_ref(paste("Table", tab), r$page), ", row '", totex_rows[[m]], "'")
      out[[length(out) + 1]] <- rbind(
        det_row("PR19", "Ofwat", "final_determination", code, "wholesale", m, r$values[1],
                "GBP m", pb_pr19, "2020-25", "cma_pr19_final",
                paste0(loc, ", column 'Ofwat FD'"),
                "Ofwat's PR19 FD as reported by the CMA (Table 3.2 of Ofwat's company final determination document)."),
        det_row("PR19", "CMA", "redetermination", code, "wholesale", m, r$values[2],
                "GBP m", pb_pr19, "2020-25", "cma_pr19_final",
                paste0(loc, ", column 'CMA final decision'"))
      )
    }

    # Wholesale allowed revenue by price control. Bristol is a water only
    # company, so its table has water controls only.
    tab <- pr19_companies$revenue_table[i]
    tr <- table_block(lines, paste0("Table ", tab, ":"), end = "^\\s*(Source|Footnote|Note):")
    controls <- if (code == "BRL") c("water_resources", "water_network_plus", "wholesale") else
      c("water_resources", "water_network_plus", "wastewater_network_plus", "bioresources", "wholesale")
    r <- row_values(tr, "Wholesale revenue", n = length(controls))
    out[[length(out) + 1]] <- det_row(
      "PR19", "CMA", "redetermination", code, controls, "allowed_revenue", r$values,
      "GBP m", pb_pr19, "2020-25", "cma_pr19_final",
      paste0(page_ref(paste("Table", tab), r$page), ", row 'Wholesale revenue', column '", controls, "'"))

    # Ofwat's FD wholesale revenue, from the footnote to each revenue table.
    pat <- paste0("Ofwat\u2019s FD included wholesale revenues for ", pr19_companies$label[i],
                  " of \u00a3([0-9,]+) million")
    m <- regmatches(full, regexec(pat, full))[[1]]
    if (length(m) != 2L) stop("Footnote with Ofwat FD wholesale revenue not found for ", code)
    pg <- lines$page[grepl(paste0("wholesale revenues for ", pr19_companies$label[i], " of"), lines$text)][1]
    out[[length(out) + 1]] <- det_row(
      "PR19", "Ofwat", "final_determination", code, "wholesale", "allowed_revenue",
      as.numeric(gsub(",", "", m[2])), "GBP m", pb_pr19, "2020-25", "cma_pr19_final",
      paste0("Footnote to Table ", tab, " (PDF page ", pg, ")"),
      "Ofwat's PR19 FD as reported by the CMA (Table 1.3 of Ofwat's company final determination document).")

    # Average annual bill: historical 2019-20, April business plan, Ofwat
    # FD, CMA. The values sit on their own line in most tables.
    tab <- pr19_companies$bills_table[i]
    tb <- table_block(lines, paste0("Table ", tab, ":"))
    cand <- which(grepl("^\\s*(Average annual bill)?\\s*\u00a3?[0-9]", tb$text))
    cand <- cand[vapply(cand, function(j) length(parse_numbers(tb$text[j])) == 4L, logical(1))]
    if (length(cand) != 1L) stop("Bill values not found in Table ", tab)
    v <- parse_numbers(tb$text[cand])
    loc <- page_ref(paste("Table", tab), tb$page[cand])
    note <- if (code == "BRL") "Water only company: bill excludes wastewater." else NA_character_
    out[[length(out) + 1]] <- rbind(
      det_row("PR19", "Ofwat", "final_determination", code, "appointee", "average_bill", v[3],
              "GBP", pb_pr19, "2020-25", "cma_pr19_final",
              paste0(loc, ", column 'average bill under Ofwat FD'"),
              paste(c("As reported by the CMA.", note[!is.na(note)]), collapse = " ")),
      det_row("PR19", "CMA", "redetermination", code, "appointee", "average_bill", v[4],
              "GBP", pb_pr19, "2020-25", "cma_pr19_final",
              paste0(loc, ", column 'average bill under CMA decision'"), note)
    )
  }
  det <- do.call(rbind, out)

  # Check: CMA totex in the company chapters against Table 10-2 (which
  # rounds Anglian and Bristol differently by GBP 4m and GBP 1m).
  cma_totex <- det$value[det$decided_by == "CMA" & det$metric == "totex"]
  stopifnot(all(abs(cma_totex - c(5169, 431, 2742, 4211)) <= 4))
  det
}

build_cma_pr19_wacc <- function() {
  lines <- pdf_lines(fetch_source("cma_pr19_final"))
  rows <- c(
    tmr = "TMR",
    rfr = "RFR",
    erp = "ERP",
    unlevered_beta = "Unlevered beta",
    debt_beta = "Debt beta",
    equity_beta = "Equity beta",
    cost_of_new_debt = "Cost of new debt",
    cost_of_embedded_debt = "Cost of embedded debt",
    share_of_new_debt = "Proportion of new debt",
    additional_borrowing_costs = "Issuance and Liquidity costs",
    aiming_up = "Impact of picking a point estimate above the midpoint",
    cost_of_debt = "Pre-tax cost of debt",
    cost_of_equity = "Post-tax cost of equity",
    notional_gearing = "Notional Gearing",
    wacc_appointee = "Appointee Allowed Return on Capital (Vanilla)",
    retail_margin_adjustment = "Retail margin adjustment",
    wacc_wholesale = "Wholesale Allowed Return on Capital (Vanilla)"
  )
  out <- list()

  # PR19, CPIH-real: CMA and Ofwat (Table 9-37).
  t <- table_block(lines, "Table 9-37:")
  for (m in names(rows)) {
    r <- row_values(t, rows[[m]], n = 2)
    loc <- paste0(page_ref("Table 9-37", r$page), ", row '", rows[[m]], "'")
    out[[length(out) + 1]] <- rbind(
      wacc_row("PR19", "CMA", NA_character_, m, r$values[1], "CPIH-real", "cma_pr19_final",
               paste0(loc, ", column 'CMA Final Determination'"),
               "Industry value for the four disputing companies (ANH, BRL, NES, YKY); Bristol also has company-specific rows."),
      wacc_row("PR19", "Ofwat", NA_character_, m, r$values[2], "CPIH-real", "cma_pr19_final",
               paste0(loc, ", column 'Ofwat PR19 final determination'"),
               "Ofwat's PR19 FD as reported by the CMA.")
    )
  }

  # PR14, RPI-real: Ofwat's allowed return as reported by the CMA
  # (Table 9-39, column 'Ofwat PR14').
  t <- table_block(lines, "Table 9-39:")
  for (m in setdiff(names(rows), "aiming_up")) {
    r <- row_values(t, rows[[m]], n = 3)
    out[[length(out) + 1]] <- wacc_row(
      "PR14", "Ofwat", NA_character_, m, r$values[3], "RPI-real", "cma_pr19_final",
      paste0(page_ref("Table 9-39", r$page), ", row '", rows[[m]], "', column 'Ofwat PR14'"),
      paste0("Ofwat's PR14 FD as reported by the CMA (Table 9-39, 'presented as reported').",
             if (m == "cost_of_embedded_debt")
               " Excludes Ofwat's 0.1% allowance for issuance costs; with it the figure is 2.75% (CMA 2015 Bristol report, paragraph 10.33)." else ""))
  }

  # Bristol's company-specific cost of debt (Table 13-5, CMA column). The
  # Ofwat column there repeats the industry values. Table 9-32 gives the
  # same CMA figures but misprints two Ofwat values, so it is not used.
  bristol <- c(
    cost_of_new_debt = "Cost of New Debt",
    cost_of_embedded_debt = "Cost of Embedded Debt",
    share_of_new_debt = "Proportion of New Debt",
    additional_borrowing_costs = "Issuance and Liquidity Costs",
    cost_of_debt = "Pre-tax Cost of Debt",
    cost_of_equity = "Post-tax Cost of Equity",
    notional_gearing = "Gearing",
    wacc_appointee = "Appointee-level Vanilla WACC*"
  )
  t <- table_block(lines, "Table 13-5:")
  for (m in names(bristol)) {
    r <- row_values(t, bristol[[m]], n = 3)
    out[[length(out) + 1]] <- wacc_row(
      "PR19", "CMA", "BRL", m, r$values[2], "CPIH-real", "cma_pr19_final",
      paste0(page_ref("Table 13-5", r$page), ", row '", sub("\\*$", "", bristol[[m]]),
             "', column 'CMA Point Estimate'"),
      "Bristol-specific: includes a company-specific adjustment to the cost of debt.")
  }

  w <- do.call(rbind, out)
  w <- w[!is.na(w$value), ]
  # The CMA prints the retail margin adjustment as a positive amount
  # deducted from the appointee WACC. Store it signed, as the PR24 tables
  # do, so that wacc_wholesale = wacc_appointee + retail_margin_adjustment.
  rma <- w$component == "retail_margin_adjustment"
  w$value[rma] <- -w$value[rma]
  w$notes[rma] <- paste(ifelse(is.na(w$notes[rma]), "", w$notes[rma]),
                        "Sign reversed from the source table: stored as the adjustment added to the appointee WACC.")
  w$notes[rma] <- trimws(w$notes[rma])
  get <- function(rev, by, comp, co = NA) {
    w$value[w$review == rev & w$decided_by == by & w$component == comp &
              (if (is.na(co)) is.na(w$company) else w$company %in% co)]
  }
  stopifnot(
    isTRUE(all.equal(get("PR19", "CMA", "wacc_appointee"), 0.032)),
    isTRUE(all.equal(get("PR19", "Ofwat", "wacc_appointee"), 0.0296)),
    isTRUE(all.equal(get("PR14", "Ofwat", "wacc_appointee"), 0.0374)),
    isTRUE(all.equal(get("PR19", "CMA", "wacc_appointee", "BRL"), 0.0337))
  )
  w
}
