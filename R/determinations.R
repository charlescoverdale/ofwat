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
#' For PR24, Ofwat's final determination figures cover the 16 appointed
#' companies, with totex for Bristol Water separately from South West Water
#' (17 in all). They come from Ofwat's own publications: totex by price
#' control after
#' frontier shift and real price effects (Expenditure allowances summary
#' tables), and allowed revenue by price control and the average bill,
#' annual and the 2025-30 mean (Key Dataset 2). The CMA's reports of the
#' same figures for the disputing companies agree to the CMA's rounding.
#'
#' Two things to allow for before setting that totex against revenue:
#' * **Southern Water and Thames Water.** Totex includes the delivery
#'   mechanism, money for large schemes whose costs were not yet confirmed
#'   (GBP 537.7m and GBP 1,183.7m). Revenue and bills exclude it, and the note
#'   gives the appointee revenue including it.
#' * **South West Water and Bristol Water.** They are one appointee. Total,
#'   wholesale and retail revenue and bills under `"SWB"` include Bristol, and
#'   totex does not: add the `"BRL"` rows. Bristol's two wholesale water
#'   controls are under `"BRL"`. Ofwat's file calls them only South West's
#'   additional controls 1 and 2; they are matched to Bristol by table 2M of South
#'   West Water's annual performance report for 2025-26.
#'
#' Retail totex covers
#' residential and non-household retail together (`"retail"`), which the
#' revenue figures separate. For earlier reviews, Ofwat's figures appear
#' only for companies that sought a redetermination, as the CMA or the
#' Competition Commission reported them.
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
#'   \item{price_control}{`"appointee"`, `"wholesale"`, a wholesale
#'     control (`"water_resources"`, `"water_network_plus"`,
#'     `"wastewater_network_plus"`, `"bioresources"`,
#'     `"thames_tideway_tunnel"`), a retail
#'     control (`"residential_retail"`, `"business_retail"`) or, for PR24
#'     totex, `"wholesale_water"` (water resources and water network plus
#'     together) and `"retail"` (residential and non-household together).}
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
#' @references
#' Competition and Markets Authority (2026). Water PR24 price
#' redeterminations: final determinations, Volume 5, Figure 13.2, note 2, on
#' the delivery mechanism in Southern Water's totex.
#'
#' South West Water (2026). Annual Performance Report and Regulatory Reporting
#' 2026, table 2M, pages 145 and 235 of the PDF.
#' <https://www.bristolwater.co.uk/hubfs/SBB_APR_2026.pdf>.
#' @examples
#' # CMA and Ofwat allowed revenue for the five PR24 disputing companies
#' rev <- ofwat_determinations("PR24", metric = "allowed_revenue")
#' rev <- rev[rev$price_control == "appointee" &
#'              rev$company %in% c("ANH", "NES", "SEW", "SRN", "WSX"), ]
#' rev[, c("company", "decided_by", "stage", "value")]
#'
#' # Ofwat's PR24 totex for every company
#' tx <- ofwat_determinations("PR24", metric = "totex", decided_by = "Ofwat")
#' tx[tx$price_control == "appointee" & tx$stage == "final_determination",
#'    c("company", "value")]
#'
#' # Bristol Water across three redeterminations
#' ofwat_determinations(company = "BRL", metric = "totex")
ofwat_determinations <- function(review = NULL, company = NULL, metric = NULL,
                                 decided_by = NULL) {
  x <- .ofwat_filter(
    .ofwat_read("determinations"),
    list(review = review, company = company, metric = metric, decided_by = decided_by),
    hint = "Before PR24 the table covers only companies that sought a redetermination."
  )
  .ofwat_tidy(x)
}
