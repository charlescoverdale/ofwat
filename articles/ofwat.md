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
| [`ofwat_cost_panel()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_cost_panel.md) | The panel behind Ofwat’s PR24 base cost models |
| [`ofwat_benchmark()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_benchmark.md) | The coefficients and weights of those models |
| [`ofwat_efficiency()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_efficiency.md) | Efficiency scores and the catch-up benchmark |
| [`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md) | The documents behind every value |

For PR24, Ofwat’s final determination covers every company and comes
from Ofwat’s own tables, alongside the CMA’s redeterminations for the
five companies that appealed (Anglian, Northumbrian, South East,
Southern and Wessex, 2026). For earlier reviews the package is built
from the redetermination reports: PR09 (Bristol Water, 2010), PR14
(Bristol Water, 2015) and PR19 (Anglian, Bristol, Northumbrian and
Yorkshire, 2021), with Ofwat’s figures as those reports state them.

## The companies

The register holds the 16 regional companies: eleven water and sewerage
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
#> 8                      Sandstone Bidco Limited, controlled by Macquarie Infrastructure and Real Assets (Europe) Limited
#> 9                                                              Hydriades IV Limited, controlled by AIP Holdings Limited
#> 10                                                                                            Severn Trent Plc (listed)
#> 11                                                                                            Pennon Group plc (listed)
#> 12 Kemble Water Holdings Limited, owned by nine shareholders (largest OMERS and the Universities Superannuation Scheme)
#> 13                                                                                  United Utilities Group PLC (listed)
#> 14                                  Glas Cymru Holdings Cyfyngedig, a company limited by guarantee with no shareholders
#> 15                                                            YTL Power International Berhad (listed on Bursa Malaysia)
#> 16                                                  Kelda Holdings Limited (Jersey), with no ultimate controlling party
```

Bristol Water (`BRL`) merged into South West Water in 2023, but it
appears in the older determinations and has its own rows for totex at
PR24, so it is kept as a former company:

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
#> 8 2016-04-01      SWB
#> 9 2023-02-01 BRL; SWB
#>                                                                                 companies
#> 1                                    Hartlepool Water plc; Anglian Water Services Limited
#> 2                                 Essex and Suffolk Water plc; Northumbrian Water Limited
#> 3                           The York Waterworks Limited; Yorkshire Water Services Limited
#> 4                                     North Surrey Water Limited; Three Valleys Water PLC
#> 5                                        Mid Kent Water Limited; South East Water Limited
#> 6 Veolia Water East Limited; Veolia Water Southeast Limited; Veolia Water Central Limited
#> 7                                      Cambridge Water PLC; South Staffordshire Water PLC
#> 8                                     Bournemouth Water Limited; South West Water Limited
#> 9                                             Bristol Water plc; South West Water Limited
```

## Determinations: Ofwat and the CMA side by side

[`ofwat_determinations()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_determinations.md)
returns one row per value. `decided_by` says who set it and `stage`
which decision it belongs to. For the five companies that appealed PR24
there are three figures each: Ofwat’s final determination of December
2024, Ofwat’s determination as updated afterwards, and the CMA’s
redetermination of March 2026.

``` r

appellants <- c("ANH", "NES", "SEW", "SRN", "WSX")
rev <- ofwat_determinations("PR24", company = appellants,
                            metric = "allowed_revenue")
rev <- rev[rev$price_control == "appointee", ]
wide <- reshape(rev[, c("company", "stage", "value")], idvar = "company",
                timevar = "stage", direction = "wide")
names(wide) <- sub("value.", "", names(wide), fixed = TRUE)
wide$change <- wide$redetermination - wide$final_determination_updated
wide$change_pct <- round(100 * wide$change / wide$final_determination_updated, 1)
wide
#>    company redetermination final_determination final_determination_updated change
#> 1      ANH            9797            9634.407                        9647    150
#> 15     NES            5190            5204.734                        5199     -9
#> 29     SEW            1740            1678.533                        1679     61
#> 39     SRN            6646            6466.264                        6491    155
#> 53     WSX            3734            3631.506                        3628    106
#>    change_pct
#> 1         1.6
#> 15       -0.2
#> 29        3.6
#> 39        2.4
#> 53        2.9
sum(wide$change)
#> [1] 463
```

The CMA allowed the five companies GBP 463m more revenue over 2025-30
than Ofwat’s updated determination, in 2022-23 prices. Northumbrian
ended up with slightly less.

Totex splits into base costs (running and maintaining the existing
system) and enhancement (new obligations and improvements). The CMA’s
enhancement figures include “potential further funding” for schemes it
moved into Ofwat’s gated processes: money released only if those schemes
go ahead. That amount is a separate metric, so the confirmed change can
be told apart:

``` r

tx <- ofwat_determinations("PR24", metric = c("totex_base", "totex_enhancement",
                                              "totex_enhancement_gated"))
# The CMA compared its figures with Ofwat's updated determination.
tx <- tx[tx$price_control == "appointee" & tx$stage != "final_determination", ]
tx <- reshape(tx[, c("company", "metric", "decided_by", "value")],
              idvar = c("company", "metric"), timevar = "decided_by",
              direction = "wide")
tx[order(tx$metric, tx$company), ]
#>     company                  metric value.CMA value.Ofwat
#> 6       ANH              totex_base      5992        5985
#> 34      NES              totex_base      3443        3533
#> 58      SEW              totex_base      1265        1250
#> 68      SRN              totex_base      4068        3986
#> 132     WSX              totex_base      2175        2181
#> 13      ANH       totex_enhancement      5195        4942
#> 41      NES       totex_enhancement      3110        2642
#> 63      SEW       totex_enhancement       690         566
#> 75      SRN       totex_enhancement      4796        4574
#> 139     WSX       totex_enhancement      2370        2093
#> 19      ANH totex_enhancement_gated       184          NA
#> 47      NES totex_enhancement_gated       450          NA
#> 67      SEW totex_enhancement_gated        40          NA
#> 81      SRN totex_enhancement_gated       223          NA
#> 145     WSX totex_enhancement_gated         0          NA
```

Northumbrian shows why the split matters. The CMA’s totals are GBP 378m
higher than Ofwat’s for base and enhancement together, but GBP 450m of
that is gated funding for three schemes. Without it, Northumbrian was
allowed less than Ofwat had given it. On base costs alone the CMA
allowed GBP 90m less.

Ofwat’s own PR24 figures cover every company, by price control. Totex is
after frontier shift and real price effects, in 2022-23 prices:

``` r

d <- ofwat_determinations("PR24", decided_by = "Ofwat",
                          metric = c("totex", "allowed_revenue"))
d <- d[d$stage == "final_determination" & d$price_control == "appointee", ]
wide <- reshape(d[, c("company", "metric", "value")], idvar = "company",
                timevar = "metric", direction = "wide")
wide[, -1] <- round(wide[, -1])
wide[order(-wide$value.totex), ]
#>     company value.allowed_revenue value.totex
#> 127     TMS                 16404       20464
#> 103     SVE                 12980       14917
#> 140     UUW                 12669       13312
#> 9       ANH                  9634       10971
#> 81      SRN                  6466        8530
#> 179     YKY                  8189        8345
#> 41      NES                  5205        6153
#> 152     WSH                  5546        5997
#> 165     WSX                  3632        4231
#> 115     SWB                  4412        3847
#> 1       AFW                  2123        2341
#> 71      SEW                  1679        1821
#> 95      SSC                   900         926
#> 25      BRL                    NA         709
#> 55      PRT                   294         471
#> 63      SES                   392         367
#> 28      HDD                   217         266
```

Two pairs of figures in that table do not cover the same thing:

- **Southern and Thames.** Totex includes the delivery mechanism, money
  for large schemes whose costs were not yet confirmed: GBP 538m for
  Southern and GBP 1,184m for Thames. Revenue leaves it out, and `notes`
  gives the revenue including it.
- **South West and Bristol.** Total revenue for the two is under `SWB`.
  Add Bristol’s totex (`BRL`) before setting it against that revenue.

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

A missing `company` means the return was not set for one company alone.
Ofwat’s is then the one for the sector, and the CMA’s is for the
companies that appealed. At PR14 and PR19 Ofwat gave a few companies a
little more:
[`?ofwat_wacc`](https://charlescoverdale.github.io/ofwat/reference/ofwat_wacc.md)
names them. A code is a return set for that company. Compare the
components of the PR24 return:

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

On that basis Ofwat’s PR14 return of 3.74% (RPI-real) is about 4.66% in
CPIH-real terms, well above the 2.96% it set at PR19.

## The PR24 base cost models

Ofwat sets most of each company’s base cost allowance from econometric
models: costs are explained by drivers such as network length, property
density and treatment complexity, on a panel of all companies from
2011-12 (2013-14 for retail).
[`ofwat_cost_panel()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_cost_panel.md)
returns that panel,
[`ofwat_benchmark()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_benchmark.md)
the coefficients of the 43 models, and
[`ofwat_efficiency()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_efficiency.md)
the efficiency scores they produce.

``` r

b <- ofwat_benchmark(model = "WRP1")
b[, c("variable", "description", "coefficient")]
#>                      variable                                                 description
#> 1                lnproperties                                   ln (number of properties)
#> 2           pctwatertreated36              % of water treated at complexity levels 3 to 6
#> 3  lnWAD_MSOAtoLAD_population    ln (weighted average density - LAD from MSOA population)
#> 4 lnWAD_MSOAtoLAD_population2 (ln(weighted average density - LAD from MSOA population))^2
#> 5                 (Intercept)                                                    constant
#>   coefficient
#> 1   1.1028270
#> 2   0.0052550
#> 3  -1.8275080
#> 4   0.1168952
#> 5  -4.5734880
```

Each model is one of several in a cost group. Ofwat averages their
predictions with `weight`, and then adds up the groups of an area with
`group_weight`:

``` r

m <- ofwat_benchmark("water")
m <- m[!duplicated(m$model), c("cost_group", "group_weight", "model", "weight", "dependent")]
head(m, 8)
#>    cost_group group_weight model weight         dependent
#> 1         WRP          0.5  WRP1  0.125 realbotexwrp_plus
#> 6         WRP          0.5  WRP2  0.125 realbotexwrp_plus
#> 11        WRP          0.5  WRP3  0.125 realbotexwrp_plus
#> 16        WRP          0.5  WRP4  0.125 realbotexwrp_plus
#> 21        WRP          0.5  WRP5  0.250 realbotexwrp_plus
#> 26        WRP          0.5  WRP6  0.250 realbotexwrp_plus
#> 31        TWD          0.5  TWD1  0.125 realbotextwd_plus
#> 36        TWD          0.5  TWD2  0.125 realbotextwd_plus
```

The panel has the dependent variables and the drivers, so the models can
be re-estimated: all 43 come out within 1e-4 of Ofwat’s coefficients.
The help page of
[`ofwat_benchmark()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_benchmark.md)
describes the estimator. Costs are in GBP m at 2022-23 prices; drivers
after 2023-24 are Ofwat’s forecasts:

``` r

p <- ofwat_cost_panel("water", company = "ANH", period = "actual",
                      variable = c("realbotexwrp_plus", "properties"))
reshape(p[, c("year", "variable", "value")], idvar = "year",
        timevar = "variable", direction = "wide")
#>       year value.realbotexwrp_plus value.properties
#> 1  2011-12                127.8033          2089648
#> 2  2012-13                134.2615          2104622
#> 3  2013-14                120.1620          2120225
#> 4  2014-15                113.0747          2137917
#> 5  2015-16                118.1450          2154581
#> 6  2016-17                131.2738          2160277
#> 7  2017-18                130.1833          2195719
#> 8  2018-19                120.3942          2218665
#> 9  2019-20                131.1077          2244409
#> 10 2020-21                105.1606          2245408
#> 11 2021-22                111.0977          2273641
#> 12 2022-23                103.1825          2296607
#> 13 2023-24                125.1702          2313356
```

An efficiency score is actual over modelled costs, for the years in
`period`. Ofwat set the catch-up benchmark at the upper quartile of the
triangulated scores, and multiplied every company’s modelled costs by
it:

``` r

e <- ofwat_efficiency("water", catch_up = TRUE)
e <- e[order(e$efficiency_score), c("company", "period", "efficiency_score", "benchmark")]
e$above_benchmark <- e$efficiency_score > e$benchmark
e
#>    company             period efficiency_score benchmark above_benchmark
#> 17     SSC 2019-20 to 2023-24        0.7559939 0.9866563           FALSE
#> 14     PRT 2019-20 to 2023-24        0.8086872 0.9866563           FALSE
#> 1      ANH 2019-20 to 2023-24        0.9658464 0.9866563           FALSE
#> 12     AFW 2019-20 to 2023-24        0.9728136 0.9866563           FALSE
#> 8      TMS 2019-20 to 2023-24        0.9866563 0.9866563           FALSE
#> 4      UUW 2019-20 to 2023-24        1.0135253 0.9866563            TRUE
#> 2      HDD 2019-20 to 2023-24        1.0307457 0.9866563            TRUE
#> 16     SEW 2019-20 to 2023-24        1.0399539 0.9866563            TRUE
#> 6      SVE 2019-20 to 2023-24        1.0435832 0.9866563            TRUE
#> 7      SWB 2019-20 to 2023-24        1.0867332 0.9866563            TRUE
#> 9      WSH 2019-20 to 2023-24        1.0999441 0.9866563            TRUE
#> 13     BRL 2019-20 to 2023-24        1.1026514 0.9866563            TRUE
#> 3      NES 2019-20 to 2023-24        1.1117965 0.9866563            TRUE
#> 11     YKY 2019-20 to 2023-24        1.1162670 0.9866563            TRUE
#> 10     WSX 2019-20 to 2023-24        1.2988097 0.9866563            TRUE
#> 15     SES 2019-20 to 2023-24        1.3320307 0.9866563            TRUE
#> 5      SRN 2019-20 to 2023-24        1.5608368 0.9866563            TRUE
```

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
```

Company facts carry their own source URLs (`company_url`, `owner_url`
and, for events, `source_url`), and the date each owner was last
confirmed (`owner_as_of`).

## Vintage and updates

The tables are snapshots. When a source is reissued, or a new
determination is published, the tables are rebuilt and the change is
listed in the package news. A government white paper of January 2026
plans to abolish Ofwat and create a single water regulator for England,
following the Independent Water Commission’s 2025 report. The
determinations and allowed returns have a `regulator` column, so that a
successor’s decisions can sit alongside Ofwat’s.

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
- Department for Environment, Food and Rural Affairs (2026). *A new
  vision for water* (white paper).
  <https://www.gov.uk/government/publications/a-new-vision-for-water-white-paper/a-new-vision-for-water>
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
