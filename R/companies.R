#' Regulated water companies of England and Wales
#'
#' Returns the 16 regional water and sewerage companies (WaSCs) and water
#' only companies (WoCs) appointed (licensed) under the Water Industry Act
#' 1991, with the three-letter codes Ofwat uses in its data. Bristol Water,
#' which merged into South West Water in 2023 but appears in the
#' determinations as a company of its own, is kept as a former company with
#' the code of its `successor`.
#'
#' The register covers the companies that have price reviews of the kind in
#' [ofwat_determinations()]. It leaves out the smaller providers appointed
#' through "new appointments and variations" (NAVs), and the companies that
#' had merged into another before the PR24 cost models or the
#' redeterminations covered here: [ofwat_company_events()] has those.
#'
#' Codes and legal names follow the company acronyms in Ofwat's PR24
#' glossary, as listed by the CMA (`source_id`), and each company's type
#' is checked against the CMA's PR19 cost models (water and sewerage
#' companies are the ones in the wastewater model). Companies House numbers
#' link to the register; owners are as stated in the company's annual
#' report or performance report, or the Companies House register, at
#' `owner_as_of`, with the document in `owner_url`. Ownership changes, so
#' check `owner_as_of` before relying on it.
#'
#' @param code Optional. Ofwat company codes to keep, for example
#'   `c("ANH", "TMS")`.
#' @param type Optional. `"WaSC"` or `"WoC"`.
#' @param active If `TRUE` (default), only companies that held an
#'   appointment when the register was last checked (December 2026). `FALSE`
#'   returns Bristol Water too.
#'
#' @return A data frame with one row per company and columns:
#' \describe{
#'   \item{code}{Ofwat company code.}
#'   \item{name}{Short name.}
#'   \item{legal_name}{Name of the appointed company.}
#'   \item{type}{`"WaSC"` or `"WoC"`.}
#'   \item{active}{Whether the company held an appointment when the
#'     register was last checked.}
#'   \item{successor}{For a former company, the code of the appointee its
#'     area moved to.}
#'   \item{company_number}{Companies House number of the appointed company.}
#'   \item{trading_names}{Other names used, for example Essex and Suffolk
#'     Water within Northumbrian Water.}
#'   \item{region}{Area served.}
#'   \item{owner}{Ultimate owner, from the document in `owner_url`.}
#'   \item{owner_as_of}{Date of the document the owner is taken from.}
#'   \item{source_id}{Source of the code and legal name; see
#'     [ofwat_sources()].}
#'   \item{company_url}{Companies House record.}
#'   \item{owner_url}{Source of the owner.}
#'   \item{notes}{Sources of the area and owner, former names and caveats.}
#' }
#'
#' @seealso [ofwat_company_events()] for mergers and renames,
#'   [ofwat_determinations()], [ofwat_sources()].
#' @export
#' @examples
#' ofwat_companies()[, c("code", "name", "type")]
#'
#' # Bristol Water and the company its area moved to
#' ofwat_companies("BRL", active = FALSE)[, c("code", "name", "successor")]
ofwat_companies <- function(code = NULL, type = NULL, active = TRUE) {
  .ofwat_flag(active, "active")
  x <- .ofwat_read("companies", character = "company_number")
  valid <- list(code = x$code)
  hint <- NULL
  if (active) {
    x <- x[x$active, , drop = FALSE]
    hint <- "Former companies need {.code active = FALSE}."
  }
  .ofwat_tidy(.ofwat_filter(x, list(code = code, type = type), valid, hint))
}
