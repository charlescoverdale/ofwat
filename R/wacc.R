#' Allowed return on capital and its components
#'
#' Returns the allowed return on capital (the weighted average cost of
#' capital, WACC) set at each price review, with its components: risk-free
#' rate, total market return, equity risk premium, betas, costs of debt and
#' equity, notional gearing, and the appointee and wholesale WACC.
#'
#' Each value is kept in the price basis in which the decision was set:
#' RPI-real for PR09 and PR14, CPIH-real for PR19 and PR24 (column
#' `basis`). Values on different bases are not comparable without
#' conversion. Rates are fractions (0.042 is 4.2 percent); betas are plain
#' numbers.
#'
#' Rows with `company = NA` are the values of a decision that names no
#' single company. Ofwat's (PR14 to PR24) are for a notional company, and
#' apply to most of the sector (see below); the CMA's apply only to the
#' companies that sought the redetermination (four at PR19 and five at PR24,
#' listed in `notes`).
#' Rows with a company code are values set for Bristol Water: its own cost of
#' debt and the return that follows in the CMA's PR19 redetermination, and
#' every value at PR09 and in the CMA's PR14 redetermination. Asking for another company returns no rows, because the values set for
#' the sector are in the rows without one. The `retail_margin_adjustment` is signed so that `wacc_wholesale` equals
#' `wacc_appointee` plus the adjustment.
#'
#' **A few companies got more than the sector.** Those returns are not in the
#' table. At PR14 the wholesale return was 3.7 percent for South West Water
#' and Affinity Water, and 0.15 points above the 3.6 percent of the sector for
#' Portsmouth Water and Sembcorp Bournemouth Water (CMA 2015, Bristol Water,
#' paragraph 2.65). At PR19 Portsmouth Water and South Staffordshire Water got
#' 0.33 points more on the cost of debt (CMA 2021, paragraphs 2.120 and 9.913).
#' At PR24 Ofwat looked at claims from Portsmouth, South Staffordshire and South
#' East Water: its allowed return appendix has the outcome.
#'
#' Betas follow the reports: `unlevered_beta` excludes the debt beta term,
#' and `asset_beta` adds it (`unlevered_beta` plus `debt_beta` times
#' the gearing of the listed companies it is estimated from,
#' `comparator_gearing`, up to rounding). Some reviews give only one of the two,
#' so compare like with like.
#'
#' In this version, Ofwat's own values appear as reported in CMA and
#' Competition Commission documents.
#'
#' @param review Price review, for example `"PR19"`. `NULL` (default) for
#'   all.
#' @param component Component name, for example `"wacc_appointee"`,
#'   `"cost_of_equity"`, `"cost_of_debt"`, `"rfr"`, `"tmr"`, `"erp"`,
#'   `"asset_beta"`, `"equity_beta"` or `"notional_gearing"`.
#' @param decided_by `"Ofwat"`, `"CMA"` or `"Competition Commission"`.
#' @param company Ofwat company code. Keeps only the rows set for that
#'   company alone, so `NULL` (default) is the usual choice.
#'
#' @return A data frame with columns `review`, `regulator`, `decided_by`,
#'   `company`, `component`, `value`, `basis`, `source_id`, `location`
#'   and `notes`.
#'
#' @family determinations
#' @seealso [ofwat_determinations()], [ofwat_sources()].
#' @export
#' @examples
#' # Appointee WACC by review and decision-maker
#' w <- ofwat_wacc(component = "wacc_appointee")
#' w[, c("review", "decided_by", "company", "value", "basis")]
#'
#' # The CMA's PR24 allowed return, component by component
#' ofwat_wacc("PR24", decided_by = "CMA")[, c("component", "value")]
ofwat_wacc <- function(review = NULL, component = NULL, decided_by = NULL,
                       company = NULL) {
  hint <- if (!is.null(company)) {
    c("Returns set for more than one company have {.code company = NA}. A few companies got more than those: see {.help ofwat_wacc}.")
  }
  x <- .ofwat_filter(
    .ofwat_read("wacc"),
    list(review = review, component = component, decided_by = decided_by, company = company),
    valid = list(company = .ofwat_read("companies")$code), hint = hint
  )
  .ofwat_tidy(x)
}
