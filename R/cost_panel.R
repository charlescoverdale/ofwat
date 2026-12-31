#' PR24 base cost modelling panel
#'
#' Returns the company-year panel behind Ofwat's PR24 final determination
#' base cost models: modelled base costs and the cost drivers, for
#' wholesale water, wastewater network plus, bioresources and residential
#' retail. Together with [ofwat_benchmark()] it is enough to re-estimate
#' Ofwat's econometric models.
#'
#' The values come from the "model 3" workbooks Ofwat published with its
#' final determinations in December 2024 (PR24-FD-CA05, CA08, CA93 and
#' CA12). Costs are in GBP m at 2022-23 prices (CPIH-deflated), with a unit
#' cost as well for bioresources, and cover the estimation sample:
#' 2011-12 to 2023-24 for the wholesale areas and 2013-14 to 2023-24 for
#' retail. Cost drivers run on to 2029-30; values after 2023-24 are
#' Ofwat's forecasts (`period = "forecast"`), used to set allowances.
#'
#' Drivers appear as they enter the models (logs, squared logs, shares,
#' dummies; `role = "driver"`) and, where a driver is logged, also in
#' levels (`role = "level"`). Use [ofwat_benchmark()] for which driver
#' enters which model.
#'
#' Company codes are Ofwat's modelling codes, with United Utilities as
#' `"UUW"` throughout. Some differ from [ofwat_companies()]:
#' \itemize{
#'   \item `"SVT"` and `"DVW"` (Severn Trent Water and Dee Valley Water) up
#'     to 2017-18, and `"SVE"` and `"HDD"` from 2018-19, after the two
#'     swapped their operations either side of the England and Wales
#'     border. Ofwat's models treat the four as separate companies.
#'   \item `"SVH"`: Severn Trent and Hafren Dyfrdwy combined, the unit in
#'     the wastewater and bioresources models.
#'   \item `"SBB"`: South West Water including Bristol Water, in the retail
#'     forecasts only. The retail models are estimated on South West Water
#'     (`"SWB"`) and Bristol Water (`"BRL"`) separately.
#' }
#'
#' @param area Model area: one or more of `"water"`, `"wastewater"`,
#'   `"bioresources"` and `"retail"`. `NULL` (default) for all.
#' @param company Company code, for example `"ANH"`.
#' @param variable Variable name, for example `"realbotexww_plus"`. See
#'   the `variable` column for names.
#' @param period `"actual"` or `"forecast"`.
#'
#' @return A data frame with one row per company, year and variable, and
#'   columns:
#' \describe{
#'   \item{area}{Model area.}
#'   \item{company}{Company code (see Details).}
#'   \item{year}{Financial year, for example `"2023-24"`.}
#'   \item{variable}{Variable name, following Ofwat's model labels. The
#'     prefix `ln` marks a log and the suffix `2` a squared log.}
#'   \item{role}{`"cost"` (a modelled base cost), `"driver"` (as it enters
#'     the models) or `"level"` (a logged driver in levels).}
#'   \item{description}{What the variable measures. Names that start with
#'     `ln` are logs, and `lnhh_t` is the log of the number of households,
#'     where `hh_t` is in thousands.}
#'   \item{value}{The value.}
#'   \item{unit}{Unit as the workbook gives it; `"log"` for logged
#'     drivers; `"nr"` covers counts and ratios.}
#'   \item{period}{`"actual"` or `"forecast"` (Ofwat's forecast).}
#'   \item{source_id}{Workbook identifier; see [ofwat_sources()].}
#'   \item{location}{The sheet of the workbook.}
#' }
#'
#' @family cost assessment
#' @seealso [ofwat_benchmark()], [ofwat_efficiency()].
#' @export
#' @examples
#' # Wholesale water base costs, 2023-24
#' p <- ofwat_cost_panel("water", variable = "realbotexww_plus")
#' p[p$year == "2023-24", c("company", "value", "unit")]
#'
#' # The variables in the retail models
#' r <- ofwat_cost_panel("retail", company = "ANH")
#' unique(r[, c("variable", "role", "description")])
ofwat_cost_panel <- function(area = NULL, company = NULL, variable = NULL,
                             period = NULL) {
  x <- .ofwat_filter(
    .ofwat_read("cost_panel", ext = ".csv.gz"),
    list(area = area, company = company, variable = variable, period = period),
    hint = .ofwat_model_hint
  )
  v <- .ofwat_read("cost_variables")
  i <- match(paste(x$area, x$variable), paste(v$area, v$variable))
  x$role <- v$role[i]
  x$description <- v$description[i]
  x$unit <- v$unit[i]
  x$source_id <- v$source_id[i]
  x$location <- v$location[i]
  x <- x[, c("area", "company", "year", "variable", "role", "description",
             "value", "unit", "period", "source_id", "location")]
  .ofwat_tidy(x)
}

# Codes in the cost model tables, which differ from the company register.
.ofwat_model_companies <- function() {
  sort(unique(.ofwat_read("cost_panel", ext = ".csv.gz")$company))
}

.ofwat_model_hint <- paste(
  "The cost models use their own company codes in places, for example SVH for",
  "Severn Trent with Hafren Dyfrdwy; see {.code ?ofwat_cost_panel}."
)
