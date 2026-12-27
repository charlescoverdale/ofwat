#' Mergers, renames and acquisitions among the water companies
#'
#' Returns the dated history behind the current set of appointees: licence
#' mergers (one appointee taking over another's area), licence variations,
#' renames of an appointed company (including a change between PLC and
#' Limited), and acquisitions of an appointee's group by the owner of
#' another water company. It explains why older data use codes or names that
#' no longer appear in [ofwat_companies()].
#'
#' Coverage starts in 2000. Sales of a company to an owner with no other
#' water company here are not listed; the owner of each company is in
#' [ofwat_companies()]. An event is filed under today's code: Cambridge
#' Water's are under South Staffordshire Water (`"SSC"`), for example.
#' Each row gives the URL of the document the date comes from (legislation,
#' Companies House, the CMA or the company), and `description` says when
#' the date is a stand-in, for example the date an order came into force.
#'
#' @param code Optional. Ofwat company codes. Keeps every event that
#'   concerns any of them.
#' @param event Optional. One or more of `"licence merger"`,
#'   `"licence variation"`, `"rename"` and `"acquisition"`.
#'
#' @return A data frame with one row per event and columns:
#' \describe{
#'   \item{date}{Date of the event, `"YYYY-MM-DD"`.}
#'   \item{event}{Type of event.}
#'   \item{code}{Codes in [ofwat_companies()] of the companies concerned,
#'     separated by `"; "`.}
#'   \item{companies}{Companies involved, by their names at the time; for
#'     a rename, the old name and then the new one.}
#'   \item{description}{What happened.}
#'   \item{source_url}{Document the date is taken from.}
#'   \item{retrieved}{Date the source was checked.}
#' }
#'
#' @seealso [ofwat_companies()].
#' @export
#' @examples
#' ev <- ofwat_company_events()
#' ev[, c("date", "event", "code", "companies")]
#'
#' # How Affinity Water was put together
#' ofwat_company_events("AFW")[, c("date", "event", "description")]
ofwat_company_events <- function(code = NULL, event = NULL) {
  x <- .ofwat_filter(.ofwat_read("company_events"), list(event = event))
  if (!is.null(code)) {
    code <- .ofwat_check(code, .ofwat_read("companies")$code, "code")
    # A merger concerns two codes, separated by "; ".
    codes <- strsplit(x$code, "; ", fixed = TRUE)
    x <- x[vapply(codes, function(cc) any(cc %in% code), logical(1)), , drop = FALSE]
    gone <- setdiff(code, unlist(codes))
    .ofwat_report_gone(list(code = gone)[length(gone) > 0])
  }
  .ofwat_tidy(x)
}
