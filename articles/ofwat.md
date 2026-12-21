# Getting started with ofwat

``` r

library(ofwat)
```

## What the package holds

Ofwat sets price controls for the water and sewerage companies of
England and Wales every five years. Each control fixes how much a
company may spend (totex), how much revenue it may collect, and the
return it may earn on its regulatory capital value. A company that
rejects Ofwat’s final determination can ask for a redetermination: by
the Competition Commission until 2014, and by the Competition and
Markets Authority (CMA) since.

`ofwat` bundles those numbers as tidy tables. Nothing is downloaded when
you call a function: the tables are curated snapshots, rebuilt by hand
from the source documents, and every value records where it came from.

| Function | Returns |
|----|----|
| [`ofwat_companies()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_companies.md) | The regulated companies, with Ofwat codes, type and owner |
| [`ofwat_company_events()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_company_events.md) | Licence mergers, renames and acquisitions since 2000 |
| [`ofwat_determinations()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_determinations.md) | Totex, allowed revenue, average bills and price limits |
| [`ofwat_wacc()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_wacc.md) | The allowed return on capital and its components |
| [`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md) | The documents behind every value |

This version is built from the CMA and Competition Commission reports:
PR09 (Bristol Water, 2010), PR14 (Bristol Water, 2015), PR19 (Anglian,
Bristol, Northumbrian and Yorkshire, 2021) and PR24 (Anglian,
Northumbrian, South East, Southern and Wessex, 2026). Ofwat’s own
figures appear as those reports state them. Ofwat’s own tables for every
company are planned for a later release.

## The companies

Sixteen companies hold an appointment today: eleven water and sewerage
companies (WaSCs) and five water only companies (WoCs). Ofwat’s data use
a three-letter code for each.

``` r

co <- ofwat_companies()
co[, c("code", "name", "type", "owner")]
#>    code               name type
#> 1   AFW     Affinity Water  WoC
#> 2   ANH      Anglian Water WaSC
#> 3   HDD     Hafren Dyfrdwy WaSC
#> 4   NES Northumbrian Water WaSC
#> 5   PRT   Portsmouth Water  WoC
#> 6   SES          SES Water  WoC
#> 7   SEW   South East Water  WoC
#> 8   SRN     Southern Water WaSC
#> 9   SSC South Staffs Water  WoC
#> 10  SVE       Severn Trent WaSC
#> 11  SWB   South West Water WaSC
#> 12  TMS       Thames Water WaSC
#> 13  UUW   United Utilities WaSC
#> 14  WSH        Welsh Water WaSC
#> 15  WSX       Wessex Water WaSC
#> 16  YKY    Yorkshire Water WaSC
#>                                                                                                                   owner
#> 1                               Daiwater Investment Limited, owned by funds of CVC DIF, HICL Infrastructure and Allianz
#> 2                                         Anglian Water Group Limited (Jersey), owned by a consortium of five investors
#> 3                                                                                             Severn Trent Plc (listed)
#> 4               Northumbrian Water Group Limited; ultimate controllers CK Hutchison Holdings, CK Asset Holdings and KKR
#> 5                                        Ancala Fornia Topco Pte Limited (Singapore), controlled by Ancala Partners LLP
#> 6                                                                                             Pennon Group plc (listed)
#> 7                 Owned jointly by Utilities Trust of Australia, the NatWest Group Pension Fund and Desjardins entities
#> 8                   Greensands Holdings Limited (Jersey), about 87% held by funds managed by Macquarie Asset Management
#> 9                                                              Hydriades IV Limited, controlled by AIP Holdings Limited
#> 10                                                                                            Severn Trent Plc (listed)
#> 11                                                                                            Pennon Group plc (listed)
#> 12 Kemble Water Holdings Limited, owned by nine shareholders (largest OMERS and the Universities Superannuation Scheme)
#> 13                                                                                  United Utilities Group PLC (listed)
#> 14                                  Glas Cymru Holdings Cyfyngedig, a company limited by guarantee with no shareholders
#> 15                                                            YTL Power International Berhad (listed on Bursa Malaysia)
#> 16                                                  Kelda Holdings Limited (Jersey), with no ultimate controlling party
```

Bristol Water (`BRL`) appears in the older determinations. It merged
into South West Water in 2023 but is still reported as a separate price
control, so it is kept as a former company:

``` r

bristol <- ofwat_companies("BRL", active = FALSE)
bristol[, c("code", "legal_name", "successor")]
#>   code                                        legal_name successor
#> 1  BRL South West Water Limited trading as Bristol Water       SWB
```

[`ofwat_company_events()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_company_events.md)
dates each merger, so older data can be matched to today’s companies:

``` r

ev <- ofwat_company_events(event = "licence merger")
ev[, c("date", "code", "companies")]
#>         date     code
#> 1 2000-04-01      ANH
#> 2 2000-04-01      NES
#> 3 2000-04-01      YKY
#> 4 2000-10-01      AFW
#> 5 2007-12-14      SEW
#> 6 2012-07-27      AFW
#> 7 2013-04-01      SSC
#> 8 2023-02-01 BRL; SWB
#>                                                                                 companies
#> 1                                    Hartlepool Water plc; Anglian Water Services Limited
#> 2                                 Essex and Suffolk Water plc; Northumbrian Water Limited
#> 3                                   York Waterworks plc; Yorkshire Water Services Limited
#> 4                                     North Surrey Water Limited; Three Valleys Water PLC
#> 5                                        Mid Kent Water Limited; South East Water Limited
#> 6 Veolia Water East Limited; Veolia Water Southeast Limited; Veolia Water Central Limited
#> 7                                      Cambridge Water PLC; South Staffordshire Water PLC
#> 8                                             Bristol Water plc; South West Water Limited
```

## Determinations: Ofwat and the CMA side by side

[`ofwat_determinations()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_determinations.md)
returns one row per value. `decided_by` says who set it and `stage`
which decision it belongs to. For PR24 there are three figures per
company: Ofwat’s final determination of December 2024, Ofwat’s
determination as updated afterwards, and the CMA’s redetermination of
March 2026.

``` r

rev <- ofwat_determinations("PR24", metric = "allowed_revenue")
rev <- rev[rev$price_control == "appointee", ]
wide <- reshape(rev[, c("company", "stage", "value")], idvar = "company",
                timevar = "stage", direction = "wide")
names(wide) <- sub("value.", "", names(wide), fixed = TRUE)
wide$change <- wide$redetermination - wide$final_determination_updated
wide$change_pct <- round(100 * wide$change / wide$final_determination_updated, 1)
wide
#>    company redetermination final_determination final_determination_updated change
#> 1      ANH            9797                9634                        9647    150
#> 9      NES            5190                5205                        5199     -9
#> 17     SEW            1740                1679                        1679     61
#> 23     SRN            6646                6466                        6491    155
#> 31     WSX            3734                3632                        3628    106
#>    change_pct
#> 1         1.6
#> 9        -0.2
#> 17        3.6
#> 23        2.4
#> 31        2.9
sum(wide$change)
#> [1] 463
```

The CMA allowed the five companies GBP 463m more revenue over 2025-30
than Ofwat’s updated determination, in 2022-23 prices. Northumbrian
ended up with slightly less: the CMA moved one of its large schemes into
a “gated” process, where funding is released once costs are clearer.

Totex splits into base costs (running and maintaining the existing
system) and enhancement (new obligations and improvements). The CMA’s
enhancement figures include “potential further funding” for schemes it
moved into Ofwat’s gated processes: money released only if those schemes
go ahead. That amount is a separate metric, so the confirmed change can
be told apart:

``` r

tx <- ofwat_determinations("PR24", metric = c("totex_base", "totex_enhancement",
                                              "totex_enhancement_gated"))
tx <- reshape(tx[, c("company", "metric", "decided_by", "value")],
              idvar = c("company", "metric"), timevar = "decided_by",
              direction = "wide")
tx[order(tx$metric, tx$company), ]
#>    company                  metric value.CMA value.Ofwat
#> 1      ANH              totex_base      5992        5985
#> 6      NES              totex_base      3443        3533
#> 11     SEW              totex_base      1265        1250
#> 16     SRN              totex_base      4068        3986
#> 21     WSX              totex_base      2175        2181
#> 3      ANH       totex_enhancement      5195        4942
#> 8      NES       totex_enhancement      3110        2642
#> 13     SEW       totex_enhancement       690         566
#> 18     SRN       totex_enhancement      4796        4574
#> 23     WSX       totex_enhancement      2370        2093
#> 5      ANH totex_enhancement_gated       184          NA
#> 10     NES totex_enhancement_gated       450          NA
#> 15     SEW totex_enhancement_gated        40          NA
#> 20     SRN totex_enhancement_gated       223          NA
#> 25     WSX totex_enhancement_gated         0          NA
```

Northumbrian’s CMA enhancement total of GBP 3,110m includes GBP 450m of
gated funding, which is why its totex rises while its confirmed revenue
falls.

Values are kept in the price base in which they were published (the
`price_base` column). PR24 figures are in 2022-23 prices deflated by
CPIH, PR19 figures in 2017-18 prices, and older reviews in RPI terms, so
convert before comparing across reviews.

## The allowed return

[`ofwat_wacc()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_wacc.md)
holds the weighted average cost of capital and its components. Rates are
decimals (0.042 is 4.2%). The `basis` column matters: up to PR14 Ofwat
set the return in RPI-real terms, and from PR19 in CPIH-real terms.

``` r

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
```

A missing `company` is the return set for the whole sector; a code is a
return specific to that company. Compare the components of the PR24
return:

``` r

pr24 <- ofwat_wacc("PR24", component = c("cost_of_equity", "cost_of_debt",
                                         "equity_beta", "notional_gearing",
                                         "wacc_appointee"))
reshape(pr24[, c("component", "decided_by", "value")], idvar = "component",
        timevar = "decided_by", direction = "wide")
#>          component value.CMA value.Ofwat
#> 1 notional_gearing    0.5500      0.5500
#> 3      equity_beta    0.6600      0.6200
#> 5   cost_of_equity    0.0570      0.0510
#> 7     cost_of_debt    0.0297      0.0315
#> 9   wacc_appointee    0.0420      0.0403
```

The CMA’s higher return comes from a higher cost of equity, partly
offset by a lower allowance for the cost of debt.

To put returns set in RPI-real and CPIH-real terms on one basis, use the
Fisher relation with an assumed gap between RPI and CPIH inflation. The
CMA’s PR19 report assumed CPIH of 2.0% and an RPI-CPI wedge of 0.9
percentage points:

``` r

to_cpih <- function(r_rpi, cpih = 0.02, wedge = 0.009) {
  (1 + r_rpi) * (1 + cpih + wedge) / (1 + cpih) - 1
}
pr14 <- ofwat_wacc("PR14", component = "wacc_appointee", decided_by = "Ofwat")
round(100 * to_cpih(pr14$value), 2)
#> [1] 4.66
```

On that basis Ofwat’s PR14 return of 3.74% (RPI-real) is about 4.65% in
CPIH-real terms, well above the 2.96% it set at PR19.

## Where a number came from

Every determination and return carries a `source_id` and a `location`:
the table, column and PDF page it was read from.

``` r

x <- ofwat_determinations("PR24", company = "SRN", metric = "totex",
                          decided_by = "CMA")
x[, c("value", "unit", "price_base", "source_id", "location")]
#>   value  unit            price_base     source_id
#> 1  8864 GBP m 2022-23 CPIH-deflated cma_pr24_vol5
#>                                                                   location
#> 1 Table 13.3 (PDF page 152), row 'Total', column 'CMA final determination'
```

[`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md)
describes each document, with its URL, publication date, the date it was
retrieved, its licence and a SHA-256 checksum of the file the values
were read from:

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
```

Company facts carry their own source URLs (`company_url`, `owner_url`
and, for events, `source_url`), and the date each owner was last
confirmed (`owner_as_of`).

## Vintage and updates

The tables are snapshots. When a source is reissued, or a new
determination is published, the tables are rebuilt and the change is
listed in the package news. Ofwat is expected to be replaced by a new
water regulator, following the Independent Water Commission’s 2025
report; every table has a `regulator` column so that a successor’s
decisions can sit alongside Ofwat’s.

## Further reading

- Competition and Markets Authority (2021). *Anglian Water Services
  Limited, Bristol Water plc, Northumbrian Water Limited and Yorkshire
  Water Services Limited price determinations: Final report*.
  <https://www.gov.uk/cma-cases/ofwat-price-determinations>
- Competition and Markets Authority (2026). *Water PR24 references:
  final determinations*.
  <https://www.gov.uk/cma-cases/water-pr24-price-redeterminations>
- Competition Commission (2010). *Bristol Water plc: a reference under
  section 12(3)(a) of the Water Industry Act 1991*.
  <https://www.gov.uk/cma-cases/bristol-water-plc-price-determination-cc>
- Independent Water Commission (2025). *Final report*. The case for
  replacing Ofwat and how the next price controls might be set.
  <https://assets.publishing.service.gov.uk/media/687dfcc4312ee8a5f0806be6/Independent_Water_Commission_-_Final_Report_-_21_July.pdf>
- National Audit Office (2015). *The economic regulation of the water
  sector*. HC 487.
  <https://www.nao.org.uk/reports/the-economic-regulation-of-the-water-sector/>
- National Audit Office (2025). *Regulating for investment and outcomes
  in the water sector*. HC 853. Includes allowed against achieved
  returns.
  <https://www.nao.org.uk/wp-content/uploads/2025/04/regulating-for-investment-and-outcomes-in-the-water-sector.pdf>
- UK Regulators Network (2025). *Cost of capital: annual update report*.
  <https://ukrn.org.uk/app/uploads/2025/12/UKRN-Annual-Cost-of-Capital-Report-2025-edition-final-Dec-2025.pdf>
