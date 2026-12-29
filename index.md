# ofwat

[![R-CMD-check](https://github.com/charlescoverdale/ofwat/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/charlescoverdale/ofwat/actions/workflows/R-CMD-check.yaml)
[![License:
MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)

**ofwat** holds the figures that decide water bills in England and
Wales: what each company may spend, charge and earn, with the place in
the source that each number came from.

## Who decides your water bill?

Households in England and Wales can’t choose their water company. So a
regulator, Ofwat, decides what each company may charge. Every five years
it runs a price review, and sets three things for each company:

- **What it may spend.** This is called totex (total expenditure): the
  cost of running the pipes and treatment works, plus improvements such
  as fewer sewage spills.
- **What it may collect** from customers, which sets average bills.
- **What it may earn** for its investors: the allowed return on capital,
  built up from interest rates, the risk of the business, and the cost
  of its debt.

A company that rejects the result can appeal. The Competition Commission
heard appeals until 2014, and the Competition and Markets Authority
(CMA) has heard them since. There have been appeals in four years from
2010 on: by Bristol Water in 2010 and 2015, by four companies in 2020,
and by five in 2025.

The figures are public, but hard to use. They sit in PDF tables spread
over several volumes, and in large workbooks. Older reviews use a
different measure of inflation, so the numbers can’t be compared as they
stand. `ofwat` collects them in tidy tables, and records the document
behind each one, and the page, table or cell.

A government white paper of January 2026 plans to abolish Ofwat and
create a single water regulator for England ([A new vision for
water](https://www.gov.uk/government/publications/a-new-vision-for-water-white-paper/a-new-vision-for-water)).
Every figure says who decided it, so a successor’s decisions can sit
next to Ofwat’s.

## How is this different from what already exists?

No other package on CRAN covers Ofwat’s price reviews, and Ofwat
publishes the figures as reports and workbooks. The alternative is to
find the right volume, copy the table by hand and note which prices it
uses.

Nothing is downloaded when you use this package: the tables come with
it. They were read from the published documents by scripts, and checked
against the totals those documents print. Ofwat’s 43 cost models for the
2024 review were also run again on the data, as a test that the data are
complete.

## Installation

``` r

# ofwat is not on CRAN yet: install it from GitHub
# install.packages("devtools")
devtools::install_github("charlescoverdale/ofwat")
```

## Examples

Reviews are named after the year they were decided: PR24 was settled in
December 2024, and sets bills for 2025 to 2030.

### 1. How much more did the companies that appealed get?

``` r

library(ofwat)

# Total allowed revenue for 2025-30, GBP m in 2022-23 prices: the CMA
# against Ofwat's determination as updated after December 2024
rev <- ofwat_determinations("PR24", metric = "allowed_revenue")
rev <- rev[rev$price_control == "appointee" & rev$stage != "final_determination", ]
reshape(rev[, c("company", "decided_by", "value")], idvar = "company",
        timevar = "decided_by", direction = "wide")
#>     company value.CMA value.Ofwat
#> 6       ANH      9797        9647
#> 30      NES      5190        5199
#> 54      SEW      1740        1679
#> 64      SRN      6646        6491
#> 120     WSX      3734        3628
```

``` r

extra <- tapply(ifelse(rev$decided_by == "CMA", 1, -1) * rev$value, rev$company, sum)
names(extra) <- c(ANH = "Anglian", NES = "Northumbrian", SEW = "South East",
                  SRN = "Southern", WSX = "Wessex")[names(extra)]
extra <- sort(extra)
par(mar = c(4.5, 7.5, 2.5, 2), las = 1)
bar <- barplot(extra, horiz = TRUE, col = "#1f4e79", border = NA, xlim = c(-25, 175),
               xlab = "GBP million over five years, 2022-23 prices")
text(pmax(extra, 0) + 3, bar, extra, adj = 0)
title("Change in allowed revenue after appeal", adj = 0, font.main = 1)
```

![Bar chart of the change in allowed revenue for 2025 to 2030 after
appeal, in GBP million: Southern 155, Anglian 150, Wessex 106, South
East 61 and Northumbrian minus 9.](reference/figures/README-extra-1.png)

The five companies gained GBP 463m between them, which the CMA put at
17% of what they had sought. (The CMA’s own table has South East at 62:
it subtracts before it rounds.) Northumbrian came out slightly below
Ofwat: the CMA allowed it less for base costs, and moved its Suffolk
network scheme into a gated process, where it can apply for the funding
later.

### 2. Which companies did Ofwat’s cost models find most efficient?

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

### 3. How has the allowed return moved?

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

### 4. Where did a number come from?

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

### 5. What happened to a company that has gone?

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

### Price reviews

| Function | What it gives |
|----|----|
| [`ofwat_determinations()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_determinations.md) | Spending, revenue and average bills allowed, by review, company and decision |
| [`ofwat_wacc()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_wacc.md) | The allowed return, and the parts it is built from |

### Cost models for the 2024 review

| Function | What it gives |
|----|----|
| [`ofwat_cost_panel()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_cost_panel.md) | Costs and cost drivers for each company and year, from 2011-12, with Ofwat’s forecasts of the drivers to 2029-30 |
| [`ofwat_benchmark()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_benchmark.md) | Coefficients and weights of the 43 models |
| [`ofwat_efficiency()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_efficiency.md) | Each company’s efficiency score, and the benchmark it was set |

### Companies and sources

| Function | What it gives |
|----|----|
| [`ofwat_companies()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_companies.md) | The 16 regional companies, and Bristol Water: codes, legal names, region and owner |
| [`ofwat_company_events()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_company_events.md) | Mergers, new names and takeovers by the owner of another water company, since 2000 |
| [`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md) | The document behind every figure, with its address, date and licence |

### Good to know

- **Which companies are covered?** All the regional companies for PR24,
  but not the small local ones. For PR19 and earlier, only the companies
  that appealed, because the figures come from the appeal reports.

| Review | Years | Appeals decided by | Prices |
|----|----|----|----|
| PR09 | 2010-15 | Competition Commission (2010): Bristol | 2007-08 (RPI) |
| PR14 | 2015-20 | CMA (2015): Bristol | 2012-13 (RPI) |
| PR19 | 2020-25 | CMA (2021): Anglian, Bristol, Northumbrian, Yorkshire | 2017-18 (CPIH) |
| PR24 | 2025-30 | CMA (2026): Anglian, Northumbrian, South East, Southern, Wessex | 2022-23 (CPIH) |

- **Nothing is converted.** Money stays in the prices of its own review,
  and returns stay on the RPI or CPIH basis they were set on. The
  [guide](https://charlescoverdale.github.io/ofwat/articles/ofwat.html)
  shows how to convert between them.
- **Some of the CMA’s money is conditional.** Its PR24 totals include
  funding that is released only if certain schemes go ahead.
  `metric = "totex_enhancement_gated"` gives that part alone.
- **Cost model codes differ in places.** Severn Trent and Dee Valley are
  `SVT` and `DVW` up to 2017-18, and the wastewater models treat Severn
  Trent and Hafren Dyfrdwy together as `SVH`.
- **Efficiency scores** for water, wastewater and retail cover five
  years. Those for bioresources (sewage sludge) cover thirteen, so don’t
  compare them with the others.
- **More reading:** [fifteen years of water price appeals in five
  charts](https://charlescoverdale.github.io/ofwat/articles/appeals.html).

## Academic references

- Competition and Markets Authority (2026). [Water PR24 price
  redeterminations: final
  determinations](https://www.gov.uk/cma-cases/water-pr24-price-redeterminations).
  The five appeals decided in 2026.
- Competition and Markets Authority (2021). [Anglian Water, Bristol
  Water, Northumbrian Water and Yorkshire Water price determinations:
  final
  report](https://www.gov.uk/cma-cases/ofwat-price-determinations). The
  four appeals of the 2019 review.
- Ofwat (2024). [PR24 final
  determinations](https://www.ofwat.gov.uk/regulated-companies/price-review/2024-price-review/final-determinations-models/).
  The decisions and cost models for 2025 to 2030.
- Saal, D. S., Parker, D. and Weyman-Jones, T. (2007). Determining the
  contribution of technical change, efficiency change and scale change
  to productivity growth in the privatized English and Welsh water and
  sewerage industry: 1985-2000. *Journal of Productivity Analysis*,
  28(1-2), 127-139.
  [doi:10.1007/s11123-007-0040-z](https://doi.org/10.1007/s11123-007-0040-z).
  A study of the companies’ productivity before and after privatisation.

[`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md)
lists all 14 documents used.

## Related packages

| Package | What it does |
|----|----|
| [readofgem](https://github.com/charlescoverdale/readofgem) | The same for energy: the price cap and network price controls |
| [boe](https://github.com/charlescoverdale/boe) | Bank of England interest rates, which feed into the allowed return |
| [ons](https://github.com/charlescoverdale/ons) | UK statistics, including the CPIH and RPI measures of inflation |
| [greenbook](https://github.com/charlescoverdale/greenbook) | Appraisal of public projects under HM Treasury’s Green Book |

## Licence

The package is under the MIT licence. The reports are published by the
CMA, the former Competition Commission and Ofwat under the [Open
Government Licence
v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
[`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md)
gives the licence of each. The package is not connected with Ofwat, the
CMA or any water company.

Please report problems at [GitHub
Issues](https://github.com/charlescoverdale/ofwat/issues).

## Keywords

Ofwat, water regulation, price review, PR24, PR19, Competition and
Markets Authority, totex, allowed revenue, cost of capital, WACC, water
companies, England and Wales, utilities
