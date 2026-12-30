# Allowed return on capital and its components

Returns the allowed return on capital (the weighted average cost of
capital, WACC) set at each price review, with its components: risk-free
rate, total market return, equity risk premium, betas, costs of debt and
equity, notional gearing, and the appointee and wholesale WACC.

## Usage

``` r
ofwat_wacc(review = NULL, component = NULL, decided_by = NULL, company = NULL)
```

## Arguments

- review:

  Price review, for example `"PR19"`. `NULL` (default) for all.

- component:

  Component name, for example `"wacc_appointee"`, `"cost_of_equity"`,
  `"cost_of_debt"`, `"rfr"`, `"tmr"`, `"erp"`, `"asset_beta"`,
  `"equity_beta"` or `"notional_gearing"`.

- decided_by:

  `"Ofwat"`, `"CMA"` or `"Competition Commission"`.

- company:

  Ofwat company code. Keeps only the rows set for that company alone, so
  `NULL` (default) is the usual choice.

## Value

A data frame with columns `review`, `regulator`, `decided_by`,
`company`, `component`, `value`, `basis`, `source_id`, `location` and
`notes`.

## Details

Each value is kept in the price basis in which the decision was set:
RPI-real for PR09 and PR14, CPIH-real for PR19 and PR24 (column
`basis`). Values on different bases are not comparable without
conversion. Rates are fractions (0.042 is 4.2 percent); betas are plain
numbers.

Rows with `company = NA` are the values of a decision that names no
single company. Ofwat's (PR14 to PR24) are for a notional company, and
apply to most of the sector (see below); the CMA's apply only to the
companies that sought the redetermination (four at PR19 and five at
PR24, listed in `notes`). Rows with a company code are values set for
Bristol Water: its own cost of debt and the return that follows in the
CMA's PR19 redetermination, and every value at PR09 and in the CMA's
PR14 redetermination. Asking for another company returns no rows,
because the values set for the sector are in the rows without one. The
`retail_margin_adjustment` is signed so that `wacc_wholesale` equals
`wacc_appointee` plus the adjustment.

**A few companies got more than the sector.** Those returns are not in
the table. At PR14 the wholesale return was 3.7 percent for South West
Water and Affinity Water, and 0.15 points above the 3.6 percent of the
sector for Portsmouth Water and Sembcorp Bournemouth Water (CMA 2015,
Bristol Water, paragraph 2.65). At PR19 Portsmouth Water and South
Staffordshire Water got 0.33 points more on the cost of debt (CMA 2021,
paragraphs 2.120 and 9.913). At PR24 Ofwat looked at claims from
Portsmouth, South Staffordshire and South East Water: its allowed return
appendix has the outcome.

Betas follow the reports: `unlevered_beta` excludes the debt beta term,
and `asset_beta` adds it (`unlevered_beta` plus `debt_beta` times the
gearing of the listed companies it is estimated from,
`comparator_gearing`, up to rounding). Some reviews give only one of the
two, so compare like with like.

In this version, Ofwat's own values appear as reported in CMA and
Competition Commission documents.

## See also

[`ofwat_determinations()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_determinations.md),
[`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md).

Other determinations:
[`ofwat_determinations()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_determinations.md)

## Examples

``` r
# Appointee WACC by review and decision-maker
w <- ofwat_wacc(component = "wacc_appointee")
w[, c("review", "decided_by", "company", "value", "basis")]
#>   review             decided_by company  value     basis
#> 1   PR24                    CMA    <NA> 0.0420 CPIH-real
#> 2   PR24                  Ofwat    <NA> 0.0403 CPIH-real
#> 3   PR19                    CMA    <NA> 0.0320 CPIH-real
#> 4   PR19                  Ofwat    <NA> 0.0296 CPIH-real
#> 5   PR14                  Ofwat    <NA> 0.0374  RPI-real
#> 6   PR19                    CMA     BRL 0.0337 CPIH-real
#> 7   PR14                    CMA     BRL 0.0378  RPI-real
#> 8   PR09 Competition Commission     BRL 0.0500  RPI-real
#> 9   PR09                  Ofwat     BRL 0.0550  RPI-real

# The CMA's PR24 allowed return, component by component
ofwat_wacc("PR24", decided_by = "CMA")[, c("component", "value")]
#>                     component  value
#> 1            notional_gearing 0.5500
#> 2                         rfr 0.0240
#> 3                         tmr 0.0695
#> 4                         erp 0.0455
#> 5              unlevered_beta 0.2950
#> 6                   debt_beta 0.1000
#> 7          comparator_gearing 0.5524
#> 8                  asset_beta 0.3500
#> 9                 equity_beta 0.6600
#> 10    cost_of_equity_midpoint 0.0539
#> 11                  aiming_up 0.0030
#> 12             cost_of_equity 0.0570
#> 13      cost_of_embedded_debt 0.0238
#> 14           cost_of_new_debt 0.0378
#> 15          share_of_new_debt 0.2800
#> 16 additional_borrowing_costs 0.0020
#> 17               cost_of_debt 0.0297
#> 18             wacc_appointee 0.0420
#> 19             wacc_wholesale 0.0420
```
