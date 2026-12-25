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

- model:

  Model name, for example `"WRP1"`.

- weight:

  Weight of the model within its cost group.

- dependent:

  Dependent variable (its log is modelled); a variable in
  [`ofwat_cost_panel()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_cost_panel.md).

- variable:

  Explanatory variable, or `"(Intercept)"`.

- description:

  The variable as Ofwat describes it.

- coefficient:

  Estimated coefficient.

- sample:

  Estimation sample years.

- reproduced:

  `TRUE` if re-estimating the model from the panel reproduces Ofwat's
  coefficients to within 1e-4.

- source_id:

  Workbook identifier; see
  [`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md).

- location:

  Sheet and column in the workbook.

## Details

Each model explains the log of a modelled base cost (for retail, the log
of cost per household in pounds) with cost drivers, estimated by random
effects on the panel in
[`ofwat_cost_panel()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_cost_panel.md).
Ofwat averages the predictions of the models in a cost group using
`weight`, then triangulates the bottom-up and top-down groups of each
area; see
[`ofwat_efficiency()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_efficiency.md)
for the resulting efficiency scores.

The coefficients are those in the final determination workbooks. When
the package was built, every model was re-estimated from the panel and
compared with them, and every coefficient was checked against the
rounded values in Ofwat's base cost modelling decision appendix. 37 of
the 43 models reproduce to within 1e-4 (relative to the size of each
coefficient). The six retail models that include the average bill
(`lnrev_hh`) come out within about 3.5 percent: the bill series in the
workbooks appears to differ slightly from the one Ofwat estimated on.
`reproduced` flags which is which.

## References

Ofwat (2024). PR24 final determinations: Expenditure allowances: Base
cost modelling decision appendix.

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

# One model
ofwat_benchmark(model = "WRP1")[, c("variable", "coefficient")]
#>                      variable coefficient
#> 1                lnproperties   1.1028270
#> 2           pctwatertreated36   0.0052550
#> 3  lnWAD_MSOAtoLAD_population  -1.8275080
#> 4 lnWAD_MSOAtoLAD_population2   0.1168952
#> 5                 (Intercept)  -4.5734880
```
