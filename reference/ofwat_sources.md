# Provenance of the bundled data

Returns one row per source document used by the package: publisher,
title, publication date, download URL, file name, retrieval date,
licence and SHA-256 checksum of the file the values were taken from.
Each data row in
[`ofwat_determinations()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_determinations.md),
[`ofwat_wacc()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_wacc.md),
[`ofwat_companies()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_companies.md),
[`ofwat_cost_panel()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_cost_panel.md),
[`ofwat_benchmark()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_benchmark.md)
and
[`ofwat_efficiency()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_efficiency.md)
carries a `source_id` that matches this table; determinations, allowed
returns, coefficients and efficiency scores also carry a `location`
naming the table, row, column and page, or the sheet and column of a
workbook. Company facts and events carry their own source URLs.

## Usage

``` r
ofwat_sources(dataset = NULL)
```

## Arguments

- dataset:

  Optional. Limit to the documents used by one or more datasets:
  `"determinations"`, `"wacc"`, `"companies"`, `"cost_panel"`,
  `"benchmark"` or `"efficiency"`.

## Value

A data frame with columns `source_id`, `publisher`, `title`,
`published`, `url`, `page_url`, `file`, `retrieved`, `licence`,
`sha256`, `datasets` and `notes`.

## Details

The data are curated snapshots, rebuilt by hand when sources change. The
`retrieved` date is the vintage of each document.

## See also

[`ofwat_determinations()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_determinations.md),
[`ofwat_wacc()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_wacc.md),
[`ofwat_companies()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_companies.md),
[`ofwat_cost_panel()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_cost_panel.md).

## Examples

``` r
src <- ofwat_sources()
src[, c("source_id", "publisher", "published", "licence")]
#>                        source_id                         publisher  published
#> 1               cma_pr24_summary Competition and Markets Authority 2026-03-10
#> 2                  cma_pr24_vol4 Competition and Markets Authority 2026-03-26
#> 3                  cma_pr24_vol5 Competition and Markets Authority 2026-03-26
#> 4                  cma_pr24_vol6 Competition and Markets Authority 2026-03-26
#> 5                 cma_pr19_final Competition and Markets Authority 2021-03-17
#> 6               cma_pr14_bristol Competition and Markets Authority 2015-10-06
#> 7                cc_pr09_bristol            Competition Commission 2010-08-04
#> 8                ofwat_pr24_ca05                             Ofwat 2024-12-19
#> 9                ofwat_pr24_ca08                             Ofwat 2024-12-19
#> 10               ofwat_pr24_ca93                             Ofwat 2024-12-19
#> 11               ofwat_pr24_ca12                             Ofwat 2024-12-19
#> 12      ofwat_pr24_cost_appendix                             Ofwat 2024-12-19
#> 13 ofwat_pr24_expenditure_tables                             Ofwat 2024-12-19
#> 14      ofwat_pr24_key_dataset_2                             Ofwat    2025-01
#>                                                   licence
#> 1                            Open Government Licence v3.0
#> 2                            Open Government Licence v3.0
#> 3                            Open Government Licence v3.0
#> 4                            Open Government Licence v3.0
#> 5                            Open Government Licence v3.0
#> 6                            Open Government Licence v3.0
#> 7  Crown copyright; Open Government Licence v3.0 (GOV.UK)
#> 8                            Open Government Licence v3.0
#> 9                            Open Government Licence v3.0
#> 10                           Open Government Licence v3.0
#> 11                           Open Government Licence v3.0
#> 12                           Open Government Licence v3.0
#> 13                           Open Government Licence v3.0
#> 14                           Open Government Licence v3.0

ofwat_sources("wacc")$title
#> [1] "Water PR24 references: Final determinations Volume 4: Allowed return (chapter 7)"                                                                     
#> [2] "Anglian Water Services Limited, Bristol Water plc, Northumbrian Water Limited and Yorkshire Water Services Limited price determinations: Final report"
#> [3] "Bristol Water plc: a reference under section 12(3)(a) of the Water Industry Act 1991: Report"                                                         
#> [4] "Bristol Water plc: a reference under section 12(3)(a) of the Water Industry Act 1991: Report"                                                         
```
