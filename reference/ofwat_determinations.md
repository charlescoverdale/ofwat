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

  `"appointee"`, `"wholesale"`, a wholesale control
  (`"water_resources"`, `"water_network_plus"`,
  `"wastewater_network_plus"`, `"bioresources"`,
  `"thames_tideway_tunnel"`), a retail control (`"residential_retail"`,
  `"business_retail"`) or, for PR24 totex, `"wholesale_water"` (water
  resources and water network plus together) and `"retail"` (residential
  and non-household together).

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

For PR24, Ofwat's final determination figures cover the 16 appointed
companies, with totex for Bristol Water separately from South West Water
(17 in all). They come from Ofwat's own publications: totex by price
control after frontier shift and real price effects (Expenditure
allowances summary tables), and allowed revenue by price control and the
average bill, annual and the 2025-30 mean (Key Dataset 2). The CMA's
reports of the same figures for the disputing companies agree to the
CMA's rounding.

Two things to allow for before setting that totex against revenue:

- **Southern Water and Thames Water.** Totex includes the delivery
  mechanism, money for large schemes whose costs were not yet confirmed
  (GBP 537.7m and GBP 1,183.7m). Revenue and bills exclude it, and the
  note gives the appointee revenue including it.

- **South West Water and Bristol Water.** They are one appointee. Total,
  wholesale and retail revenue and bills under `"SWB"` include Bristol,
  and totex does not: add the `"BRL"` rows. Bristol's two wholesale
  water controls are under `"BRL"`. Ofwat's file calls them only South
  West's additional controls 1 and 2; they are matched to Bristol by
  table 2M of South West Water's annual performance report for 2025-26.

Retail totex covers residential and non-household retail together
(`"retail"`), which the revenue figures separate. For earlier reviews,
Ofwat's figures appear only for companies that sought a redetermination,
as the CMA or the Competition Commission reported them.

The CMA's PR24 enhancement and total totex include "potential further
funding" for schemes it moved to Ofwat's gated processes, money that is
released only if the schemes go ahead. That amount is given separately
as `"totex_enhancement_gated"` (before frontier shift) and flagged in
`notes`, so the confirmed allowance can be told apart.

At PR14 a company's totex allowance depended on where it chose to sit on
Ofwat's totex menu. For Bristol Water, Ofwat's `"totex"` is its baseline
(GBP 409m), which is what the CMA compared its own GBP 428.6m with; the
allowance after Bristol's menu choice (GBP 437.8m) is `"totex_menu"`.

## References

Competition and Markets Authority (2026). Water PR24 price
redeterminations: final determinations, Volume 5, Figure 13.2, note 2,
on the delivery mechanism in Southern Water's totex.

South West Water (2026). Annual Performance Report and Regulatory
Reporting 2026, table 2M, pages 145 and 235 of the PDF.
<https://www.bristolwater.co.uk/hubfs/SBB_APR_2026.pdf>.

## See also

[`ofwat_wacc()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_wacc.md),
[`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md).

Other determinations:
[`ofwat_wacc()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_wacc.md)

## Examples

``` r
# CMA and Ofwat allowed revenue for the five PR24 disputing companies
rev <- ofwat_determinations("PR24", metric = "allowed_revenue")
rev <- rev[rev$price_control == "appointee" &
             rev$company %in% c("ANH", "NES", "SEW", "SRN", "WSX"), ]
rev[, c("company", "decided_by", "stage", "value")]
#>     company decided_by                       stage    value
#> 6       ANH        CMA             redetermination 9797.000
#> 7       ANH      Ofwat         final_determination 9634.407
#> 8       ANH      Ofwat final_determination_updated 9647.000
#> 30      NES        CMA             redetermination 5190.000
#> 31      NES      Ofwat         final_determination 5204.734
#> 32      NES      Ofwat final_determination_updated 5199.000
#> 54      SEW        CMA             redetermination 1740.000
#> 55      SEW      Ofwat         final_determination 1678.533
#> 56      SEW      Ofwat final_determination_updated 1679.000
#> 64      SRN        CMA             redetermination 6646.000
#> 65      SRN      Ofwat         final_determination 6466.264
#> 66      SRN      Ofwat final_determination_updated 6491.000
#> 120     WSX        CMA             redetermination 3734.000
#> 121     WSX      Ofwat         final_determination 3631.506
#> 122     WSX      Ofwat final_determination_updated 3628.000

# Ofwat's PR24 totex for every company
tx <- ofwat_determinations("PR24", metric = "totex", decided_by = "Ofwat")
tx[tx$price_control == "appointee" & tx$stage == "final_determination",
   c("company", "value")]
#>    company      value
#> 1      AFW  2341.2995
#> 4      ANH 10970.8566
#> 10     BRL   708.8441
#> 13     HDD   266.3347
#> 18     NES  6153.3049
#> 24     PRT   470.9082
#> 27     SES   366.5245
#> 30     SEW  1821.1680
#> 34     SRN  8530.0432
#> 40     SSC   925.8089
#> 43     SVE 14916.8321
#> 48     SWB  3846.6568
#> 53     TMS 20464.2144
#> 58     UUW 13311.7428
#> 63     WSH  5996.5919
#> 68     WSX  4231.3092
#> 74     YKY  8344.5358

# Bristol Water across three redeterminations
ofwat_determinations(company = "BRL", metric = "totex")
#>   review regulator decided_by               stage company   price_control
#> 1   PR14     Ofwat        CMA     redetermination     BRL       wholesale
#> 2   PR14     Ofwat      Ofwat final_determination     BRL       wholesale
#> 3   PR19     Ofwat        CMA     redetermination     BRL       wholesale
#> 4   PR19     Ofwat      Ofwat final_determination     BRL       wholesale
#> 5   PR24     Ofwat      Ofwat final_determination     BRL       appointee
#> 6   PR24     Ofwat      Ofwat final_determination     BRL          retail
#> 7   PR24     Ofwat      Ofwat final_determination     BRL wholesale_water
#>   metric  period     value  unit            price_base
#> 1  totex 2015-20 428.60000 GBP m  2012-13 prices (RPI)
#> 2  totex 2015-20 409.00000 GBP m  2012-13 prices (RPI)
#> 3  totex 2020-25 432.00000 GBP m 2017-18 CPIH-deflated
#> 4  totex 2020-25 405.00000 GBP m 2017-18 CPIH-deflated
#> 5  totex 2025-30 708.84409 GBP m 2022-23 CPIH-deflated
#> 6  totex 2025-30  64.62125 GBP m 2022-23 CPIH-deflated
#> 7  totex 2025-30 644.22284 GBP m 2022-23 CPIH-deflated
#>                       source_id
#> 1              cma_pr14_bristol
#> 2              cma_pr14_bristol
#> 3                cma_pr19_final
#> 4                cma_pr19_final
#> 5 ofwat_pr24_expenditure_tables
#> 6 ofwat_pr24_expenditure_tables
#> 7 ofwat_pr24_expenditure_tables
#>                                                                                                                                 location
#> 1                                                               Table 11.7 (PDF page 371), row 'Totex', column 'CMA final determination'
#> 2                                                              Table 7.4 (PDF page 273), row 'Totex', column 'Ofwat final determination'
#> 3                                                             Table 13-2 (PDF page 1189), row 'Total totex', column 'CMA final decision'
#> 4                                                                       Table 13-2 (PDF page 1189), row 'Total totex', column 'Ofwat FD'
#> 5                                              Table 55 (sheet 'Table 55 Totex aFS_RPEs'), row 'Bristol Water', column 'Total: Our view'
#> 6 Table 55 (sheet 'Table 55 Totex aFS_RPEs'), row 'Bristol Water', column 'Retail (residential retail + non-household retail): Our view'
#> 7                                    Table 55 (sheet 'Table 55 Totex aFS_RPEs'), row 'Bristol Water', column 'Wholesale water: Our view'
#>                                                                                                                                                                                          notes
#> 1                                                                                                                                                                                         <NA>
#> 2                                                            Ofwat's PR14 FD before Bristol's menu choice, as reported by the CMA. The allowance after the menu choice is metric 'totex_menu'.
#> 3                                                                                                                                                                                         <NA>
#> 4                                                                                          Ofwat's PR19 FD as reported by the CMA (Table 3.2 of Ofwat's company final determination document).
#> 5 Ofwat's view after frontier shift and real price effects (Expenditure allowances summary tables). Excludes the blind year and later adjustments the CMA reports for the disputing companies.
#> 6 Ofwat's view after frontier shift and real price effects (Expenditure allowances summary tables). Excludes the blind year and later adjustments the CMA reports for the disputing companies.
#> 7 Ofwat's view after frontier shift and real price effects (Expenditure allowances summary tables). Excludes the blind year and later adjustments the CMA reports for the disputing companies.
```
