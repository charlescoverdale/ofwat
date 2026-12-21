# Headline values from price determinations

Returns headline values from water price reviews in England and Wales:
totex allowances, allowed revenue, average bills, capital expenditure
and price limits (K), by company and decision. Rows cover Ofwat's final
determinations and the redeterminations made on appeal by the
Competition and Markets Authority (CMA) and, before 2014, the
Competition Commission.

## Usage

``` r
ofwat_determinations(
  review = NULL,
  company = NULL,
  metric = NULL,
  decided_by = NULL
)
```

## Arguments

- review:

  Price review, for example `"PR24"`. `NULL` (default) for all.

- company:

  Ofwat company code, for example `"ANH"`. See
  [`ofwat_companies()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_companies.md).

- metric:

  Metric name. One or more of `"totex"`, `"totex_base"`,
  `"totex_base_modelled"`, `"totex_base_unmodelled"`,
  `"totex_enhancement"`, `"totex_enhancement_gated"`, `"totex_menu"`,
  `"totex_other"`, `"allowed_revenue"`, `"average_bill"`, `"capex_net"`
  and `"k_factor"`.

- decided_by:

  Body that made the decision: `"Ofwat"`, `"CMA"` or
  `"Competition Commission"`.

## Value

A data frame with one row per value and columns:

- review:

  Price review (`"PR09"` to `"PR24"`).

- regulator:

  Regulator whose price control it is (`"Ofwat"`).

- decided_by:

  Body that made the decision.

- stage:

  `"final_determination"`, `"final_determination_updated"` (Ofwat's
  determination after later adjustments, as reported by the CMA) or
  `"redetermination"`.

- company:

  Ofwat company code.

- price_control:

  `"appointee"`, `"wholesale"` or a wholesale control
  (`"water_resources"`, `"water_network_plus"`,
  `"wastewater_network_plus"`, `"bioresources"`).

- metric:

  What the value measures.

- period:

  Price control period (for example `"2025-30"`) or, for annual values,
  the charging year (for example `"2011-12"`).

- value:

  The value.

- unit:

  `"GBP m"`, `"GBP"` or `"rate"` (a fraction: 0.039 is 3.9 percent).

- price_base:

  Price base as published.

- source_id:

  Document identifier; see
  [`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md).

- location:

  Table, row, column and PDF page in the document.

- notes:

  Coverage and caveats.

## Details

Values are reproduced as published, in the price base stated in
`price_base`; nothing is converted. Each row names the document and the
table it comes from (`source_id`, `location`); see
[`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md).

In this version, Ofwat's own figures appear only for companies that
sought a redetermination, as the CMA or the Competition Commission
reported them. Those rows have `decided_by = "Ofwat"` and a CMA or
Competition Commission `source_id`.

The CMA's PR24 enhancement and total totex include "potential further
funding" for schemes it moved to Ofwat's gated processes, money that is
released only if the schemes go ahead. That amount is given separately
as `"totex_enhancement_gated"` (before frontier shift) and flagged in
`notes`, so the confirmed allowance can be told apart.

At PR14 a company's totex allowance depended on where it chose to sit on
Ofwat's totex menu. For Bristol Water, Ofwat's `"totex"` is its baseline
(GBP 409m), which is what the CMA compared its own GBP 428.6m with; the
allowance after Bristol's menu choice (GBP 437.8m) is `"totex_menu"`.

## See also

[`ofwat_wacc()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_wacc.md),
[`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md).

Other determinations:
[`ofwat_wacc()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_wacc.md)

## Examples

``` r
# CMA and Ofwat allowed revenue for the five PR24 disputing companies
rev <- ofwat_determinations("PR24", metric = "allowed_revenue")
rev[rev$price_control == "appointee", c("company", "decided_by", "stage", "value")]
#>    company decided_by                       stage value
#> 1      ANH        CMA             redetermination  9797
#> 2      ANH      Ofwat         final_determination  9634
#> 3      ANH      Ofwat final_determination_updated  9647
#> 9      NES        CMA             redetermination  5190
#> 10     NES      Ofwat         final_determination  5205
#> 11     NES      Ofwat final_determination_updated  5199
#> 17     SEW        CMA             redetermination  1740
#> 18     SEW      Ofwat         final_determination  1679
#> 19     SEW      Ofwat final_determination_updated  1679
#> 23     SRN        CMA             redetermination  6646
#> 24     SRN      Ofwat         final_determination  6466
#> 25     SRN      Ofwat final_determination_updated  6491
#> 31     WSX        CMA             redetermination  3734
#> 32     WSX      Ofwat         final_determination  3632
#> 33     WSX      Ofwat final_determination_updated  3628

# Bristol Water across three redeterminations
ofwat_determinations(company = "BRL", metric = "totex")
#>   review regulator decided_by               stage company price_control metric
#> 1   PR14     Ofwat        CMA     redetermination     BRL     wholesale  totex
#> 2   PR14     Ofwat      Ofwat final_determination     BRL     wholesale  totex
#> 3   PR19     Ofwat        CMA     redetermination     BRL     wholesale  totex
#> 4   PR19     Ofwat      Ofwat final_determination     BRL     wholesale  totex
#>    period value  unit            price_base        source_id
#> 1 2015-20 428.6 GBP m  2012-13 prices (RPI) cma_pr14_bristol
#> 2 2015-20 409.0 GBP m  2012-13 prices (RPI) cma_pr14_bristol
#> 3 2020-25 432.0 GBP m 2017-18 CPIH-deflated   cma_pr19_final
#> 4 2020-25 405.0 GBP m 2017-18 CPIH-deflated   cma_pr19_final
#>                                                                     location
#> 1   Table 11.7 (PDF page 371), row 'Totex', column 'CMA final determination'
#> 2  Table 7.4 (PDF page 273), row 'Totex', column 'Ofwat final determination'
#> 3 Table 13-2 (PDF page 1189), row 'Total totex', column 'CMA final decision'
#> 4           Table 13-2 (PDF page 1189), row 'Total totex', column 'Ofwat FD'
#>                                                                                                                               notes
#> 1                                                                                                                              <NA>
#> 2 Ofwat's PR14 FD before Bristol's menu choice, as reported by the CMA. The allowance after the menu choice is metric 'totex_menu'.
#> 3                                                                                                                              <NA>
#> 4                               Ofwat's PR19 FD as reported by the CMA (Table 3.2 of Ofwat's company final determination document).
```
