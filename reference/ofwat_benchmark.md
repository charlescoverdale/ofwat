# PR24 base cost model coefficients

Returns the coefficients of the 43 econometric models Ofwat used to set
base cost allowances in its PR24 final determinations, with the weight
each model carries within its cost group.

## Usage

``` r
ofwat_benchmark(area = NULL, model = NULL)
```

## Arguments

- area:

  Model area: one or more of `"water"`, `"wastewater"`, `"bioresources"`
  and `"retail"`. `NULL` (default) for all.

- model:

  Model name, for example `"WRP1"`.

## Value

A data frame with one row per model and variable, and columns:

- area:

  Model area.

- cost_group:

  Group of models with the same dependent variable, for example `"WRP"`
  (water resources plus).

- cost_group_name:

  The cost group in words.

- group_weight:

  Weight of the cost group in the modelled cost of its area.

- model:

  Model name, for example `"WRP1"`.

- weight:

  Weight of the model within its cost group.

- dependent:

  Dependent variable (its log is modelled): a variable in
  [`ofwat_cost_panel()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_cost_panel.md)
  or, for retail, how to make it from two.

- variable:

  Explanatory variable, or `"(Intercept)"`.

- description:

  The variable as Ofwat describes it.

- coefficient:

  Estimated coefficient.

- sample:

  Estimation sample years.

- source_id:

  Workbook identifier; see
  [`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md).

- location:

  Sheet and column in the workbook.

## Details

Each model explains the log of a modelled base cost with cost drivers,
estimated by random effects on the panel in
[`ofwat_cost_panel()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_cost_panel.md).
For retail the cost is per household, in pounds; for bioresources it is
per tonne of dry solids.

## From coefficients to modelled costs

Ofwat's modelled cost for a company and year is built in three steps:

1.  The prediction of each model is turned from a log into a cost with
    [`exp()`](https://rdrr.io/r/base/Log.html). There is no correction
    for the bias this introduces. In retail the result is multiplied by
    the number of households.

2.  The models of a cost group are averaged with `weight`.

3.  The groups of an area are added up with `group_weight`. The
    bottom-up groups (water resources plus and treated water
    distribution, for example) together make one estimate of the area's
    cost and the top-down group makes another. Each counts for half in
    water and wastewater; in retail it is a quarter for bottom-up and
    three quarters for top-down.

[`ofwat_efficiency()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_efficiency.md)
gives the scores that follow. The package's tests rebuild all of them
this way.

## Re-estimating the models

The coefficients are those in the final determination workbooks. All 43
models can be re-estimated from the bundled panel to within 1e-4 of them
(relative to the size of each coefficient), and the package's tests do
so. The coefficients also match the rounded values in Ofwat's base cost
modelling decision appendix.

The estimator is the random effects one of Swamy and Arora, as in
`xtreg, re` in Stata, which Ofwat used. Two details matter:

- Companies have series of different lengths, and the harmonic mean
  length enters the variance between companies.

- Six retail models include a dummy for each of the two Covid-19 years.
  A company's averages of the two are equal, so they are collinear in
  the regression between companies, whose degrees of freedom must be
  counted from its rank. Counting its columns moves the coefficients by
  up to 3.4 percent, and `plm::plm()` (version 2.6-7) stops with a
  singular matrix.

## References

Ofwat (2024). *PR24 final determinations: Expenditure allowances - Base
cost modelling decision appendix*.

## See also

[`ofwat_cost_panel()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_cost_panel.md),
[`ofwat_efficiency()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_efficiency.md).

Other cost assessment:
[`ofwat_cost_panel()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_cost_panel.md),
[`ofwat_efficiency()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_efficiency.md)

## Examples

``` r
# The wholesale water models and their weights
b <- ofwat_benchmark("water")
unique(b[, c("model", "cost_group_name", "weight")])
#>     model            cost_group_name weight
#> 1    WRP1       Water resources plus 0.1250
#> 6    WRP2       Water resources plus 0.1250
#> 11   WRP3       Water resources plus 0.1250
#> 16   WRP4       Water resources plus 0.1250
#> 21   WRP5       Water resources plus 0.2500
#> 26   WRP6       Water resources plus 0.2500
#> 31   TWD1 Treated water distribution 0.1250
#> 36   TWD2 Treated water distribution 0.1250
#> 41   TWD3 Treated water distribution 0.2500
#> 46   TWD4 Treated water distribution 0.1250
#> 51   TWD5 Treated water distribution 0.1250
#> 56   TWD6 Treated water distribution 0.2500
#> 61    WW1            Wholesale water 0.0625
#> 67    WW2            Wholesale water 0.0625
#> 73    WW3            Wholesale water 0.0625
#> 79    WW4            Wholesale water 0.0625
#> 85    WW5            Wholesale water 0.1250
#> 91    WW6            Wholesale water 0.1250
#> 97    WW7            Wholesale water 0.0625
#> 103   WW8            Wholesale water 0.0625
#> 109   WW9            Wholesale water 0.0625
#> 115  WW10            Wholesale water 0.0625
#> 121  WW11            Wholesale water 0.1250
#> 127  WW12            Wholesale water 0.1250

# The weight of each cost group in its area
unique(ofwat_benchmark()[, c("area", "cost_group", "group_weight")])
#>             area cost_group group_weight
#> 1          water        WRP         0.50
#> 31         water        TWD         0.50
#> 61         water         WW         0.50
#> 133   wastewater        SWC         0.50
#> 148   wastewater        SWT         0.50
#> 156   wastewater       WWNP         0.50
#> 168 bioresources         BR         1.00
#> 176       retail        RDC         0.25
#> 186       retail        ROC         0.25
#> 191       retail        RTC         0.75

# One model
ofwat_benchmark(model = "WRP1")[, c("variable", "coefficient")]
#>                      variable coefficient
#> 1                lnproperties   1.1028270
#> 2           pctwatertreated36   0.0052550
#> 3  lnWAD_MSOAtoLAD_population  -1.8275080
#> 4 lnWAD_MSOAtoLAD_population2   0.1168952
#> 5                 (Intercept)  -4.5734880
```
