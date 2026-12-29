# Ofwat's PR24 final determinations (2025-30) for all 17 companies, from
# Ofwat's own publications:
#   - Expenditure allowances summary tables (December 2024), Tables 53 to
#     55: base, enhancement and total expenditure after frontier shift and
#     real price effects, by price control. Ofwat's view, not the company
#     proposal.
#   - PR24 Key Dataset 2 (January 2025), sheet 'F_Inputs': allowed revenue
#     by price control and the average bill profile.
#
# Southern Water and Thames Water each appear twice in Key Dataset 2, with
# and without the delivery mechanism for large schemes whose costs were not
# yet confirmed. The revenue and bill rows here exclude it, as the CMA does for
# Southern; the note gives the figure including it. The expenditure tables
# include it: see pr24_delivery_mechanism().
#
# Key Dataset 2 has one block for South West Water including Bristol Water
# (acronym 'SBB'), one appointee. Its totals, retail and bills cover both and
# are kept under SWB with a note. Its two additional controls are Bristol
# Water's own: see bristol_controls. The expenditure tables keep SWB and BRL
# apart, and the note on SWB's rows says so.
#
# Thames Water's additional control is the Thames Tideway Tunnel. Sheet
# 'Wastewater Enhancement Allowanc' of Key Dataset 2 calls it 'Additional
# Control TTT', with the same reference, ADDN1.
#
# Needs readxl (not a package dependency). Uses read_sheet() and
# cost_company() from ofwat_pr24_cost.R.

pb_pr24 <- "2022-23 CPIH-deflated"

pr24_exp_tables <- list(
  totex_base = list(sheet = "Table 53 Base aFS_RPEs", table = "Table 53"),
  totex_enhancement = list(sheet = "Table 54 Enhance aFS_RPEs", table = "Table 54"),
  totex = list(sheet = "Table 55 Totex aFS_RPEs", table = "Table 55")
)

pr24_exp_controls <- c(
  "Wholesale water" = "wholesale_water",
  "Wastewater network plus" = "wastewater_network_plus",
  "Bioresources" = "bioresources",
  "Retail" = "retail", # residential and non-household retail together
  "Total" = "appointee"
)

# The delivery mechanism in Ofwat's enhancement allowances, after frontier
# shift and real price effects, for the companies that have one. The CMA says
# the same of Southern: PR24 final determinations, Volume 5, Figure 13.2, note 2.
pr24_delivery_mechanism <- function(enhancement) {
  m <- read_sheet(fetch_source("ofwat_pr24_expenditure_tables"), "Allow by cost sharing category")
  h <- which(m[, 2] == "Company")[1]
  j <- which(startsWith(m[h, ], "Delivery mechanism allowance"))
  total <- which(m[h, ] == "Total")
  stopifnot(length(j) == 1, length(total) == 1, startsWith(m[h - 2, 2], "ENHANCEMENT"))
  rows <- setdiff(which(nzchar(m[, j]) & m[, j] != "0"), h)
  rows <- rows[rows > h & rows < h + 18 & m[rows, 2] != "Total"]
  out <- stats::setNames(as.numeric(m[rows, j]),
                         c("Southern Water" = "SRN", "Thames Water" = "TMS")[m[rows, 2]])
  # It is part of the total that Table 54 gives
  stopifnot(setequal(names(out), c("SRN", "TMS")),
            max(abs(as.numeric(m[rows, total]) - enhancement[names(out)])) < 1e-6)
  out
}

# South West Water's two additional controls in Key Dataset 2 are Bristol
# Water's water resources and water network plus controls. Its annual
# performance report for 2025-26 has a table 2M for each area, with the first
# year's revenue cap in that year's prices (pages 145 and 235 of the PDF,
# https://www.bristolwater.co.uk/hubfs/SBB_APR_2026.pdf). All four caps are
# the same multiple, about 1.115, of the 2022-23 price figures in Key Dataset 2.
bristol_controls <- c(ADDN1 = "water_resources", ADDN2 = "water_network_plus")
sbb_caps_2025_26 <- c(WR = 46.235, WN = 309.464, ADDN1 = 24.316, ADDN2 = 113.133)

parse_pr24_expenditure <- function() {
  path <- fetch_source("ofwat_pr24_expenditure_tables")
  out <- list()
  for (metric in names(pr24_exp_tables)) {
    tb <- pr24_exp_tables[[metric]]
    m <- read_sheet(path, tb$sheet)
    head_row <- which(apply(m, 1, function(r) any(r == "Wholesale water")))[1]
    view_row <- head_row + 1
    rows <- which(grepl("^[A-Z]{3}$", m[, 1]) & nzchar(m[, 2]))
    rows <- rows[rows > head_row]
    for (lab in names(pr24_exp_controls)) {
      j0 <- which(startsWith(m[head_row, ], lab))
      if (length(j0) == 0) next # enhancement has no retail column
      stopifnot(length(j0) == 1, m[view_row, j0] == "Company proposal",
                m[view_row, j0 + 1] == "Our view")
      v <- suppressWarnings(as.numeric(m[rows, j0 + 1]))
      keep <- !is.na(v)
      out[[length(out) + 1]] <- data.frame(
        metric = metric, company = cost_company(m[rows[keep], 1]),
        company_name = m[rows[keep], 2],
        price_control = unname(pr24_exp_controls[lab]), value = v[keep],
        location = sprintf("%s (sheet '%s'), row '%s', column '%s: Our view'",
                           tb$table, tb$sheet, m[rows[keep], 2], m[head_row, j0])
      )
    }
  }
  out <- do.call(rbind, out)

  # Checks: the totals add up across the three tables and match Table 1.
  key <- function(d) paste(d$company, d$price_control)
  b <- out[out$metric == "totex_base", ]
  e <- out[out$metric == "totex_enhancement", ]
  t <- out[out$metric == "totex", ]
  e_val <- e$value[match(key(t), key(e))]
  e_val[is.na(e_val)] <- 0 # retail: no enhancement
  stopifnot(nrow(t) == nrow(b),
            max(abs(b$value[match(key(t), key(b))] + e_val - t$value)) < 1e-6)
  t1 <- read_sheet(path, "Table 1_PR24 allowances summary")
  r1 <- which(grepl("^[A-Z]{3}$", t1[, 1]))
  t1_after <- stats::setNames(as.numeric(t1[r1, 10]), cost_company(t1[r1, 1]))
  tt <- t[t$price_control == "appointee", ]
  stopifnot(max(abs(tt$value - t1_after[tt$company])) < 1e-6,
            abs(sum(tt$value) - 103666.98) < 0.01) # sector total, Table 1
  out
}

# Allowed revenue references in Key Dataset 2, by price control.
pr24_rev_refs <- c(
  TOT = "appointee", WT = "wholesale", WR = "water_resources",
  WN = "water_network_plus", WWN = "wastewater_network_plus",
  BR = "bioresources", RR = "residential_retail", RB = "business_retail",
  ADDN1 = "additional_control_1", ADDN2 = "additional_control_2"
)

parse_pr24_key_dataset_2 <- function() {
  path <- fetch_source("ofwat_pr24_key_dataset_2")
  m <- read_sheet(path, "F_Inputs")
  hdr_row <- which(m[, 1] == "Acronym" & m[, 2] == "Reference")[1]
  hdr <- m[hdr_row, ]
  col_amp <- which(hdr == "2025-30")
  years <- sprintf("20%d-%d", 25:29, 26:30)
  col_yr <- match(years, hdr)
  stopifnot(length(col_amp) == 1, !anyNA(col_yr))
  companies <- c("AFW", "ANH", "HDD", "NES", "NWT", "PRT", "SES", "SEW",
                 "SRN", "SSC", "SVE", "SWB", "TMS", "WSH", "WSX", "YKY")
  # Rows without the delivery mechanism, where Ofwat gives both, and South
  # West Water with Bristol.
  dm <- c(SRN = "SRN_1", TMS = "TMS_1")
  alias <- c(dm, SWB = "SBB")
  acr <- ifelse(companies %in% names(alias), alias[companies], companies)
  val <- function(a, ref, col) {
    r <- which(m[, 1] == a & m[, 2] == ref)
    stopifnot(length(r) == 1)
    as.numeric(m[r, col])
  }

  inflation <- sbb_caps_2025_26 / vapply(names(sbb_caps_2025_26), function(s) {
    val("SBB", paste0("C_PR24FM_RR10_012", s, "_PR24"), col_yr[1])
  }, numeric(1))
  stopifnot(diff(range(inflation)) < 0.0025, all(inflation > 1.11, inflation < 1.12))

  rev <- list(); bills <- list()
  for (i in seq_along(companies)) {
    co <- companies[i]; a <- acr[i]
    v <- vapply(names(pr24_rev_refs), function(s) {
      val(a, paste0("C_PR24FM_RR10_001", s, "_PR24"), col_amp)
    }, numeric(1))
    v[abs(v) < 1e-6] <- 0 # rounding noise in the workbook
    # Totals: wholesale = its controls (the additional controls are
    # wholesale); appointee = wholesale + retail. Only South West Water and
    # Thames Water have additional controls.
    stopifnot(
      abs(v[["WT"]] - sum(v[c("WR", "WN", "WWN", "BR", "ADDN1", "ADDN2")])) < 1e-6,
      abs(v[["TOT"]] - sum(v[c("WT", "RR", "RB")])) < 1e-6,
      co %in% c("SWB", "TMS") || (v[["ADDN1"]] == 0 && v[["ADDN2"]] == 0)
    )
    keep <- v != 0 | names(v) == "TOT"
    note <- NA_character_
    s <- names(v)[keep]
    if (co %in% names(dm)) {
      with_dm <- val(co, "C_PR24FM_RR10_001TOT_PR24", col_amp)
      note <- sprintf(paste("Excludes the delivery mechanism; including it, appointee",
                            "allowed revenue is GBP %.1fm (Key Dataset 2, acronym '%s')."),
                      with_dm, co)
    }
    if (co == "SWB") {
      note <- ifelse(
        s %in% c("TOT", "WT", "RR", "RB"),
        "South West Water including Bristol Water (one appointee; Key Dataset 2 acronym 'SBB').",
        ifelse(s %in% names(bristol_controls),
               paste0("Key Dataset 2 calls this South West Water's additional control ",
                      sub("ADDN", "", s), ". It matches Bristol Water's ",
                      gsub("_", " ", bristol_controls[s]), " control in table 2M of South West ",
                      "Water's annual performance report for 2025-26."),
               ifelse(s %in% c("WR", "WN"),
                      "Excludes Bristol Water, whose control has its own row (BRL).", NA)))
    }
    if (co %in% names(dm)) {
      note <- ifelse(s == "TOT", note, "Excludes the delivery mechanism.")
    }
    control <- unname(pr24_rev_refs[s])
    if (co == "TMS") {
      control[s == "ADDN1"] <- "thames_tideway_tunnel"
      note[s == "ADDN1"] <- paste(note[s == "ADDN1"], "Key Dataset 2 calls this additional control 1.")
    }
    own <- rep(co, length(s))
    if (co == "SWB") {
      own[s %in% names(bristol_controls)] <- "BRL"
      control[s %in% names(bristol_controls)] <- bristol_controls[s[s %in% names(bristol_controls)]]
    }
    rev[[i]] <- data.frame(
      company = own, price_control = control, value = unname(v[keep]),
      location = sprintf("Sheet 'F_Inputs', acronym '%s', reference 'C_PR24FM_RR10_001%s_PR24', column '2025-30'",
                         a, s),
      notes = note
    )
    b <- vapply(col_yr, function(j) val(a, "C_PR24FM_RR14_001_PR24", j), numeric(1))
    bill_note <- if (co %in% names(dm)) "Excludes the delivery mechanism." else
      if (co == "SWB") "South West Water including Bristol Water (Key Dataset 2 acronym 'SBB')." else NA_character_
    bills[[i]] <- data.frame(
      company = co, period = c(years, "2025-30"), value = c(b, mean(b)),
      location = c(
        sprintf("Sheet 'F_Inputs', acronym '%s', reference 'C_PR24FM_RR14_001_PR24', column '%s'", a, years),
        sprintf("Sheet 'F_Inputs', acronym '%s', reference 'C_PR24FM_RR14_001_PR24', mean of columns '2025-26' to '2029-30'", a)
      ),
      notes = bill_note
    )
  }
  rev <- do.call(rbind, rev)
  bills <- do.call(rbind, bills)
  rev$company <- cost_company(rev$company)
  bills$company <- cost_company(bills$company)
  stopifnot(abs(rev$value[rev$company == "ANH" & rev$price_control == "appointee"] - 9634.4) < 0.05)
  list(revenue = rev, bills = bills)
}

build_ofwat_pr24 <- function() {
  ex <- parse_pr24_expenditure()
  kd <- parse_pr24_key_dataset_2()
  exp_note <- paste("Ofwat's view after frontier shift and real price effects (Expenditure",
                    "allowances summary tables). Excludes the blind year and later adjustments",
                    "the CMA reports for the disputing companies.")
  ex_notes <- ifelse(ex$company == "SWB",
                     paste(exp_note, "Excludes Bristol Water, which has its own rows (BRL)."),
                     exp_note)
  appointee <- ex$metric == "totex_enhancement" & ex$price_control == "appointee"
  dm <- pr24_delivery_mechanism(stats::setNames(ex$value[appointee], ex$company[appointee]))
  with_dm <- ex$company %in% names(dm) & ex$metric != "totex_base" & ex$price_control != "retail"
  ex_notes[with_dm] <- paste(ex_notes[with_dm], sprintf(
    "Includes the delivery mechanism (GBP %.1fm over all controls), which the revenue rows exclude.",
    dm[ex$company[with_dm]]))
  bill_base <- paste("Average household bill (wholesale and residential retail) before",
                     "inflation, from Ofwat's financial model.")
  det <- rbind(
    det_row("PR24", "Ofwat", "final_determination", ex$company, ex$price_control, ex$metric,
            ex$value, "GBP m", pb_pr24, "2025-30", "ofwat_pr24_expenditure_tables",
            ex$location, ex_notes),
    det_row("PR24", "Ofwat", "final_determination", kd$revenue$company,
            kd$revenue$price_control, "allowed_revenue", kd$revenue$value, "GBP m", pb_pr24,
            "2025-30", "ofwat_pr24_key_dataset_2", kd$revenue$location, kd$revenue$notes),
    det_row("PR24", "Ofwat", "final_determination", kd$bills$company, "appointee",
            "average_bill", kd$bills$value, "GBP", pb_pr24, kd$bills$period,
            "ofwat_pr24_key_dataset_2", kd$bills$location,
            ifelse(is.na(kd$bills$notes), bill_base, paste(bill_base, kd$bills$notes)))
  )
  stopifnot(length(unique(det$company)) == 17,
            # Industry total without the delivery mechanism (acronym 'IND_1')
            abs(sum(kd$revenue$value[kd$revenue$price_control == "appointee"]) - 90742.72) < 0.01)
  det
}

# Where a CMA document reports one of Ofwat's own PR24 figures that is now
# taken from Ofwat's publication, the two must agree to the CMA's rounding;
# the CMA copy is then dropped so each figure appears once.
prefer_ofwat_pr24 <- function(det) {
  key <- paste(det$review, det$decided_by, det$stage, det$company, det$price_control,
               det$metric, det$period)
  own <- det$source_id %in% c("ofwat_pr24_expenditure_tables", "ofwat_pr24_key_dataset_2")
  dup <- !own & key %in% key[own]
  if (any(dup)) {
    cma <- det[dup, ]
    ofw <- det[own, ][match(key[dup], key[own]), ]
    # The CMA rounds both revenue and bills to whole pounds or GBP m.
    bad <- abs(cma$value - ofw$value) > 0.5
    if (any(bad)) {
      print(cbind(cma[bad, c("company", "metric", "value")], ofwat = ofw$value[bad]))
      stop("CMA-reported Ofwat PR24 figures do not match Ofwat's own publication.")
    }
    message("Ofwat PR24 figures agree with the CMA's report of them: ", sum(dup), " rows")
  }
  det[!dup, ]
}
