# ofwat

<!-- badges: start -->
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)
<!-- badges: end -->

Curated, sourced data on the economic regulation of the water and sewerage companies of England and Wales.

Ofwat (the Water Services Regulation Authority) publishes no API and its website does not allow scripted downloads. This package bundles the numbers instead: a register of the regulated companies, headline values from price determinations, and the allowed return on capital with its components. Every value records the document, table and page it came from.

## Installation

```r
# install.packages("remotes")
remotes::install_github("charlescoverdale/ofwat")
```

## What is in it

| Function | Returns |
|---|---|
| `ofwat_companies()` | Regulated companies: Ofwat code, legal name, water and sewerage or water only, Companies House number, owner |
| `ofwat_company_events()` | Licence mergers, renames and acquisitions among the companies since 2000 |
| `ofwat_determinations()` | Totex allowances, allowed revenue, average bills and price limits by review, company and decision |
| `ofwat_wacc()` | Allowed return on capital and its components, with the price basis of each review |
| `ofwat_sources()` | The source document behind every value: URL, publication and retrieval dates, licence, SHA-256 |

Coverage in this version: Ofwat's final determinations as reported in the redeterminations, and the redeterminations themselves, for PR09 (Bristol Water, Competition Commission, 2010), PR14 (Bristol Water, CMA, 2015), PR19 (Anglian, Bristol, Northumbrian and Yorkshire, CMA, 2021) and PR24 (Anglian, Northumbrian, South East, Southern and Wessex, CMA, 2026).

## Examples

```r
library(ofwat)

# Allowed revenue for the five companies that took PR24 to the CMA
rev <- ofwat_determinations("PR24", metric = "allowed_revenue")
rev[rev$price_control == "appointee", c("company", "decided_by", "stage", "value")]

# The appointee allowed return at each review, on the basis it was set
w <- ofwat_wacc(component = "wacc_appointee")
w[, c("review", "decided_by", "company", "value", "basis")]

# Mergers behind today's companies
ofwat_company_events(event = "licence merger")[, c("date", "code", "companies")]

# Where a number came from
d <- ofwat_determinations("PR24", company = "SRN", metric = "totex", decided_by = "CMA")
d$location
ofwat_sources()[, c("source_id", "title", "published", "url")]
```

## Price bases

Values are kept exactly as published. Price reviews up to PR14 were set in RPI-real terms; PR19 and PR24 in CPIH-real terms. Monetary values carry their price base (for example `"2022-23 CPIH-deflated"`), and allowed returns their basis (`"RPI-real"` or `"CPIH-real"`). Convert before comparing across reviews.

## Vintage and updates

The tables are curated snapshots. Each source document has a publication date, a retrieval date and a SHA-256 checksum in `ofwat_sources()`. The tables are rebuilt by hand when a source changes, and each release notes what changed. Ofwat is due to be replaced by a single water regulator once legislation passes; the tables carry a `regulator` column so that a successor's determinations can sit alongside Ofwat's.

## Licence

Package code: MIT. Data: the determinations and allowed returns come from documents that are Crown copyright, published on GOV.UK by the Competition and Markets Authority and the former Competition Commission, and reused under the [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/). The licence of each document is in `ofwat_sources()`. The company register and its history record facts (names, company numbers, dates, owners) from Companies House, legislation.gov.uk, the Drinking Water Inspectorate, CMA reports and the companies' own reports, with a URL for each; no text or tables are reproduced from them. Ofwat's own publications generally state the same licence, excluding third-party material; each Ofwat document's licence is checked and recorded as it is added.

This package is not affiliated with or endorsed by Ofwat, the CMA or any water company.

## Related packages

- [greenbook](https://github.com/charlescoverdale/greenbook): HM Treasury Green Book appraisal primitives.
- [obr](https://github.com/charlescoverdale/obr), [ons](https://github.com/charlescoverdale/ons), [boe](https://github.com/charlescoverdale/boe): UK fiscal and macroeconomic data.
