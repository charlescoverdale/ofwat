#' Headline values from price determinations
#'
#' Returns headline values from water price reviews in England and Wales:
#' totex allowances, allowed revenue, average bills, capital expenditure
#' and price limits (K), by company and decision. Rows cover Ofwat's final
#' determinations and the redeterminations made on appeal by the
#' Competition and Markets Authority (CMA) and, before 2014, the
#' Competition Commission.
#'
#' Values are reproduced as published, in the price base stated in
#' `price_base`; nothing is converted. Each row names the document and the
#' table it comes from (`source_id`, `location`); see [ofwat_sources()].
#'
#' In this version, Ofwat's own figures appear only for companies that
#' sought a redetermination, as the CMA or the Competition Commission
#' reported them. Those rows have `decided_by = "Ofwat"` and a CMA or
#' Competition Commission `source_id`.
#'
#' The CMA's PR24 enhancement and total totex include "potential further
#' funding" for schemes it moved to Ofwat's gated processes, money that is
#' released only if the schemes go ahead. That amount is given separately
#' as `"totex_enhancement_gated"` (before frontier shift) and flagged in
#' `notes`, so the confirmed allowance can be told apart.
#'
#' At PR14 a company's totex allowance depended on where it chose to sit on
#' Ofwat's totex menu. For Bristol Water, Ofwat's `"totex"` is its
#' baseline (GBP 409m), which is what the CMA compared its own GBP 428.6m
#' with; the allowance after Bristol's menu choice (GBP 437.8m) is
#' `"totex_menu"`.
#'
#' @param review Price review, for example `"PR24"`. `NULL` (default) for
#'   all.
#' @param company Ofwat company code, for example `"ANH"`. See
#'   [ofwat_companies()].
#' @param metric Metric name. One or more of `"totex"`, `"totex_base"`,
#'   `"totex_base_modelled"`, `"totex_base_unmodelled"`,
#'   `"totex_enhancement"`, `"totex_enhancement_gated"`, `"totex_menu"`,
#'   `"totex_other"`, `"allowed_revenue"`, `"average_bill"`, `"capex_net"`
#'   and `"k_factor"`.
#' @param decided_by Body that made the decision: `"Ofwat"`, `"CMA"` or
#'   `"Competition Commission"`.
#'
#' @return A data frame with one row per value and columns:
#' \describe{
#'   \item{review}{Price review (`"PR09"` to `"PR24"`).}
#'   \item{regulator}{Regulator whose price control it is (`"Ofwat"`).}
#'   \item{decided_by}{Body that made the decision.}
#'   \item{stage}{`"final_determination"`, `"final_determination_updated"`
#'     (Ofwat's determination after later adjustments, as reported by the
#'     CMA) or `"redetermination"`.}
#'   \item{company}{Ofwat company code.}
#'   \item{price_control}{`"appointee"`, `"wholesale"` or a wholesale
#'     control (`"water_resources"`, `"water_network_plus"`,
#'     `"wastewater_network_plus"`, `"bioresources"`).}
#'   \item{metric}{What the value measures.}
#'   \item{period}{Price control period (for example `"2025-30"`) or, for
#'     annual values, the charging year (for example `"2011-12"`).}
#'   \item{value}{The value.}
#'   \item{unit}{`"GBP m"`, `"GBP"` or `"rate"` (a fraction: 0.039 is 3.9
#'     percent).}
#'   \item{price_base}{Price base as published.}
#'   \item{source_id}{Document identifier; see [ofwat_sources()].}
#'   \item{location}{Table, row, column and PDF page in the document.}
#'   \item{notes}{Coverage and caveats.}
#' }
#'
#' @family determinations
#' @seealso [ofwat_wacc()], [ofwat_sources()].
#' @export
#' @examples
#' # CMA and Ofwat allowed revenue for the five PR24 disputing companies
#' rev <- ofwat_determinations("PR24", metric = "allowed_revenue")
#' rev[rev$price_control == "appointee", c("company", "decided_by", "stage", "value")]
#'
#' # Bristol Water across three redeterminations
#' ofwat_determinations(company = "BRL", metric = "totex")
ofwat_determinations <- function(review = NULL, company = NULL, metric = NULL,
                                 decided_by = NULL) {
  x <- .ofwat_read("determinations")
  x <- .ofwat_filter(x, "review", review)
  x <- .ofwat_filter(x, "company", company)
  x <- .ofwat_filter(x, "metric", metric)
  x <- .ofwat_filter(x, "decided_by", decided_by)
  .ofwat_tidy(x)
}
