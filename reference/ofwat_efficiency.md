# PR24 efficiency scores and catch-up benchmarks

Returns each company's efficiency score from Ofwat's PR24 final
determination base cost models, and the catch-up efficiency benchmark
Ofwat set from them.

## Usage

``` r
ofwat_efficiency(area = NULL, company = NULL, catch_up = FALSE)
```

## Arguments

- area:

  Model area: one or more of `"water"`, `"wastewater"`, `"bioresources"`
  and `"retail"`. `NULL` (default) for all.

- company:

  Company code, for example `"ANH"`.

- catch_up:

  If `TRUE`, only the triangulated scores that the catch-up challenge is
  set from. Default `FALSE`.

## Value

A data frame with one row per area, level and company, and columns:

- area:

  Model area.

- level:

  Cost group or triangulated level, for example `"WRP"` or
  `"wholesale_water"`.

- level_name:

  The level in words.

- company:

  Company code.

- period:

  Years the score covers.

- efficiency_score:

  Actual over modelled base costs in those years.

- catch_up:

  `TRUE` for the level the catch-up challenge is set at.

- location:

  Sheet, rows and column in the workbook.

- benchmark:

  Catch-up efficiency benchmark (upper quartile), on `catch_up` rows;
  `NA` otherwise.

- source_id:

  Workbook identifier; see
  [`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md).

## Details

An efficiency score is a company's actual base costs over its modelled
costs: below 1, the company spent less than the models predict. Both are
added up over the years in `period`: the five years 2019-20 to 2023-24
for water, wastewater and retail, but all thirteen years from 2011-12
for bioresources, where what is added up is the cost per tonne of dry
solids of each year. Bioresources scores are therefore not comparable
with the others.

Scores are given for each cost group (bottom-up and top-down) and for
the triangulated level at which Ofwat sets its catch-up challenge
(`catch_up = TRUE`);
[`ofwat_benchmark()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_benchmark.md)
has the weights. The catch-up benchmark is the upper quartile of the
triangulated scores (the score a quarter of the way up from the most
efficient company), and is given on those rows. In the workbooks Ofwat
multiplies the modelled costs of every company by it, including those of
the companies that score below it.

The wastewater and bioresources scores treat Severn Trent and Hafren
Dyfrdwy together, as `"SVH"`; see
[`ofwat_cost_panel()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_cost_panel.md).

## See also

[`ofwat_cost_panel()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_cost_panel.md),
[`ofwat_benchmark()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_benchmark.md).

Other cost assessment:
[`ofwat_benchmark()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_benchmark.md),
[`ofwat_cost_panel()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_cost_panel.md)

## Examples

``` r
# Triangulated wholesale water scores against the benchmark
e <- ofwat_efficiency("water", catch_up = TRUE)
e[order(e$efficiency_score), c("company", "efficiency_score", "benchmark")]
#>    company efficiency_score benchmark
#> 17     SSC        0.7559939 0.9866563
#> 14     PRT        0.8086872 0.9866563
#> 1      ANH        0.9658464 0.9866563
#> 12     AFW        0.9728136 0.9866563
#> 8      TMS        0.9866563 0.9866563
#> 4      UUW        1.0135253 0.9866563
#> 2      HDD        1.0307457 0.9866563
#> 16     SEW        1.0399539 0.9866563
#> 6      SVE        1.0435832 0.9866563
#> 7      SWB        1.0867332 0.9866563
#> 9      WSH        1.0999441 0.9866563
#> 13     BRL        1.1026514 0.9866563
#> 3      NES        1.1117965 0.9866563
#> 11     YKY        1.1162670 0.9866563
#> 10     WSX        1.2988097 0.9866563
#> 15     SES        1.3320307 0.9866563
#> 5      SRN        1.5608368 0.9866563
```
