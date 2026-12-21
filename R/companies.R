#' Regulated water companies of England and Wales
#'
#' Returns the register of companies holding an appointment (licence) from
#' Ofwat as water and sewerage companies (WaSCs) or water only companies
#' (WoCs), with the three-letter codes Ofwat uses in its data. Former
#' companies that merged into another appointee are kept with
#' `active = FALSE` and the code of their `successor`, so that historical
#' rows in [ofwat_determinations()] can be matched.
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
#' @param active If `TRUE` (default), only companies holding an appointment
#'   today. `FALSE` returns former companies too.
#'
#' @return A data frame with one row per company and columns:
#' \describe{
#'   \item{code}{Ofwat company code.}
#'   \item{name}{Short name.}
#'   \item{legal_name}{Name of the appointed company.}
#'   \item{type}{`"WaSC"` or `"WoC"`.}
#'   \item{active}{Whether the company holds an appointment today.}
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
#' # Former companies and where their areas went
#' co <- ofwat_companies(active = FALSE)
#' co[!co$active, c("code", "name", "successor", "notes")]
ofwat_companies <- function(code = NULL, type = NULL, active = TRUE) {
  if (!is.logical(active) || length(active) != 1L || is.na(active)) {
    cli::cli_abort("{.arg active} must be {.code TRUE} or {.code FALSE}.")
  }
  x <- .ofwat_read("companies", character = "company_number")
  if (active) x <- x[x$active, , drop = FALSE]
  x <- .ofwat_filter(x, "code", code)
  x <- .ofwat_filter(x, "type", type)
  .ofwat_tidy(x)
}
