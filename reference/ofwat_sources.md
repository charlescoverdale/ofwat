# Provenance of the bundled data

Returns one row per source document used by the package: publisher,
title, publication date, download URL, file name, retrieval date,
licence and SHA-256 checksum of the file the values were taken from.
Each data row in
[`ofwat_determinations()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_determinations.md),
[`ofwat_wacc()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_wacc.md)
and
[`ofwat_companies()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_companies.md)
carries a `source_id` that matches this table; determinations and
allowed returns also carry a `location` naming the table, row, column
and page. Company facts and events carry their own source URLs.

## Usage

``` r
ofwat_sources(dataset = NULL)
```

## Arguments

- dataset:

  Optional. Limit to the documents used by one or more datasets:
  `"determinations"`, `"wacc"` or `"companies"`.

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
[`ofwat_companies()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_companies.md).

## Examples

``` r
src <- ofwat_sources()
src[, c("source_id", "publisher", "published", "licence")]
#>          source_id                         publisher  published
#> 1 cma_pr24_summary Competition and Markets Authority 2026-03-10
#> 2    cma_pr24_vol4 Competition and Markets Authority 2026-03-26
#> 3    cma_pr24_vol5 Competition and Markets Authority 2026-03-26
#> 4    cma_pr24_vol6 Competition and Markets Authority 2026-03-26
#> 5   cma_pr19_final Competition and Markets Authority 2021-03-17
#> 6 cma_pr14_bristol Competition and Markets Authority 2015-10-06
#> 7  cc_pr09_bristol            Competition Commission 2010-08-04
#>                                                  licence
#> 1                           Open Government Licence v3.0
#> 2                           Open Government Licence v3.0
#> 3                           Open Government Licence v3.0
#> 4                           Open Government Licence v3.0
#> 5                           Open Government Licence v3.0
#> 6                           Open Government Licence v3.0
#> 7 Crown copyright; Open Government Licence v3.0 (GOV.UK)

ofwat_sources("wacc")$title
#> [1] "Water PR24 references: Final determinations Volume 4: Allowed return (chapter 7)"                                                                     
#> [2] "Anglian Water Services Limited, Bristol Water plc, Northumbrian Water Limited and Yorkshire Water Services Limited price determinations: Final report"
#> [3] "Bristol Water plc: a reference under section 12(3)(a) of the Water Industry Act 1991: Report"                                                         
#> [4] "Bristol Water plc: a reference under section 12(3)(a) of the Water Industry Act 1991: Report"                                                         
```
