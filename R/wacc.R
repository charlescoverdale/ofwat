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
#' Rows with `company = NA` are the industry (notional) values of a
#' decision. Company-specific rows exist where a company was given its own
#' allowance, for example Bristol Water's cost of debt at PR19. The
#' `retail_margin_adjustment` is signed so that `wacc_wholesale` equals
#' `wacc_appointee` plus the adjustment.
#'
#' Betas follow the reports: `unlevered_beta` excludes the debt beta term,
#' and `asset_beta` adds it (`unlevered_beta` plus `debt_beta` times
#' notional gearing, up to rounding). Some reviews give only one of the two. Other
#' summaries, such as the UK Regulators Network's, may quote the asset
#' beta, so compare like with like.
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
#' @param company Ofwat company code for company-specific rows.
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
  x <- .ofwat_read("wacc")
  x <- .ofwat_filter(x, "review", review)
  x <- .ofwat_filter(x, "component", component)
  x <- .ofwat_filter(x, "decided_by", decided_by)
  x <- .ofwat_filter(x, "company", company)
  .ofwat_tidy(x)
}
