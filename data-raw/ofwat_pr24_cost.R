# Ofwat's PR24 final determination base cost models: the modelling panel,
# the econometric models and the efficiency scores.
#
# Source: the four "model 3" workbooks published with the final
# determinations (December 2024), one per area:
#   PR24-FD-CA05  wholesale water
#   PR24-FD-CA08  wastewater network plus
#   PR24-FD-CA93  bioresources
#   PR24-FD-CA12  residential retail
# Each holds the modelled base costs ('Costs'), the cost drivers as they
# enter the models and in levels ('Cost drivers'), the coefficients of every
# model ('Model coeffs'), the model and triangulation weights and the years
# the scores cover ('Controls') and the efficiency scores ('Efficiency').
#
# Checks: every model is re-estimated from the parsed panel by random
# effects (the Swamy-Arora estimator Ofwat uses) and must reproduce the
# published coefficients; the coefficients must match the rounded values in
# the base cost modelling appendix; the efficiency scores must follow from
# the panel, the coefficients, the weights and the years; the catch-up
# benchmark must be the upper quartile of the triangulated scores.
#
# Needs readxl (not a package dependency).

read_sheet <- function(path, sheet) {
  m <- as.matrix(suppressMessages(readxl::read_excel(
    path, sheet = sheet, col_names = FALSE, col_types = "text"
  )))
  m[is.na(m)] <- ""
  trimws(m)
}

pr24_cost_workbooks <- c(
  water = "ofwat_pr24_ca05", wastewater = "ofwat_pr24_ca08",
  bioresources = "ofwat_pr24_ca93", retail = "ofwat_pr24_ca12"
)

# Ofwat's modelling codes differ from the register in one case.
cost_company <- function(code) ifelse(code == "NWT", "UUW", code)

# Last year of actual data in the estimation sample.
pr24_cost_last_actual <- "2023-24"

# Columns of each sheet: position, variable name, role, and a pattern the
# heading must match. Names follow Ofwat's Stata labels where it gives them;
# a driver's level drops the "ln" of its log.
pr24_cost_spec <- list(
  water = list(
    costs = data.frame(
      col = 4:8,
      variable = c("realbotexwr", "realbotextwd_plus", "realbotexnpw_plus",
                   "realbotexwrp_plus", "realbotexww_plus"),
      pattern = c("^Water resources$", "^Treated water distribution$",
                  "^Network plus$", "^Water resources plus$", "^Wholesale water$"),
      description = c(
        "Modelled base costs: water resources",
        "Modelled base costs: treated water distribution",
        "Modelled base costs: water network plus (raw water distribution, water treatment and treated water distribution)",
        "Modelled base costs: water resources plus (water resources, raw water distribution and water treatment)",
        "Modelled base costs: wholesale water (water resources plus and treated water distribution)"
      )
    ),
    drivers = data.frame(
      col = 4:24,
      variable = c("lnproperties", "lnlengthsofmain", "pctwatertreated36", "lnwac",
                   "lnboosterperlength", "lnAPH_TWD", "lnWAD_MSOAtoLAD_population",
                   "lnWAD_MSOAtoLAD_population2", "lnWAD_MSOA_population",
                   "lnWAD_MSOA_population2", "lnpropperlength", "lnpropperlength2",
                   "properties", "lengthsofmain", NA, "wac", "boosterperlength",
                   "APH_TWD", "WAD_MSOAtoLAD_population", "WAD_MSOA_population",
                   "propperlength"),
      pattern = c("^Number of properties", "^Lengths of main", "^% of water treated",
                  "^Weighted average water treatment", "^Number of booster",
                  "^Average pumping head", "LAD from MSOA$", "LAD from MSOA - squared",
                  "MSOA$", "MSOA - squared", "^Properties per length of mains$",
                  "^Properties per length of mains - squared",
                  "^properties$", "^lengthsofmain$", "^pctwatertreated36$", "^wac$",
                  "^boosterperlength$", "^aphtwd$", "^LADfromMSOA$", "^MSOA$",
                  "^propperlength$")
    )
  ),
  wastewater = list(
    costs = data.frame(
      col = 4:6,
      variable = c("realbotexswc", "realbotexswt", "realbotexwwwnp"),
      pattern = c("^Sewage collection$", "^Sewage treatment$", "^Wastewater network plus$"),
      description = c(
        "Modelled base costs: sewage collection",
        "Modelled base costs: sewage treatment",
        "Modelled base costs: wastewater network plus (sewage collection and sewage treatment)"
      )
    ),
    drivers = data.frame(
      col = 4:23,
      variable = c("lnsewerlength", "lnload", "lndensity", "lnpumpingcapperlength",
                   "pctbands13", "pctnh3below3mg", "lnWAD_MSOAtoLAD_population",
                   "lnWAD_MSOA_population", "lnurbanMSOArainfallperlength", "lnWATS",
                   "sewerlength", "load", "density", "pumpingcapperlength", NA, NA,
                   "WAD_MSOAtoLAD_population", "WAD_MSOA_population",
                   "urbanMSOArainfallperlength", "WATS"),
      pattern = c("^Sewer length$", "^Load$", "^Nr properties/sewer length$",
                  "^Pumping capacity/sewer length$", "^% Load treated in bands 1-3$",
                  "^% Load with ammonia", "LAD from MSOA$", "- MSOA$",
                  "^Urban rainfall per sewer length$", "^Weighted average treatment size$",
                  "^Sewer length$", "^Load$", "^Nr properties/sewer length$",
                  "^Pumping capacity/sewer length$", "^% Load treated in bands 1-3$",
                  "^% Load with ammonia", "LAD from MSOA$", "- MSOA$",
                  "^Urban rainfall per sewer length$", "^Weighted average treatment size$")
    )
  ),
  bioresources = list(
    costs = data.frame(
      col = 4:5,
      variable = c("realbotexbr", "realbotexbr_unit"),
      pattern = c("^Bioresources total cost$", "^Bioresources unit cost$"),
      description = c(
        "Modelled base costs: bioresources",
        "Modelled base costs: bioresources, per tonne of dry solids of sewage sludge produced (realbotexbr divided by sludge)"
      )
    ),
    drivers = data.frame(
      col = 4:13,
      variable = c("lnsludge", "pctbands13", "lnWAD_MSOAtoLAD_population",
                   "lnWAD_MSOA_population", "lnswtwperpro",
                   "sludge", NA, "WAD_MSOAtoLAD_population", "WAD_MSOA_population",
                   "swtwperpro"),
      pattern = c("^Sewage sludge produced$", "^% Load treated in bands 1-3$",
                  "LAD from MSOA$", "- MSOA$", "^Nr of sewage treatment works per property$",
                  "^Sewage sludge produced$", "^% Load treated in bands 1-3$",
                  "LAD from MSOA$", "- MSOA$", "^Nr of sewage treatment works per property$")
    )
  ),
  retail = list(
    costs = data.frame(
      col = 4:6,
      variable = c("DC_t", "OC_tr", "TC_tr"),
      pattern = c("^DC_t$", "^OC_tr$", "^TC_tr$"),
      description = c(
        "Residential retail costs: bad debt costs",
        "Residential retail costs: other costs",
        "Residential retail costs: total costs"
      )
    ),
    drivers = data.frame(
      col = 4:17,
      variable = c("lnrev_hh", "eq_lpcf62", "incomescore_interpolated", "hhdu_hh",
                   "lnhh_t", "Covid20", "Covid21",
                   "rev_hh", NA, NA, NA, "hh_t", NA, NA),
      pattern = c("^lnrev_hh$", "^eq_lpcf62$", "^incomescore_interpolated$", "^hhdu_hh$",
                  "^lnhh_t$", "^Covid20$", "^Covid21$",
                  "^rev_hh$", "^eq_lpcf62$", "^incomescore_interpolated$", "^hhdu_hh$",
                  "^hh_t$", "^Covid20$", "^Covid21$")
    )
  )
)

# Plain descriptions for the drivers, keyed by variable name.
pr24_driver_desc <- c(
  properties = "Connected properties",
  lengthsofmain = "Length of mains",
  pctwatertreated36 = "Share of water treated at complexity levels 3 to 6",
  wac = "Weighted average treatment complexity",
  boosterperlength = "Booster pumping stations per length of mains",
  APH_TWD = "Average pumping head, treated water distribution",
  WAD_MSOAtoLAD_population = "Weighted average density, LAD from MSOA",
  WAD_MSOA_population = "Weighted average density, MSOA",
  propperlength = "Properties per length of mains",
  sewerlength = "Sewer length",
  load = "Load (biochemical oxygen demand)",
  density = "Properties per length of sewer",
  pumpingcapperlength = "Pumping capacity per length of sewer",
  pctbands13 = "Share of load treated in size bands 1 to 3",
  pctnh3below3mg = "Share of load treated to an ammonia consent of 3mg/l or below",
  urbanMSOArainfallperlength = "Urban rainfall (MSOA) per length of sewer",
  WATS = "Weighted average treatment size",
  sludge = "Sewage sludge produced (thousand tonnes of dry solids)",
  swtwperpro = "Sewage treatment works per property",
  rev_hh = "Average bill size",
  eq_lpcf62 = "Share of households with a payment default (Equifax)",
  incomescore_interpolated = "Share of households that are income deprived (income deprivation score, interpolated)",
  hhdu_hh = "Share of households that are dual service customers",
  hh_t = "Households connected (thousands)",
  Covid20 = "Covid-19 dummy for 2019-20",
  Covid21 = "Covid-19 dummy for 2020-21"
)

# Units of the levels, as the workbooks give them ("nr" covers counts and
# ratios alike); sludge is in thousands of tonnes of dry solids.
sheet_unit <- function(u) {
  u <- gsub("\u00a3", "GBP ", u)
  u <- sub("GBP /", "GBP per ", u)
  sub(" per hh$", " per household", u)
}

# First row of company-year data in a sheet: column 1 holds codes such as
# "ANH12"; the retail sheets start in 2013-14.
first_data_row <- function(m) {
  r <- which(grepl("^[A-Z]{3}[0-9]{2}$", m[, 1]))
  stopifnot(length(r) > 0)
  r[1]
}

parse_cost_area <- function(area) {
  path <- fetch_source(pr24_cost_workbooks[[area]])
  spec <- pr24_cost_spec[[area]]

  # Costs, in GBP m at 2022-23 prices.
  co <- read_sheet(path, "Costs")
  stopifnot(any(grepl("2022/23 prices", co[1:3, 1], fixed = TRUE)))
  r0 <- first_data_row(co)
  rows <- r0:max(which(grepl("^[A-Z]{3}[0-9]{2}$", co[, 1])))
  ids <- data.frame(company = co[rows, 2], year = co[rows, 3])
  head_rows <- co[seq_len(r0 - 1), , drop = FALSE]
  costs <- lapply(seq_len(nrow(spec$costs)), function(i) {
    j <- spec$costs$col[i]
    if (!any(grepl(spec$costs$pattern[i], head_rows[, j]))) {
      stop(area, " Costs column ", j, " heading does not match ", spec$costs$pattern[i])
    }
    data.frame(ids, variable = spec$costs$variable[i], value = as.numeric(co[rows, j]))
  })
  costs <- do.call(rbind, costs)
  costs <- costs[costs$year <= pr24_cost_last_actual, ]

  # Cost drivers. Transformed columns come first, then levels; columns with
  # no name repeat a variable already kept.
  cd <- read_sheet(path, grep("^Cost drivers", readxl::excel_sheets(path), value = TRUE))
  r0 <- first_data_row(cd)
  rows <- r0:max(which(grepl("^[A-Z]{3}[0-9]{2}$", cd[, 1])))
  ids <- data.frame(company = cd[rows, 2], year = cd[rows, 3])
  head_rows <- cd[seq_len(r0 - 1), , drop = FALSE]
  drv <- spec$drivers
  units <- cd[r0 - 1, ]
  drivers <- lapply(seq_len(nrow(drv)), function(i) {
    j <- drv$col[i]
    if (!any(grepl(drv$pattern[i], head_rows[, j]))) {
      stop(area, " Cost drivers column ", j, " heading does not match ", drv$pattern[i])
    }
    if (is.na(drv$variable[i])) return(NULL)
    data.frame(ids, variable = drv$variable[i], value = as.numeric(cd[rows, j]),
               sheet_unit = units[[j]], row.names = NULL)
  })
  drivers <- do.call(rbind, drivers)

  # The wastewater and bioresources models use Severn Trent and Hafren
  # Dyfrdwy combined (SVH); their 'Costs' sheets also list the two
  # separately, outside the estimation sample. Keep the modelled entities.
  key_c <- paste(costs$company, costs$year)
  key_d <- paste(drivers$company, drivers$year)
  stopifnot(all(costs$company[!key_c %in% key_d] %in% c("SVE", "HDD")))
  costs <- costs[key_c %in% key_d, ]
  # Retail: Bristol Water's retail business moved into South West Water, so
  # Ofwat's forecasts are for the combined company (SBB) and the separate
  # SWB and BRL forecast rows hold zeros. Keep SWB and BRL for actual years
  # (the estimation sample) and SBB for forecast years only.
  fc <- drivers$year > pr24_cost_last_actual
  drop <- (drivers$company == "SBB" & !fc) | (drivers$company %in% c("SWB", "BRL") & fc & area == "retail")
  drivers <- drivers[!drop, ]
  costs <- costs[costs$company != "SBB", ]

  list(costs = costs, drivers = drivers, path = path)
}

# Model coefficients, long: one row per model and variable.
parse_cost_models <- function(area, path) {
  mc <- read_sheet(path, "Model coeffs")
  model_row <- which(apply(mc, 1, function(r) sum(grepl("^(WRP|TWD|WW|SWC|SWT|WWNP|BR|RDC|ROC|RTC)[0-9]+$", r)) > 1))
  stopifnot(length(model_row) == 1)
  model_cols <- which(grepl("^[A-Z]+[0-9]+$", mc[model_row, ]))
  var_col <- which(apply(mc, 2, function(v) "_cons" %in% v))
  stopifnot(length(var_col) == 1)
  var_rows <- seq(model_row + 1, which(mc[, var_col] == "_cons"))
  var_rows <- var_rows[nzchar(mc[var_rows, var_col]) &
                         !mc[var_rows, var_col] %in% c("Variable code", "Variable name", "depvar")]
  out <- expand.grid(i = var_rows, j = model_cols)
  out <- data.frame(
    area = area,
    model = mc[model_row, out$j],
    variable = mc[out$i, var_col],
    description = mc[out$i, var_col + 1],
    coefficient = suppressWarnings(as.numeric(mc[cbind(out$i, out$j)]))
  )
  out$coefficient[is.na(out$coefficient)] <- 0
  out <- out[out$coefficient != 0 | out$variable == "_cons", ]
  out$variable[out$variable == "_cons"] <- "(Intercept)"
  out
}

# Model weights within each cost group, from the 'Controls' sheet.
parse_cost_weights <- function(path, models) {
  ct <- read_sheet(path, "Controls")
  w <- vapply(models, function(m) {
    hit <- which(ct == m | ct == paste0(m, "_t"), arr.ind = TRUE)
    hit <- hit[order(hit[, 1]), , drop = FALSE][1, ]
    as.numeric(ct[hit[1], hit[2] + 1])
  }, numeric(1))
  stopifnot(!anyNA(w))
  w
}

# Weight of each cost group in the triangulated cost of its area, from the
# 'Controls' sheet: the bottom-up groups add up to one estimate of the area's
# cost and the top-down group is another. Bioresources has a single group.
pr24_top_down <- c("WW", "WWNP", "RTC")
parse_group_weights <- function(path, groups) {
  if (identical(groups, "BR")) return(c(BR = 1))
  ct <- read_sheet(path, "Controls")
  one <- function(label) {
    hit <- which(ct == label, arr.ind = TRUE)
    stopifnot(nrow(hit) == 1)
    as.numeric(ct[hit[1], hit[2] + 1])
  }
  bottom <- one("Bottom up"); top <- one("Top down")
  stopifnot(abs(bottom + top - 1) < 1e-9, sum(groups %in% pr24_top_down) == 1)
  stats::setNames(ifelse(groups %in% pr24_top_down, top, bottom), groups)
}

# Years the efficiency scores cover, from the 'Controls' sheet: five years
# for three of the areas, but the whole panel for bioresources.
parse_eff_years <- function(path) {
  ct <- read_sheet(path, "Controls")
  one <- function(pattern) {
    i <- which(apply(ct, 1, function(r) any(grepl(pattern, r))))
    stopifnot(length(i) == 1)
    y <- grep("^20[0-9]{2}-[0-9]{2}$", ct[i, ], value = TRUE)
    stopifnot(length(y) == 1)
    unname(y)
  }
  c(one("^Efficiency challenge start period$"), one("^Efficiency challenge end period$"))
}

# Random effects (Swamy-Arora, harmonic mean group size for unbalanced
# panels): the estimator of Stata's xtreg, re, which Ofwat uses. As in Stata,
# degrees of freedom come from the rank of each regression, not from its
# number of columns. It matters for the retail models with two Covid-19
# dummies: each marks one year, so a company's averages of the two are equal
# and they are collinear in the between regression.
re_swamy_arora <- function(y, X, g) {
  X <- cbind(`(Intercept)` = 1, X)
  N <- length(y); n <- length(unique(g))
  gm <- function(v) stats::ave(v, g)
  yw <- y - gm(y)
  Xw <- apply(X[, -1, drop = FALSE], 2, function(v) v - gm(v))
  within <- stats::lm.fit(Xw, yw)
  se2 <- sum(within$residuals^2) / (N - n - within$rank)
  first <- !duplicated(g)
  between <- stats::lm.fit(apply(X, 2, gm)[first, , drop = FALSE], gm(y)[first])
  Ti <- as.vector(table(g)[as.character(g)])
  Tbar <- n / sum(1 / as.vector(table(g)))
  su2 <- max(sum(between$residuals^2) / (n - between$rank) - se2 / Tbar, 0)
  theta <- 1 - sqrt(se2 / (Ti * su2 + se2))
  stats::lm.fit(X - theta * apply(X, 2, gm), y - theta * gm(y))$coefficients
}

# Dependent variable of each cost group, from the panel.
pr24_cost_dependent <- function(group) {
  switch(group,
    WRP = "realbotexwrp_plus", TWD = "realbotextwd_plus", WW = "realbotexww_plus",
    SWC = "realbotexswc", SWT = "realbotexswt", WWNP = "realbotexwwwnp",
    BR = "realbotexbr_unit",
    RDC = "DC_t", ROC = "OC_tr", RTC = "TC_tr"
  )
}

pr24_cost_group_name <- c(
  WRP = "Water resources plus", TWD = "Treated water distribution",
  WW = "Wholesale water", SWC = "Sewage collection", SWT = "Sewage treatment",
  WWNP = "Wastewater network plus", BR = "Bioresources (unit cost)",
  RDC = "Residential retail bad debt costs", ROC = "Residential retail other costs",
  RTC = "Residential retail total costs"
)

# Wide estimation data for one area: log cost plus drivers, actual years.
pr24_cost_wide <- function(costs, drivers) {
  d <- rbind(costs[, c("company", "year", "variable", "value")],
             drivers[drivers$year <= pr24_cost_last_actual,
                     c("company", "year", "variable", "value")])
  stats::reshape(d, idvar = c("company", "year"), timevar = "variable",
                 direction = "wide", sep = "__")
}

# Re-estimate every model from the parsed panel. Every coefficient must come
# out within 1e-4 of the published one, relative to its size (Ofwat prints
# about seven significant figures, and the models with squared density terms
# are sensitive to the last of them).
check_cost_models <- function(area, models, costs, drivers) {
  w <- pr24_cost_wide(costs, drivers)
  names(w) <- sub("^value__", "", names(w))
  for (m in unique(models$model)) {
    cf <- models[models$model == m, ]
    group <- sub("[0-9]+$", "", m)
    dep <- w[[pr24_cost_dependent(group)]]
    # Retail models explain cost per household in pounds.
    if (area == "retail") dep <- dep * 1000 / w$hh_t
    vars <- setdiff(cf$variable, "(Intercept)")
    ok <- stats::complete.cases(w[, vars, drop = FALSE]) & !is.na(dep)
    est <- re_swamy_arora(log(dep[ok]), as.matrix(w[ok, vars, drop = FALSE]), w$company[ok])
    pub <- stats::setNames(cf$coefficient, cf$variable)[names(est)]
    rel <- max(abs(est - pub) / pmax(1, abs(pub)))
    if (Sys.getenv("OFWAT_VERBOSE") == "1") message(area, " ", m, ": ", signif(rel, 3))
    if (rel > 1e-4) {
      stop(area, " model ", m, " does not reproduce: max relative difference ",
           signif(rel, 3))
    }
  }
  invisible(TRUE)
}

# Coefficients must match the base cost modelling appendix to the three
# decimals it prints (the appendix drops trailing zeros).
check_cost_appendix <- function(models) {
  lines <- unlist(strsplit(pdftools::pdf_text(fetch_source("ofwat_pr24_cost_appendix")), "\n"))
  txt <- paste(lines, collapse = " ")
  # A value that ends in 5 at the fourth decimal may print either way.
  fmt <- function(x) {
    s <- unique(sprintf("%.3f", x + c(-1e-6, 0, 1e-6)))
    unique(c(s, sub("0+$", "", s), sub("\\.$", "", sub("0+$", "", s))))
  }
  missing <- models[!vapply(models$coefficient, function(x) {
    any(vapply(fmt(x), function(s) grepl(s, txt, fixed = TRUE), logical(1)))
  }, logical(1)), ]
  if (nrow(missing) > 0) {
    print(missing)
    stop("Coefficients not found in the base cost modelling appendix.")
  }
  invisible(TRUE)
}

# Efficiency scores: the unsorted block under "Table 1" of the 'Efficiency'
# sheet (actual over modelled costs, over the years in 'Controls'), and the
# catch-up benchmark from the summary at the top of the sheet.
pr24_eff_levels <- list(
  water = data.frame(
    code = c("^WRP$", "^TWD$", "^WW$", "^WW$"),
    occurrence = c(1, 1, 1, 2),
    level = c("WRP", "TWD", "WW", "wholesale_water"),
    level_name = c("Water resources plus (bottom-up models)",
                   "Treated water distribution (bottom-up models)",
                   "Wholesale water (top-down models)",
                   "Wholesale water, bottom-up and top-down triangulated"),
    catch_up = c(FALSE, FALSE, FALSE, TRUE)
  ),
  wastewater = data.frame(
    code = c("^SWC$", "^SWT$", "^WWNP$", "^Bottom up$", "^WWNP triang"),
    occurrence = 1,
    level = c("SWC", "SWT", "WWNP", "SWC_SWT", "wastewater_network_plus"),
    level_name = c("Sewage collection (bottom-up models)",
                   "Sewage treatment (bottom-up models)",
                   "Wastewater network plus (top-down models)",
                   "Sewage collection plus sewage treatment (bottom-up)",
                   "Wastewater network plus, bottom-up and top-down triangulated"),
    catch_up = c(FALSE, FALSE, FALSE, FALSE, TRUE)
  ),
  bioresources = data.frame(
    code = "^BR$", occurrence = 1, level = "bioresources",
    level_name = "Bioresources (unit cost models)",
    catch_up = TRUE
  ),
  retail = data.frame(
    code = c("^RDC$", "^ROC$", "^ROC\\+RDC$", "^RTC$", "^Triangulat"),
    occurrence = 1,
    level = c("RDC", "ROC", "RDC_ROC", "RTC", "residential_retail"),
    level_name = c("Bad debt costs (bottom-up models)",
                   "Other retail costs (bottom-up models)",
                   "Bad debt plus other costs (bottom-up)",
                   "Total retail costs (top-down models)",
                   "Residential retail, bottom-up and top-down triangulated"),
    catch_up = c(FALSE, FALSE, FALSE, FALSE, TRUE)
  )
)

parse_efficiency <- function(area, path, source_id) {
  ef <- read_sheet(path, "Efficiency")
  # Company rows of the unsorted score block: the second run of company
  # codes (the first is the block of costs over the period).
  is_co <- grepl("^[A-Z]{3}$", ef[, 1]) | grepl("^[A-Z]{3}$", ef[, 2])
  co_col <- if (sum(grepl("^[A-Z]{3}$", ef[, 1])) > sum(grepl("^[A-Z]{3}$", ef[, 2]))) 1 else 2
  runs <- rle(is_co)
  ends <- cumsum(runs$lengths); starts <- ends - runs$lengths + 1
  # Runs of at least five rows: single codes such as "RDC" in a heading are
  # not company rows.
  blocks <- which(runs$values & runs$lengths >= 5)
  stopifnot(length(blocks) >= 2)
  rows <- starts[blocks[2]]:ends[blocks[2]]
  code_row <- rows[1] - 2
  label_row <- rows[1] - 1
  # The block runs from the company column to the first empty heading;
  # bioresources leaves blank columns before its single score.
  cols <- integer(0); j <- co_col + 1
  while (j <= ncol(ef) && nzchar(ef[code_row, j])) { cols <- c(cols, j); j <- j + 1 }
  if (area == "bioresources") cols <- which(ef[code_row, ] == "BR")[1]
  lv <- pr24_eff_levels[[area]]
  period <- paste(parse_eff_years(path), collapse = " to ")
  # Company codes are in column B of every workbook. The retail sheet is read
  # without its empty column A, so its positions are one short.
  col_letter <- function(j) LETTERS[j + 2 - co_col]
  out <- lapply(seq_len(nrow(lv)), function(i) {
    hits <- cols[grepl(lv$code[i], ef[code_row, cols])]
    j <- hits[lv$occurrence[i]]
    if (is.na(j)) stop(area, ": efficiency column ", lv$code[i], " not found")
    data.frame(
      area = area, level = lv$level[i], level_name = lv$level_name[i],
      company = ef[rows, co_col], period = period,
      efficiency_score = as.numeric(ef[rows, j]),
      catch_up = lv$catch_up[i],
      location = sprintf("Sheet 'Efficiency', unsorted efficiency table (rows %d to %d), column %s ('%s')",
                         min(rows), max(rows), col_letter(j), ef[code_row, j])
    )
  })
  out <- do.call(rbind, out)
  # Catch-up benchmark: the upper quartile score, in the summary.
  uq_row <- which(apply(ef, 1, function(r) any(grepl("^upper quartile$", r, ignore.case = TRUE))))[1]
  uq <- as.numeric(ef[uq_row, which(grepl("^upper quartile$", ef[uq_row, ], ignore.case = TRUE)) - 1])
  tri <- out$efficiency_score[out$catch_up]
  stopifnot(abs(stats::quantile(tri, 0.25, type = 7, names = FALSE) - uq) < 1e-9)
  out$benchmark <- ifelse(out$catch_up, uq, NA_real_)
  out$company <- cost_company(out$company)
  out$source_id <- source_id
  out$location[out$catch_up] <- paste0(
    out$location[out$catch_up],
    "; benchmark from the summary at the top of the sheet (upper quartile)"
  )
  out
}

# The scores must follow from the tables in the package: predicted costs are
# exp(prediction), averaged over a group's models with `weight`, multiplied by
# households in the retail models, added up over groups with `group_weight`,
# and set against actual costs summed over the years in `period`.
# Bioresources compares unit costs, so it adds up GBP 000 per tonne.
check_efficiency <- function(area, costs, drivers, models, eff) {
  w <- pr24_cost_wide(costs, drivers); names(w) <- sub("^value__", "", names(w))
  w$company <- cost_company(w$company)
  group_cost <- function(g) {
    b <- models[models$cost_group == g, ]
    one <- function(m) {
      cf <- b[b$model == m, ]
      x <- lapply(cf$variable, function(v) if (v == "(Intercept)") 1 else w[[v]])
      cf$weight[1] * exp(Reduce(`+`, Map(`*`, cf$coefficient, x)))
    }
    pred <- Reduce(`+`, lapply(unique(b$model), one))
    if (area == "retail") pred * w$hh_t / 1000 else pred
  }
  groups <- unique(models$cost_group)
  gw <- models$group_weight[match(groups, models$cost_group)]
  pred <- stats::setNames(lapply(groups, group_cost), groups)
  act <- stats::setNames(lapply(groups, function(g) w[[pr24_cost_dependent(g)]]), groups)
  top <- intersect(groups, c(pr24_top_down, "BR"))
  bottom <- setdiff(groups, top)
  years <- strsplit(eff$period[1], " to ", fixed = TRUE)[[1]]
  keep <- w$year >= years[1] & w$year <= years[2]
  for (l in unique(eff$level)) {
    e <- eff[eff$level == l, ]
    if (l %in% groups) {
      a <- act[[l]]; p <- pred[[l]]
    } else {
      a <- act[[top]]
      p <- if (e$catch_up[1]) Reduce(`+`, Map(`*`, gw, pred)) else Reduce(`+`, pred[bottom])
    }
    s <- tapply(a[keep], w$company[keep], sum) / tapply(p[keep], w$company[keep], sum)
    d <- max(abs(s[e$company] - e$efficiency_score))
    if (Sys.getenv("OFWAT_VERBOSE") == "1") message(area, " ", l, " scores: ", signif(d, 3))
    if (is.na(d) || d > 1e-5) stop(area, ": the ", l, " scores do not follow from the tables")
  }
  invisible(TRUE)
}

build_ofwat_pr24_cost <- function() {
  panel <- list(); vars <- list(); models <- list(); eff <- list()
  for (area in names(pr24_cost_workbooks)) {
    sid <- pr24_cost_workbooks[[area]]
    p <- parse_cost_area(area)
    m <- parse_cost_models(area, p$path)
    check_cost_models(area, m, p$costs, p$drivers)
    w <- parse_cost_weights(p$path, unique(m$model))
    group <- sub("[0-9]+$", "", m$model)
    m$cost_group <- group
    m$cost_group_name <- unname(pr24_cost_group_name[group])
    m$weight <- unname(w[m$model])
    m$group_weight <- unname(parse_group_weights(p$path, unique(group))[group])
    m$dependent <- vapply(group, pr24_cost_dependent, character(1))
    if (area == "retail") m$dependent <- paste0(m$dependent, " per household (", m$dependent, " x 1000 / hh_t)")
    m$sample <- if (area == "retail") "2013-14 to 2023-24" else "2011-12 to 2023-24"
    m$source_id <- sid
    m$location <- sprintf("Sheet 'Model coeffs', column '%s'; weights from sheet 'Controls'", m$model)
    models[[area]] <- m

    cst <- p$costs; drv <- p$drivers
    if (area == "bioresources") {
      # The unit cost is total cost (GBP m) over sludge (thousand tonnes).
      w <- pr24_cost_wide(cst, drv); names(w) <- sub("^value__", "", names(w))
      stopifnot(max(abs(w$realbotexbr / w$sludge - w$realbotexbr_unit)) < 1e-9)
    }
    cst$period <- "actual"
    drv$period <- ifelse(drv$year <= pr24_cost_last_actual, "actual", "forecast")
    rows <- rbind(cst[, c("company", "year", "variable", "value", "period")],
                  drv[, c("company", "year", "variable", "value", "period")])
    rows$area <- area
    rows$company <- cost_company(rows$company)
    panel[[area]] <- rows

    # Dictionary.
    cs <- pr24_cost_spec[[area]]$costs
    cost_unit <- if (area == "bioresources") c("GBP m", "GBP 000 per tonne of dry solids") else rep("GBP m", nrow(cs))
    dv <- unique(drv$variable)
    is_log <- grepl("^ln", dv)
    is_sq <- is_log & grepl("2$", dv) & sub("2$", "", dv) %in% dv
    base <- ifelse(is_log, sub("^ln", "", ifelse(is_sq, sub("2$", "", dv), dv)), dv)
    desc <- unname(pr24_driver_desc[base])
    if (anyNA(desc)) stop("No description for ", paste(dv[is.na(desc)], collapse = ", "))
    su <- drv$sheet_unit[match(dv, drv$variable)]
    unit <- ifelse(is_sq, "log, squared", ifelse(is_log, "log", sheet_unit(su)))
    desc <- ifelse(is_sq, paste0(desc, " (log, squared)"),
                   ifelse(is_log, paste0(desc, " (log)"), desc))
    # The level is in thousands of households; the log is of the number.
    desc[dv == "lnhh_t"] <- "Number of households connected (log)"
    vars[[area]] <- rbind(
      data.frame(area = area, variable = cs$variable, role = "cost",
                 description = cs$description, unit = cost_unit, source_id = sid,
                 location = "Sheet 'Costs'"),
      data.frame(area = area, variable = dv,
                 role = ifelse(is_log, "driver", ifelse(base %in% sub("^ln", "", dv[is_log]), "level", "driver")),
                 description = desc, unit = unit, source_id = sid,
                 location = "Sheet 'Cost drivers'")
    )
    eff[[area]] <- parse_efficiency(area, p$path, sid)
    check_efficiency(area, p$costs, p$drivers, m, eff[[area]])
  }
  panel <- do.call(rbind, panel)
  vars <- do.call(rbind, vars)
  models <- do.call(rbind, models)
  eff <- do.call(rbind, eff)

  check_cost_appendix(models)
  stopifnot(
    !anyNA(panel$value),
    all(panel$variable %in% vars$variable),
    all(models$variable %in% c(vars$variable, "(Intercept)")),
    # Weights within each cost group sum to one.
    all(abs(tapply(models$weight[!duplicated(models$model)],
                   paste(models$area, models$cost_group)[!duplicated(models$model)], sum) - 1) < 1e-9)
  )
  rownames(panel) <- NULL
  list(
    panel = panel[, c("area", "company", "year", "variable", "value", "period")],
    variables = vars,
    models = models[, c("area", "cost_group", "cost_group_name", "group_weight", "model",
                        "weight", "dependent", "variable", "description", "coefficient",
                        "sample", "source_id", "location")],
    efficiency = eff
  )
}
