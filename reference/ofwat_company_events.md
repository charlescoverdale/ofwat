# Mergers, renames and acquisitions among the water companies

Returns the dated history behind the current set of appointees: licence
mergers (one appointee taking over another's area), licence variations,
renames of an appointed company, and acquisitions of an appointee's
group by the owner of another water company. It explains why older data
use codes or names that no longer appear in
[`ofwat_companies()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_companies.md).

## Usage

``` r
ofwat_company_events(code = NULL, event = NULL)
```

## Arguments

- code:

  Optional. Ofwat company codes. Keeps every event that concerns any of
  them.

- event:

  Optional. One or more of `"licence merger"`, `"licence variation"`,
  `"rename"` and `"acquisition"`.

## Value

A data frame with one row per event and columns:

- date:

  Date of the event, `"YYYY-MM-DD"`.

- event:

  Type of event.

- code:

  Codes in
  [`ofwat_companies()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_companies.md)
  of the companies concerned, separated by `"; "`.

- companies:

  Companies involved, by their names at the time.

- description:

  What happened.

- source_url:

  Document the date is taken from.

- retrieved:

  Date the source was checked.

## Details

Coverage starts in 2000. Changes of financial ownership are not listed
here; the current owner of each company is in
[`ofwat_companies()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_companies.md).
Each row gives the URL of the document the date comes from (legislation,
Companies House, the CMA or the company), and `description` says when
the date is a stand-in, for example the date an order came into force.

## See also

[`ofwat_companies()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_companies.md).

## Examples

``` r
ev <- ofwat_company_events()
ev[, c("date", "event", "code", "companies")]
#>          date             event     code
#> 1  2000-04-01    licence merger      ANH
#> 2  2000-04-01    licence merger      NES
#> 3  2000-04-01    licence merger      YKY
#> 4  2000-10-01    licence merger      AFW
#> 5  2001-04-02            rename      UUW
#> 6  2007-12-14    licence merger      SEW
#> 7  2009-07-01            rename      AFW
#> 8  2012-07-27    licence merger      AFW
#> 9  2012-10-01            rename      AFW
#> 10 2013-04-01    licence merger      SSC
#> 11 2014-11-11            rename      UUW
#> 12 2015-04-16       acquisition      SWB
#> 13 2017-02-13       acquisition      HDD
#> 14 2018-06-29            rename      HDD
#> 15 2018-07-01 licence variation HDD; SVE
#> 16 2021-06-03       acquisition      BRL
#> 17 2023-02-01    licence merger BRL; SWB
#> 18 2024-01-10       acquisition      SES
#>                                                                                  companies
#> 1                                     Hartlepool Water plc; Anglian Water Services Limited
#> 2                                  Essex and Suffolk Water plc; Northumbrian Water Limited
#> 3                                    York Waterworks plc; Yorkshire Water Services Limited
#> 4                                      North Surrey Water Limited; Three Valleys Water PLC
#> 5                                     North West Water Limited; United Utilities Water PLC
#> 6                                         Mid Kent Water Limited; South East Water Limited
#> 7                                    Three Valleys Water PLC; Veolia Water Central Limited
#> 8  Veolia Water East Limited; Veolia Water Southeast Limited; Veolia Water Central Limited
#> 9                                     Veolia Water Central Limited; Affinity Water Limited
#> 10                                      Cambridge Water PLC; South Staffordshire Water PLC
#> 11                              United Utilities Water PLC; United Utilities Water Limited
#> 12                                 Pennon Group plc; Bournemouth Water Investments Limited
#> 13                                    Severn Trent Water Limited; Dee Valley Group Limited
#> 14                                        Dee Valley Water Limited; Hafren Dyfrdwy Limited
#> 15                                   Hafren Dyfrdwy Cyfyngedig; Severn Trent Water Limited
#> 16                                     Pennon Group plc; Bristol Water Holdings UK Limited
#> 17                                             Bristol Water plc; South West Water Limited
#> 18                                    Pennon Group plc; Sumisho Osaka Gas Water UK Limited

# How Affinity Water was put together
ofwat_company_events("AFW")[, c("date", "event", "description")]
#>         date          event
#> 1 2000-10-01 licence merger
#> 2 2009-07-01         rename
#> 3 2012-07-27 licence merger
#> 4 2012-10-01         rename
#>                                                                                                                                                 description
#> 1                  Variation replacing North Surrey Water as water undertaker; Three Valleys Water (now Affinity Water) holds the appointment for its area.
#> 2                                                                                                     Three Valleys Water PLC renamed Veolia Water Central.
#> 3 Ofwat order effective 23:59 on 27 July 2012 ended the East and Southeast appointments and varied Veolia Water Central's appointment to cover their areas.
#> 4                                                                                              Veolia Water Central Limited renamed Affinity Water Limited.
```
