# ofwat

[![CRAN
status](https://www.r-pkg.org/badges/version/ofwat)](https://CRAN.R-project.org/package=ofwat)
[![R-CMD-check](https://github.com/charlescoverdale/ofwat/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/charlescoverdale/ofwat/actions/workflows/R-CMD-check.yaml)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![License:
MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)

An R package of sourced data on the price controls of the water and
sewerage companies of England and Wales: the regulated companies and
their history, what each price review allowed them to spend and charge,
the allowed return on capital with its components, and the data and
coefficients of Ofwat’s PR24 base cost models. Every value records the
document, table and page or sheet it came from.

## What is Ofwat?

Ofwat (the Water Services Regulation Authority) is the economic
regulator of the privatised water industry in England and Wales. Every
five years it runs a price review that sets, for each company:

- **Totex**: the total expenditure allowance, split into base costs
  (running and maintaining the existing system) and enhancement (new
  obligations and improvements).
- **Allowed revenue**: what the company may collect from customers over
  the five years, which sets average bills.
- **The allowed return**: the weighted average cost of capital (WACC)
  the company may earn on its regulatory capital value, built up from a
  risk-free rate, an expected market return, a beta and a cost of debt.

A company that rejects Ofwat’s final determination can ask for a
redetermination: by the Competition Commission until 2014, and by the
Competition and Markets Authority (CMA) since. Bristol Water did so in
2010 and 2015, four companies in 2020 and five in 2025. Each
redetermination reports Ofwat’s figures next to the appeal body’s.

The government plans to abolish Ofwat and create a single water
regulator ([A new vision for
water](https://www.gov.uk/government/publications/a-new-vision-for-water-white-paper/a-new-vision-for-water),
2026).

## Why does this package exist?

The numbers sit in PDF tables spread over several volumes per review and
in large modelling workbooks, in different price bases (RPI-real up to
PR14, CPIH-real since), and for earlier reviews some appear only in the
CMA’s restatements.

``` r

# Without this package
# ... find the right volume of the CMA's PR24 final decision, page to the
#     company chapter, copy Table 13.3 by hand, note that the CMA's
#     enhancement total includes funding for schemes that may never go
#     ahead, check which price base the table uses, repeat for each
#     company and review ...

# With this package
library(ofwat)
ofwat_determinations("PR24", company = "SRN", metric = "totex")
```

The tables are built by scripts that parse the published PDFs and
workbooks, record a SHA-256 checksum for each document, and check the
parsed values against the totals the documents themselves report. As
part of that check, Ofwat’s 43 PR24 base cost models are re-estimated
from the bundled panel, and its efficiency scores are rebuilt from the
panel, coefficients and weights. Nothing is fetched at run time.

## Installation

``` r

# ofwat is not on CRAN yet: install it from GitHub
# install.packages("devtools")
devtools::install_github("charlescoverdale/ofwat")
```

## Quick start

``` r

library(ofwat)

# The regional water companies
co <- ofwat_companies()
head(co[, c("code", "name", "type", "company_number")])
#>   code               name type company_number
#> 1  AFW     Affinity Water  WoC       02546950
#> 2  ANH      Anglian Water WaSC       02366656
#> 3  HDD     Hafren Dyfrdwy WaSC       03527628
#> 4  NES Northumbrian Water WaSC       02366703
#> 5  PRT   Portsmouth Water  WoC       02536455
#> 6  SES          SES Water  WoC       02447875

table(co$type)
#> 
#> WaSC  WoC 
#>   11    5
```

## Examples

### What did the CMA allow at PR24?

``` r

# Total allowed revenue for 2025-30, GBP m in 2022-23 prices: the CMA
# against Ofwat's determination as updated after December 2024
rev <- ofwat_determinations("PR24", metric = "allowed_revenue")
rev <- rev[rev$price_control == "appointee" & rev$stage != "final_determination", ]
reshape(rev[, c("company", "decided_by", "value")], idvar = "company",
        timevar = "decided_by", direction = "wide")
#>     company value.CMA value.Ofwat
#> 6       ANH      9797        9647
#> 28      NES      5190        5199
#> 52      SEW      1740        1679
#> 62      SRN      6646        6491
#> 120     WSX      3734        3628
```

The five companies gained GBP 463m between them, which the CMA put at
17% of what they had sought. Northumbrian came out slightly below Ofwat:
the CMA allowed it less for base costs, and moved its Suffolk network
scheme into a gated process, where it can apply for the funding later.

### Which companies did Ofwat’s cost models find most efficient?

``` r

# Wastewater network plus: actual over modelled base costs, against the
# upper-quartile catch-up benchmark
e <- ofwat_efficiency("wastewater", catch_up = TRUE)
e <- e[order(e$efficiency_score), c("company", "period", "efficiency_score", "benchmark")]
head(e, 4)
#>    company             period efficiency_score benchmark
#> 9      WSX 2019-20 to 2023-24        0.9423244 0.9940676
#> 8      WSH 2019-20 to 2023-24        0.9490798 0.9940676
#> 10     YKY 2019-20 to 2023-24        0.9927270 0.9940676
#> 5      SVH 2019-20 to 2023-24        0.9980893 0.9940676
```

A score below 1 means the company spent less than the models predict.
[`ofwat_benchmark()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_benchmark.md)
holds the coefficients and weights of the 43 models behind these scores
and
[`ofwat_cost_panel()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_cost_panel.md)
the panel they were estimated on, so the models can be re-run and the
scores rebuilt.

### How has the allowed return moved?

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

`company` is set where a value applies to one company. Where it is
missing, Ofwat’s value applies across the sector and the CMA’s to the
companies that appealed. Values are kept on the basis they were set:
convert RPI-real to CPIH-real before comparing PR14 with PR19 (the
[getting-started
vignette](https://charlescoverdale.github.io/ofwat/articles/ofwat.html)
shows how).

### Where did a number come from?

``` r

d <- ofwat_determinations("PR24", company = "SRN", metric = "totex",
                          decided_by = "CMA")
d[, c("value", "unit", "price_base", "location")]
#>   value  unit            price_base
#> 1  8864 GBP m 2022-23 CPIH-deflated
#>                                                                   location
#> 1 Table 13.3 (PDF page 152), row 'Total', column 'CMA final determination'

src <- ofwat_sources()
src[src$source_id == d$source_id, c("title", "published")]
#>                                                                                                                               title
#> 3 Water PR24 references: Final determinations Volume 5: Risk and return, other issues, company-specific chapters (chapters 8 to 14)
#>    published
#> 3 2026-03-26
```

### How did today’s companies come to be?

``` r

ofwat_company_events(code = "BRL")[, c("date", "event", "code")]
#>         date          event     code
#> 1 2021-06-03    acquisition      BRL
#> 2 2023-02-01 licence merger BRL; SWB
```

Pennon bought Bristol Water in 2021 and moved its business into South
West Water in 2023. `ofwat_companies(active = FALSE)` keeps `BRL` with
`SWB` as its successor, so the PR09 to PR19 determinations still match a
company.

## Functions

| Function | Returns |
|----|----|
| [`ofwat_companies()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_companies.md) | The 16 regional companies, and Bristol Water: Ofwat code, legal name, water and sewerage (WaSC) or water only (WoC), Companies House number, region, owner, successor |
| [`ofwat_company_events()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_company_events.md) | Licence mergers, renames and acquisitions among the companies since 2000, each with a source URL |
| [`ofwat_determinations()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_determinations.md) | Totex (base, enhancement and the CMA’s gated funding), allowed revenue, average bills, net capex and K factors by review, company, price control and decision |
| [`ofwat_wacc()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_wacc.md) | The allowed return and its components: risk-free rate, total market return, equity risk premium, betas, gearing, cost of equity and cost of debt |
| [`ofwat_cost_panel()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_cost_panel.md) | The company-year panel behind Ofwat’s PR24 base cost models: modelled base costs and cost drivers, 2011-12 to 2023-24 (retail from 2013-14), with Ofwat’s driver forecasts to 2029-30 |
| [`ofwat_benchmark()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_benchmark.md) | Coefficients and weights of the 43 PR24 base cost models |
| [`ofwat_efficiency()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_efficiency.md) | Efficiency scores from those models and the catch-up benchmark |
| [`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md) | The document behind every value: URL, publication and retrieval dates, licence and SHA-256 checksum |

## Coverage

| Review | Period | Ofwat’s determination | Redetermined by | Price base |
|----|----|----|----|----|
| PR09 | 2010-15 | Bristol, as the Competition Commission reports it | Competition Commission (2010): Bristol | 2007-08 prices (RPI) |
| PR14 | 2015-20 | Bristol, as the CMA reports it | CMA (2015): Bristol | 2012-13 prices (RPI) |
| PR19 | 2020-25 | The four appellants, as the CMA reports them | CMA (2021): Anglian, Bristol, Northumbrian, Yorkshire | 2017-18 prices (CPIH) |
| PR24 | 2025-30 | Every company, from Ofwat’s own tables | CMA (2026): Anglian, Northumbrian, South East, Southern, Wessex | 2022-23 prices (CPIH) |

Each review also has the allowed return: Ofwat’s for the whole sector at
PR14, PR19 and PR24, and for Bristol Water at PR09, with the appeal
body’s next to it. For PR24, Ofwat’s totex (by price control, after
frontier shift and real price effects), allowed revenue (by price
control) and average bills (annual and the 2025-30 mean) cover every
company, with Bristol Water’s totex apart from South West Water’s but
its revenue and bills included in them; the CMA’s reports of the same
figures for the appellants agree to the CMA’s rounding. The PR24 cost
assessment tables cover Ofwat’s final determination base cost models for
wholesale water, wastewater network plus, bioresources and residential
retail. For PR19 and earlier, companies that accepted Ofwat’s
determination are not yet covered.

## Vignettes

- [Getting
  started](https://charlescoverdale.github.io/ofwat/articles/ofwat.html):
  the tables, price bases and how to convert between them, and the PR24
  base cost models.
- [Fifteen years of water price appeals in five
  charts](https://charlescoverdale.github.io/ofwat/articles/appeals.html):
  the allowed return from PR09 to PR24 on one basis, and where the money
  from the 2026 redeterminations went.

## Notes on the data

**Curated snapshots.** The tables are snapshots with a vintage. Each
source document has a publication date, a retrieval date and a checksum
in
[`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md);
the tables are rebuilt when a source changes, and each release says what
changed in `NEWS.md`. The company register records owners as of the date
in `owner_as_of`.

**Price bases.** Values are kept exactly as published. Monetary values
carry their price base (for example `"2022-23 CPIH-deflated"`) and
allowed returns their basis (`"RPI-real"` or `"CPIH-real"`). Nothing is
converted for you.

**Gated funding.** The CMA’s PR24 enhancement and total totex include
“potential further funding” for schemes it moved into Ofwat’s gated
processes, released only if the schemes go ahead. The amount is given
separately as `metric = "totex_enhancement_gated"` and flagged in
`notes`.

**Cost model codes.** The cost assessment tables keep Ofwat’s modelling
codes, which differ from the company register in places: Severn Trent
and Dee Valley appear as `SVT` and `DVW` up to 2017-18, the wastewater
and bioresources models treat Severn Trent and Hafren Dyfrdwy together
as `SVH`, and United Utilities is `UUW` throughout. Cost drivers after
2023-24 are Ofwat’s forecasts.

**Efficiency scores.** The scores for water, wastewater and retail cover
the five years to 2023-24. Those for bioresources are ratios of unit
costs over the thirteen years from 2011-12, so they are not comparable
with the others. The `period` column says which.

**A successor regulator.** The determinations and allowed returns have a
`regulator` column, so that decisions by Ofwat’s successor can sit
alongside Ofwat’s.

## Data source and licence

The determinations and allowed returns come from reports published on
GOV.UK by the Competition and Markets Authority and the former
Competition Commission, and the PR24 determinations and cost assessment
data from Ofwat’s final determination publications. All are reused under
the [Open Government Licence
v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/),
which Ofwat states covers its publications except where otherwise
stated; the licence of each document is recorded in
[`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md).
The company register and its history record facts (names, company
numbers, dates, owners) from Companies House, legislation.gov.uk, the
Drinking Water Inspectorate, CMA reports and the companies’ own reports,
with a URL for each.

This package is not affiliated with or endorsed by Ofwat, the CMA or any
water company.

## Related packages

| Package | Description |
|----|----|
| [`readofgem`](https://github.com/charlescoverdale/readofgem) | Ofgem data: the energy price cap and the RIIO network price controls |
| [`boe`](https://github.com/charlescoverdale/boe) | Bank of England data: gilt yields and rates behind the cost of capital |
| [`ons`](https://github.com/charlescoverdale/ons) | Office for National Statistics data, including CPIH and RPI |
| [`inflateR`](https://github.com/charlescoverdale/inflateR) | Inflation adjustment for converting between price bases |
| [`greenbook`](https://github.com/charlescoverdale/greenbook) | HM Treasury Green Book appraisal |

## Citation

``` r

citation("ofwat")
```

## Issues

Please report bugs or requests at
<https://github.com/charlescoverdale/ofwat/issues>.

## Keywords

Ofwat, water regulation, price review, price control, PR09, PR14, PR19,
PR24, redetermination, Competition and Markets Authority, Competition
Commission, totex, allowed revenue, cost of capital, WACC, water
companies, England and Wales, UK utilities, regulatory economics, R
package
