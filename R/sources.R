#' Provenance of the bundled data
#'
#' Returns one row per source document used by the package: publisher,
#' title, publication date, download URL, file name, retrieval date,
#' licence and SHA-256 checksum of the file the values were taken from.
#' Each data row in [ofwat_determinations()], [ofwat_wacc()],
#' [ofwat_companies()], [ofwat_cost_panel()], [ofwat_benchmark()] and
#' [ofwat_efficiency()] carries a `source_id` that matches this table;
#' determinations, allowed returns, coefficients and efficiency scores also
#' carry a `location` naming the table, row, column and page, or the sheet
#' and column of a workbook. Company facts and events carry their own
#' source URLs.
#'
#' The data are curated snapshots, rebuilt by hand when sources change.
#' The `retrieved` date is the vintage of each document.
#'
#' @param dataset Optional. Limit to the documents used by one or more
#'   datasets: `"determinations"`, `"wacc"`, `"companies"`,
#'   `"cost_panel"`, `"benchmark"` or `"efficiency"`.
#'
#' @return A data frame with columns `source_id`, `publisher`, `title`,
#'   `published`, `url`, `page_url`, `file`, `retrieved`, `licence`,
#'   `sha256`, `datasets` and `notes`.
#'
#' @seealso [ofwat_determinations()], [ofwat_wacc()], [ofwat_companies()],
#'   [ofwat_cost_panel()].
#' @export
#' @examples
#' src <- ofwat_sources()
#' src[, c("source_id", "publisher", "published", "licence")]
#'
#' ofwat_sources("wacc")$title
ofwat_sources <- function(dataset = NULL) {
  x <- .ofwat_read("sources")
  if (!is.null(dataset)) {
    valid <- c("determinations", "wacc", "companies", "cost_panel", "benchmark",
               "efficiency")
    if (!is.character(dataset) || !all(dataset %in% valid)) {
      cli::cli_abort("{.arg dataset} must be one or more of {.val {valid}}.")
    }
    used <- strsplit(x$datasets, ";\\s*")
    x <- x[vapply(used, function(u) any(dataset %in% u), logical(1)), , drop = FALSE]
  }
  .ofwat_tidy(x)
}
