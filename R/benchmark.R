#' PR24 base cost model coefficients
#'
#' Returns the coefficients of the 43 econometric models Ofwat used to set
#' base cost allowances in its PR24 final determinations, with the weight
#' each model carries within its cost group.
#'
#' Each model explains the log of a modelled base cost with cost drivers,
#' estimated by random effects on the panel in [ofwat_cost_panel()]. For
#' retail the cost is per household, in pounds; for bioresources it is per
#' tonne of dry solids.
#'
#' @section From coefficients to modelled costs:
#' Ofwat's modelled cost for a company and year is built in three steps:
#' \enumerate{
#'   \item The prediction of each model is turned from a log into a cost with
#'     `exp()`. There is no correction for the bias this introduces. In
#'     retail the result is multiplied by the number of households.
#'   \item The models of a cost group are averaged with `weight`.
#'   \item The groups of an area are added up with `group_weight`. The
#'     bottom-up groups (water resources plus and treated water
#'     distribution, for example) together make one estimate of the area's
#'     cost and the top-down group makes another. Each counts for half in
#'     water and wastewater; in retail it is a quarter for bottom-up and
#'     three quarters for top-down.
#' }
#' [ofwat_efficiency()] gives the scores that follow. The package's tests
#' rebuild all of them this way.
#'
#' @section Re-estimating the models:
#' The coefficients are those in the final determination workbooks. All 43
#' models can be re-estimated from the bundled panel to within 1e-4 of them
#' (relative to the size of each coefficient), and the package's tests do
#' so. The coefficients also match the rounded values in Ofwat's base cost
#' modelling decision appendix.
#'
#' The estimator is the random effects one of Swamy and Arora, as in
#' `xtreg, re` in Stata, which Ofwat used. Two details matter:
#' \itemize{
#'   \item Companies have series of different lengths, and the harmonic mean
#'     length enters the variance between companies.
#'   \item Six retail models include a dummy for each of the two Covid-19
#'     years. A company's averages of the two are equal, so they are
#'     collinear in the regression between companies, whose degrees of
#'     freedom must be counted from its rank. Counting its columns moves the
#'     coefficients by up to 3.4 percent, and `plm::plm()` (version 2.6-7)
#'     stops with a singular matrix.
#' }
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
#'   \item{group_weight}{Weight of the cost group in the modelled cost of
#'     its area.}
#'   \item{model}{Model name, for example `"WRP1"`.}
#'   \item{weight}{Weight of the model within its cost group.}
#'   \item{dependent}{Dependent variable (its log is modelled): a variable
#'     in [ofwat_cost_panel()] or, for retail, how to make it from two.}
#'   \item{variable}{Explanatory variable, or `"(Intercept)"`.}
#'   \item{description}{The variable as Ofwat describes it.}
#'   \item{coefficient}{Estimated coefficient.}
#'   \item{sample}{Estimation sample years.}
#'   \item{source_id}{Workbook identifier; see [ofwat_sources()].}
#'   \item{location}{Sheet and column in the workbook.}
#' }
#'
#' @references
#' Ofwat (2024). *PR24 final determinations: Expenditure allowances - Base
#' cost modelling decision appendix*.
#'
#' @family cost assessment
#' @seealso [ofwat_cost_panel()], [ofwat_efficiency()].
#' @export
#' @examples
#' # The wholesale water models and their weights
#' b <- ofwat_benchmark("water")
#' unique(b[, c("model", "cost_group_name", "weight")])
#'
#' # The weight of each cost group in its area
#' unique(ofwat_benchmark()[, c("area", "cost_group", "group_weight")])
#'
#' # One model
#' ofwat_benchmark(model = "WRP1")[, c("variable", "coefficient")]
ofwat_benchmark <- function(area = NULL, model = NULL) {
  .ofwat_tidy(.ofwat_filter(.ofwat_read("benchmark"), list(area = area, model = model)))
}
