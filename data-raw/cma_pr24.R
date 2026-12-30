# CMA redeterminations of PR24 (2025-30) for the five disputing companies:
# Anglian, Northumbrian, South East, Southern and Wessex. Final
# determinations dated 10 March 2026, published 26 March 2026.
#
# Ofwat's own PR24 figures for these companies are kept here only as the
# CMA reports them (decided_by = "Ofwat", source = the CMA document).

pr24_companies <- data.frame(
  label = c("Anglian", "Northumbrian", "South East", "Southern", "Wessex"),
  code = c("ANH", "NES", "SEW", "SRN", "WSX"),
  chapter = 10:14,
  stringsAsFactors = FALSE
)

pb_pr24 <- "2022-23 CPIH-deflated"

build_cma_pr24 <- function() {
  summ <- pdf_lines(fetch_source("cma_pr24_summary"))
  vol5 <- pdf_lines(fetch_source("cma_pr24_vol5"))
  out <- list()

  # Summary Table 1: AMP8 allowed revenue (total, wholesale plus retail).
  t1 <- table_block(summ, "Table 1:")
  for (i in seq_len(nrow(pr24_companies))) {
    r <- row_values(t1, pr24_companies$label[i], n = 8)
    loc <- page_ref("Table 1", r$page)
    out[[length(out) + 1]] <- rbind(
      det_row("PR24", "Ofwat", "final_determination", pr24_companies$code[i], "appointee",
              "allowed_revenue", r$values[1], "GBP m", pb_pr24, "2025-30",
              "cma_pr24_summary", paste0(loc, ", column 'Ofwat's PR24 FD AMP8 allowed revenue'"),
              "Ofwat's PR24 FD as reported by the CMA (from Ofwat's PR24 Key Dataset 2, 'Allowed Revenue' sheet)."),
      det_row("PR24", "Ofwat", "final_determination_updated", pr24_companies$code[i], "appointee",
              "allowed_revenue", r$values[5], "GBP m", pb_pr24, "2025-30",
              "cma_pr24_summary", paste0(loc, ", column 'Ofwat's updated PR24 AMP8 allowed revenue'"),
              "Includes adjustments Ofwat made after its PR24 FD, as reported by the CMA."),
      det_row("PR24", "CMA", "redetermination", pr24_companies$code[i], "appointee",
              "allowed_revenue", r$values[6], "GBP m", pb_pr24, "2025-30",
              "cma_pr24_summary", paste0(loc, ", column 'CMA redeterminations AMP8 allowed revenue'"))
    )
  }

  # Summary Table 2: AMP8 average annual household bill.
  t2 <- table_block(summ, "Table 2:")
  for (i in seq_len(nrow(pr24_companies))) {
    r <- row_values(t2, pr24_companies$label[i], n = 8)
    loc <- page_ref("Table 2", r$page)
    note <- if (pr24_companies$code[i] == "SEW") "Water only company: bill excludes wastewater." else NA_character_
    out[[length(out) + 1]] <- rbind(
      det_row("PR24", "Ofwat", "final_determination", pr24_companies$code[i], "appointee",
              "average_bill", r$values[2], "GBP", pb_pr24, "2025-30",
              "cma_pr24_summary", paste0(loc, ", column 'Ofwat's PR24 FD company average bill for AMP8'"),
              paste(c("Ofwat's PR24 FD financial models, as reported by the CMA.", note[!is.na(note)]), collapse = " ")),
      det_row("PR24", "Ofwat", "final_determination_updated", pr24_companies$code[i], "appointee",
              "average_bill", r$values[6], "GBP", pb_pr24, "2025-30",
              "cma_pr24_summary", paste0(loc, ", column 'Ofwat's updated PR24 AMP8 bills'"),
              paste(c("As reported by the CMA.", note[!is.na(note)]), collapse = " ")),
      det_row("PR24", "CMA", "redetermination", pr24_companies$code[i], "appointee",
              "average_bill", r$values[7], "GBP", pb_pr24, "2025-30",
              "cma_pr24_summary", paste0(loc, ", column 'CMA redeterminations AMP8 average bill'"),
              note)
    )
  }

  # Volume 5, company chapters: totex (Table c.3) and wholesale revenue
  # by price control (Table c.6).
  totex_note <- paste("After frontier shift and real price effects. Base costs include wholesale water,",
                      "wastewater network plus, bioresources and retail (CMA Table %d.1, note 1).")
  controls <- c("water_resources", "water_network_plus", "wastewater_network_plus",
                "bioresources", "wholesale")
  for (i in seq_len(nrow(pr24_companies))) {
    ch <- pr24_companies$chapter[i]
    code <- pr24_companies$code[i]
    # Table c.2: the CMA's enhancement total includes "potential further
    # funding" for schemes it moved to Ofwat's gated processes, which is
    # released only if those schemes go ahead. Wessex had none.
    te <- table_block(vol5, paste0("Table ", ch, ".2:"))
    has_gated <- any(startsWith(trimws(te$text), "Potential further funding"))
    gated <- if (has_gated) row_values(te, "Potential further funding (note 1)", n = 1) else
      list(values = 0, page = te$page[1])
    gated_loc <- paste0(page_ref(paste0("Table ", ch, ".2"), gated$page),
                        if (has_gated) ", row 'Potential further funding', column 'I'" else
                          ", no potential further funding row (no schemes moved to gated processes)")
    gated_note <- if (gated$values > 0) {
      sprintf(paste("Includes GBP %sm (before frontier shift) of potential further funding for schemes",
                    "moved to gated processes, not a confirmed allowance; see metric",
                    "'totex_enhancement_gated'."), format(gated$values))
    } else NULL
    out[[length(out) + 1]] <- det_row(
      "PR24", "CMA", "redetermination", code, "appointee", "totex_enhancement_gated",
      gated$values, "GBP m", pb_pr24, "2025-30", "cma_pr24_vol5", gated_loc,
      paste("Potential further funding for enhancement schemes the CMA moved to the RAPID or",
            "large scheme gated processes, before frontier shift. Included in the CMA's",
            "enhancement and total totex; released only if the schemes go ahead."))

    tt <- table_block(vol5, paste0("Table ", ch, ".3:"))
    rows <- list(totex_base = "Total base costs", totex_enhancement = "Total enhancement costs")
    for (m in names(rows)) {
      r <- row_values(tt, rows[[m]], n = 4)
      loc <- page_ref(paste0("Table ", ch, ".3"), r$page)
      out[[length(out) + 1]] <- rbind(
        det_row("PR24", "Ofwat", "final_determination_updated", code, "appointee", m,
                r$values[1], "GBP m", pb_pr24, "2025-30", "cma_pr24_vol5",
                paste0(loc, ", row '", rows[[m]], "', column 'Ofwat PR24 FD (including blind year adjustments)'"),
                paste("As reported by the CMA.", sprintf(totex_note, ch))),
        det_row("PR24", "CMA", "redetermination", code, "appointee", m,
                r$values[2], "GBP m", pb_pr24, "2025-30", "cma_pr24_vol5",
                paste0(loc, ", row '", rows[[m]], "', column 'CMA final determination'"),
                paste(c(sprintf(totex_note, ch), if (m == "totex_enhancement") gated_note), collapse = " "))
      )
    }
    r <- row_values(tt, "^Total(?=\\s+-?[0-9])", n = 4, fixed_label = FALSE)
    loc <- page_ref(paste0("Table ", ch, ".3"), r$page)
    out[[length(out) + 1]] <- rbind(
      det_row("PR24", "Ofwat", "final_determination_updated", code, "appointee", "totex",
              r$values[1], "GBP m", pb_pr24, "2025-30", "cma_pr24_vol5",
              paste0(loc, ", row 'Total', column 'Ofwat PR24 FD (including blind year adjustments)'"),
              paste("As reported by the CMA.", sprintf(totex_note, ch))),
      det_row("PR24", "CMA", "redetermination", code, "appointee", "totex",
              r$values[2], "GBP m", pb_pr24, "2025-30", "cma_pr24_vol5",
              paste0(loc, ", row 'Total', column 'CMA final determination'"),
              paste(c(sprintf(totex_note, ch), gated_note), collapse = " "))
    )

    tr <- table_block(vol5, paste0("Table ", ch, ".6:"), end = "^\\s*(Source|Note):")
    r <- row_values(tr, "^Total(?=\\s+-?[0-9])", n = 5, fixed_label = FALSE)
    loc <- page_ref(paste0("Table ", ch, ".6"), r$page)
    keep <- !is.na(r$values)
    rev_note <- if (code == "SRN") {
      paste("Excludes what is left of Southern's delivery mechanism (about GBP 155m of totex).",
            "About GBP 392m had already moved from it into the allowances (paragraph 9.9; footnote 464).",
            "The rest would add about GBP 14m to wholesale revenue (paragraph 13.33).")
    } else {
      NA_character_
    }
    out[[length(out) + 1]] <- det_row(
      "PR24", "CMA", "redetermination", code, controls[keep], "allowed_revenue",
      r$values[keep], "GBP m", pb_pr24, "2025-30", "cma_pr24_vol5",
      paste0(loc, ", row 'Total', column '", controls[keep], "'"), rev_note)
  }

  det <- do.call(rbind, out)

  # Checks against figures stated in the text of the summary.
  cma_rev <- det$value[det$decided_by == "CMA" & det$metric == "allowed_revenue" &
                         det$price_control == "appointee"]
  upd_rev <- det$value[det$stage == "final_determination_updated" &
                         det$metric == "allowed_revenue"]
  stopifnot(sum(cma_rev) - sum(upd_rev) == 463) # summary para 34: GBP 463m
  gated <- det[det$metric == "totex_enhancement_gated", ]
  stopifnot(identical(gated$value, c(184, 450, 40, 223, 0))) # Tables 10.2 to 14.2, row I
  det
}

build_cma_pr24_wacc <- function() {
  vol4 <- pdf_lines(fetch_source("cma_pr24_vol4"))
  t <- table_block(vol4, "Table 7.1:")
  rows <- c(
    notional_gearing = "Notional gearing",
    rfr = "RFR",
    tmr = "TMR",
    erp = "ERP",
    unlevered_beta = "Unlevered beta",
    debt_beta = "Debt beta",
    comparator_gearing = "Listed comparator gearing",
    asset_beta = "Asset beta",
    equity_beta = "Re-levered equity beta",
    cost_of_equity_midpoint = "Cost of equity (mid-point)",
    aiming_up = "Aiming up",
    cost_of_equity = "Cost of equity Appointee1",
    cost_of_embedded_debt = "Cost of embedded debt",
    cost_of_new_debt = "Cost of new debt",
    share_of_new_debt = "Share of new debt",
    additional_borrowing_costs = "Additional borrowing costs",
    cost_of_debt = "Cost of debt",
    wacc_appointee = "Appointee WACC",
    retail_margin_adjustment = "Retail margin adjustment",
    wacc_wholesale = "Wholesale WACC"
  )
  out <- list()
  for (m in names(rows)) {
    r <- row_values(t, rows[[m]], n = 3)
    v <- r$values
    # Percentages arrive as fractions; betas as plain numbers. Share of new
    # debt is printed as a bare percentage ("28%"), which parse_numbers
    # converts too.
    loc <- paste0(page_ref("Table 7.1", r$page), ", row '", sub("1$", "", rows[[m]]), "'")
    out[[length(out) + 1]] <- rbind(
      wacc_row("PR24", "CMA", NA_character_, m, v[1], "CPIH-real", "cma_pr24_vol4",
               paste0(loc, ", column 'CMA PR24 FD'"),
               "Applies to the five disputing companies (ANH, NES, SEW, SRN, WSX)."),
      wacc_row("PR24", "Ofwat", NA_character_, m, v[3], "CPIH-real", "cma_pr24_vol4",
               paste0(loc, ", column 'Ofwat PR24 FD'"),
               "Ofwat's PR24 FD as reported by the CMA, citing Ofwat's allowed return appendix, Table 1 (2025 republication).")
    )
  }
  w <- do.call(rbind, out)
  w <- w[!is.na(w$value), ]
  stopifnot(
    isTRUE(all.equal(w$value[w$decided_by == "CMA" & w$component == "wacc_appointee"], 0.042)),
    isTRUE(all.equal(w$value[w$decided_by == "Ofwat" & w$component == "wacc_appointee"], 0.0403))
  )
  w
}
