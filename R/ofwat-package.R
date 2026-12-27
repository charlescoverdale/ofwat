#' ofwat: Curated Price Control Data for Water Companies in England and Wales
#'
#' Curated, sourced tables on the economic regulation of the water and
#' sewerage companies of England and Wales.
#'
#' * [ofwat_companies()]: the regulated companies, their Ofwat codes and
#'   types.
#' * [ofwat_company_events()]: mergers, renames and acquisitions among
#'   them.
#' * [ofwat_determinations()]: headline values from price determinations
#'   and redeterminations.
#' * [ofwat_wacc()]: the allowed return on capital and its components.
#' * [ofwat_cost_panel()], [ofwat_benchmark()] and [ofwat_efficiency()]:
#'   the panel, coefficients and efficiency scores of Ofwat's PR24 base
#'   cost models.
#' * [ofwat_sources()]: the documents behind every value.
#'
#' All data are bundled with the package and nothing is downloaded at run
#' time. Each table is a dated snapshot: the retrieval date of every source
#' document is in [ofwat_sources()].
#'
#' @keywords internal
"_PACKAGE"

# cli's cli_abort(), cli_warn() and cli_inform() call rlang, which cli only suggests
#' @importFrom rlang abort
NULL
