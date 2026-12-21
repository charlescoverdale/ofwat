#' PR24 base cost model coefficients
#'
#' Returns the coefficients of the 43 econometric models Ofwat used to set
#' base cost allowances in its PR24 final determinations, with the weight
#' each model carries within its cost group.
#'
#' Each model explains the log of a modelled base cost (for retail, the log
#' of cost per household in pounds) with cost drivers, estimated by random
#' effects on the panel in [ofwat_cost_panel()]. Ofwat averages the
#' predictions of the models in a cost group using `weight`, then
#' triangulates the bottom-up and top-down groups of each area; see
#' [ofwat_efficiency()] for the resulting efficiency scores.
#'
#' The coefficients are those in the final determination workbooks. When
#' the package was built, every model was re-estimated from the panel and
#' compared with them, and every coefficient was checked against the
#' rounded values in Ofwat's base cost modelling decision appendix. 37 of
#' the 43 models reproduce to within 1e-4 (relative to the size of each
#' coefficient). The six retail models that include the average bill
#' (`lnrev_hh`) come out within about 3.5 percent: the bill series in the
#' workbooks appears to differ slightly from the one Ofwat estimated on.
#' `reproduced` flags which is which.
#'
#' @param area Model area: one or more of `"water"`, `"wastewater"`,
#'   `"bioresources"` and `"retail"`. `NULL` (default) for all.
#' @param model Model name, for example `"WRP1"`.
#'
#' @return A data frame with one row per model and variable, and columns:
#' \describe{
#'   \item{area}{Model area.}
#'   \item{cost_group}{Group of models with the same dependent variable,
#'     for example `"WRP"` (water resources plus).}
#'   \item{cost_group_name}{The cost group in words.}
#'   \item{model}{Model name, for example `"WRP1"`.}
#'   \item{weight}{Weight of the model within its cost group.}
#'   \item{dependent}{Dependent variable (its log is modelled); a variable
#'     in [ofwat_cost_panel()].}
#'   \item{variable}{Explanatory variable, or `"(Intercept)"`.}
#'   \item{description}{The variable as Ofwat describes it.}
#'   \item{coefficient}{Estimated coefficient.}
#'   \item{sample}{Estimation sample years.}
#'   \item{reproduced}{`TRUE` if re-estimating the model from the panel
#'     reproduces Ofwat's coefficients to within 1e-4.}
#'   \item{source_id}{Workbook identifier; see [ofwat_sources()].}
#'   \item{location}{Sheet and column in the workbook.}
#' }
#'
#' @references
#' Ofwat (2024). PR24 final determinations: Expenditure allowances: Base
#' cost modelling decision appendix.
#'
#' @family cost assessment
#' @seealso [ofwat_cost_panel()], [ofwat_efficiency()].
#' @export
#' @examples
#' # The wholesale water models and their weights
#' b <- ofwat_benchmark("water")
#' unique(b[, c("model", "cost_group_name", "weight")])
#'
#' # One model
#' ofwat_benchmark(model = "WRP1")[, c("variable", "coefficient")]
ofwat_benchmark <- function(area = NULL, model = NULL) {
  x <- .ofwat_read("benchmark")
  x <- .ofwat_filter(x, "area", area)
  x <- .ofwat_filter(x, "model", model)
  .ofwat_tidy(x)
}
