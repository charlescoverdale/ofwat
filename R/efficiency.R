#' PR24 efficiency scores and catch-up benchmarks
#'
#' Returns each company's efficiency score from Ofwat's PR24 final
#' determination base cost models, and the catch-up efficiency benchmark
#' Ofwat set from them.
#'
#' An efficiency score is a company's actual base costs over its modelled
#' costs for the five years 2019-20 to 2023-24: below 1, the company spent
#' less than the models predict. Scores are given for each cost group
#' (bottom-up and top-down) and for the triangulated level at which Ofwat
#' applies its catch-up challenge (`catch_up = TRUE`). The catch-up
#' benchmark is the upper quartile of the triangulated scores (the score
#' a quarter of the way up from the most efficient company), and is given
#' on those rows.
#'
#' The wastewater and bioresources scores treat Severn Trent and Hafren
#' Dyfrdwy together, as `"SVH"`; see [ofwat_cost_panel()].
#'
#' @param area Model area: one or more of `"water"`, `"wastewater"`,
#'   `"bioresources"` and `"retail"`. `NULL` (default) for all.
#' @param company Company code, for example `"ANH"`.
#' @param catch_up If `TRUE`, only the triangulated scores that the
#'   catch-up challenge applies to. Default `FALSE`.
#'
#' @return A data frame with one row per area, level and company, and
#'   columns:
#' \describe{
#'   \item{area}{Model area.}
#'   \item{level}{Cost group or triangulated level, for example `"WRP"` or
#'     `"wholesale_water"`.}
#'   \item{level_name}{The level in words.}
#'   \item{company}{Company code.}
#'   \item{efficiency_score}{Actual over modelled base costs, 2019-20 to
#'     2023-24.}
#'   \item{catch_up}{`TRUE` for the level the catch-up challenge applies
#'     to.}
#'   \item{location}{Sheet, rows and column in the workbook.}
#'   \item{benchmark}{Catch-up efficiency benchmark (upper quartile), on
#'     `catch_up` rows; `NA` otherwise.}
#'   \item{source_id}{Workbook identifier; see [ofwat_sources()].}
#' }
#'
#' @family cost assessment
#' @seealso [ofwat_cost_panel()], [ofwat_benchmark()].
#' @export
#' @examples
#' # Triangulated wholesale water scores against the benchmark
#' e <- ofwat_efficiency("water", catch_up = TRUE)
#' e[order(e$efficiency_score), c("company", "efficiency_score", "benchmark")]
ofwat_efficiency <- function(area = NULL, company = NULL, catch_up = FALSE) {
  if (!is.logical(catch_up) || length(catch_up) != 1 || is.na(catch_up)) {
    cli::cli_abort("{.arg catch_up} must be {.code TRUE} or {.code FALSE}.")
  }
  x <- .ofwat_read("efficiency")
  x <- .ofwat_filter(x, "area", area)
  x <- .ofwat_filter(x, "company", company)
  if (catch_up) x <- x[x$catch_up, , drop = FALSE]
  .ofwat_tidy(x)
}
