# PR24 base cost modelling panel

Returns the company-year panel behind Ofwat's PR24 final determination
base cost models: modelled base costs and the cost drivers, for
wholesale water, wastewater network plus, bioresources and residential
retail. Together with
[`ofwat_benchmark()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_benchmark.md)
it is enough to re-estimate Ofwat's econometric models.

## Usage

``` r
ofwat_cost_panel(area = NULL, company = NULL, variable = NULL, period = NULL)
```

## Arguments

- area:

  Model area: one or more of `"water"`, `"wastewater"`, `"bioresources"`
  and `"retail"`. `NULL` (default) for all.

- company:

  Company code, for example `"ANH"`.

- variable:

  Variable name, for example `"realbotexww_plus"`. See the `variable`
  column for names.

- period:

  `"actual"` or `"forecast"`.

## Value

A data frame with one row per company, year and variable, and columns:

- area:

  Model area.

- company:

  Company code (see Details).

- year:

  Financial year, for example `"2023-24"`.

- variable:

  Variable name, following Ofwat's model labels. The prefix `ln` marks a
  log and the suffix `2` a squared log.

- role:

  `"cost"` (a modelled base cost), `"driver"` (as it enters the models)
  or `"level"` (a logged driver in levels).

- description:

  What the variable measures. Names that start with `ln` are logs, and
  `lnhh_t` is the log of the number of households, where `hh_t` is in
  thousands.

- value:

  The value.

- unit:

  Unit as the workbook gives it; `"log"` for logged drivers; `"nr"`
  covers counts and ratios.

- period:

  `"actual"` or `"forecast"` (Ofwat's forecast).

- source_id:

  Workbook identifier; see
  [`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md).

- location:

  The sheet of the workbook.

## Details

The values come from the "model 3" workbooks Ofwat published with its
final determinations in December 2024 (PR24-FD-CA05, CA08, CA93 and
CA12). Costs are in GBP m at 2022-23 prices (CPIH-deflated), with a unit
cost as well for bioresources, and cover the estimation sample: 2011-12
to 2023-24 for the wholesale areas and 2013-14 to 2023-24 for retail.
Cost drivers run on to 2029-30; values after 2023-24 are Ofwat's
forecasts (`period = "forecast"`), used to set allowances.

Drivers appear as they enter the models (logs, squared logs, shares,
dummies; `role = "driver"`) and, where a driver is logged, also in
levels (`role = "level"`). Use
[`ofwat_benchmark()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_benchmark.md)
for which driver enters which model.

Company codes are Ofwat's modelling codes, with United Utilities as
`"UUW"` throughout. Some differ from
[`ofwat_companies()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_companies.md):

- `"SVT"` and `"DVW"` (Severn Trent Water and Dee Valley Water) up to
  2017-18, and `"SVE"` and `"HDD"` from 2018-19, after the two swapped
  their operations either side of the England and Wales border. Ofwat's
  models treat the four as separate companies.

- `"SVH"`: Severn Trent and Hafren Dyfrdwy combined, the unit in the
  wastewater and bioresources models.

- `"SBB"`: South West Water including Bristol Water, in the retail
  forecasts only. The retail models are estimated on South West Water
  (`"SWB"`) and Bristol Water (`"BRL"`) separately.

## See also

[`ofwat_benchmark()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_benchmark.md),
[`ofwat_efficiency()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_efficiency.md).

Other cost assessment:
[`ofwat_benchmark()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_benchmark.md),
[`ofwat_efficiency()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_efficiency.md)

## Examples

``` r
# Wholesale water base costs, 2023-24
p <- ofwat_cost_panel("water", variable = "realbotexww_plus")
p[p$year == "2023-24", c("company", "value", "unit")]
#>     company     value  unit
#> 13      ANH 345.19013 GBP m
#> 19      HDD  27.91271 GBP m
#> 32      NES 366.36698 GBP m
#> 45      UUW 499.63401 GBP m
#> 58      SRN 287.24576 GBP m
#> 71      SVE 643.00040 GBP m
#> 84      SWB 219.07512 GBP m
#> 97      TMS 872.92188 GBP m
#> 110     WSH 303.80522 GBP m
#> 123     WSX 126.81995 GBP m
#> 136     YKY 342.61230 GBP m
#> 149     AFW 229.75094 GBP m
#> 162     BRL  87.40190 GBP m
#> 182     PRT  38.05607 GBP m
#> 195     SES  45.37639 GBP m
#> 208     SEW 152.43993 GBP m
#> 221     SSC  82.36582 GBP m

# The variables in the retail models
r <- ofwat_cost_panel("retail", company = "ANH")
unique(r[, c("variable", "role", "description")])
#>                     variable   role
#> 1                       DC_t   cost
#> 12                     OC_tr   cost
#> 23                     TC_tr   cost
#> 34                  lnrev_hh driver
#> 51                 eq_lpcf62 driver
#> 68  incomescore_interpolated driver
#> 85                   hhdu_hh driver
#> 102                   lnhh_t driver
#> 119                  Covid20 driver
#> 136                  Covid21 driver
#> 153                   rev_hh  level
#> 170                     hh_t  level
#>                                                                               description
#> 1                                                Residential retail costs: bad debt costs
#> 12                                                  Residential retail costs: other costs
#> 23                                                  Residential retail costs: total costs
#> 34                                                                Average bill size (log)
#> 51                                   Share of households with a payment default (Equifax)
#> 68  Share of households that are income deprived (income deprivation score, interpolated)
#> 85                                    Share of households that are dual service customers
#> 102                                                  Number of households connected (log)
#> 119                                                            Covid-19 dummy for 2019-20
#> 136                                                            Covid-19 dummy for 2020-21
#> 153                                                                     Average bill size
#> 170                                                      Households connected (thousands)
```
