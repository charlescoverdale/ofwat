# Mergers, renames and acquisitions among the water companies

Returns the dated history behind the current set of appointees: licence
mergers (one appointee taking over another's area), licence variations,
renames of an appointed company (including a change between PLC and
Limited), and acquisitions of an appointee's group by the owner of
another water company. It explains why older data use codes or names
that no longer appear in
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

  Companies involved, by their names at the time; for a rename, the old
  name and then the new one.

- description:

  What happened.

- source_url:

  Document the date is taken from.

- retrieved:

  Date the source was checked.

## Details

Coverage starts in 2000. Sales of a company to an owner with no other
water company here are not listed; the owner of each company is in
[`ofwat_companies()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_companies.md).
An event is filed under today's code: Cambridge Water's are under South
Staffordshire Water (`"SSC"`), for example. Each row gives the URL of
the document the date comes from (legislation, Companies House, the CMA
or the company), and `description` says when the date is a stand-in, for
example the date an order came into force.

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
#> 6  2004-04-07            rename      SEW
#> 7  2005-02-16            rename      SEW
#> 8  2006-10-02       acquisition      SEW
#> 9  2007-12-14    licence merger      SEW
#> 10 2008-07-02            rename      SSC
#> 11 2009-07-01            rename      AFW
#> 12 2009-07-01            rename      AFW
#> 13 2009-07-01            rename      AFW
#> 14 2011-01-21            rename      SWB
#> 15 2011-10-03       acquisition      SSC
#> 16 2012-07-27    licence merger      AFW
#> 17 2012-10-01            rename      AFW
#> 18 2013-04-01    licence merger      SSC
#> 19 2014-11-11            rename      UUW
#> 20 2015-04-16       acquisition      SWB
#> 21 2015-04-16            rename      SWB
#> 22 2016-04-01    licence merger      SWB
#> 23 2017-02-13       acquisition      HDD
#> 24 2018-01-02            rename      HDD
#> 25 2018-06-29            rename      HDD
#> 26 2018-07-01 licence variation HDD; SVE
#> 27 2021-06-03       acquisition      BRL
#> 28 2023-02-01    licence merger BRL; SWB
#> 29 2024-01-10       acquisition      SES
#>                                                                                  companies
#> 1                                     Hartlepool Water plc; Anglian Water Services Limited
#> 2                                  Essex and Suffolk Water plc; Northumbrian Water Limited
#> 3                            The York Waterworks Limited; Yorkshire Water Services Limited
#> 4                                      North Surrey Water Limited; Three Valleys Water PLC
#> 5                                     North West Water Limited; United Utilities Water PLC
#> 6                                           South East Water PLC; South East Water Limited
#> 7                                               Mid Kent Water PLC; Mid Kent Water Limited
#> 8                               HDF (UK) Holdings Limited; Macquarie Luxembourg Water Sarl
#> 9                                         Mid Kent Water Limited; South East Water Limited
#> 10                        South Staffordshire Water PLC; South Staffordshire Water Limited
#> 11                                   Three Valleys Water PLC; Veolia Water Central Limited
#> 12                      Tendring Hundred Water Services Limited; Veolia Water East Limited
#> 13             Folkestone and Dover Water Services Limited; Veolia Water Southeast Limited
#> 14            Bournemouth and West Hampshire Water PLC; Sembcorp Bournemouth Water Limited
#> 15                                            South Staffordshire Plc; Cambridge Water PLC
#> 16 Veolia Water East Limited; Veolia Water Southeast Limited; Veolia Water Central Limited
#> 17                                    Veolia Water Central Limited; Affinity Water Limited
#> 18                                      Cambridge Water PLC; South Staffordshire Water PLC
#> 19                              United Utilities Water PLC; United Utilities Water Limited
#> 20                                 Pennon Group plc; Bournemouth Water Investments Limited
#> 21                           Sembcorp Bournemouth Water Limited; Bournemouth Water Limited
#> 22                                     Bournemouth Water Limited; South West Water Limited
#> 23                                    Severn Trent Water Limited; Dee Valley Group Limited
#> 24                                          Dee Valley Water PLC; Dee Valley Water Limited
#> 25                                        Dee Valley Water Limited; Hafren Dyfrdwy Limited
#> 26                                      Hafren Dyfrdwy Limited; Severn Trent Water Limited
#> 27                                     Pennon Group plc; Bristol Water Holdings UK Limited
#> 28                                             Bristol Water plc; South West Water Limited
#> 29                                    Pennon Group plc; Sumisho Osaka Gas Water UK Limited

# How Affinity Water was put together
ofwat_company_events("AFW")[, c("date", "event", "description")]
#>         date          event
#> 1 2000-10-01 licence merger
#> 2 2009-07-01         rename
#> 3 2009-07-01         rename
#> 4 2009-07-01         rename
#> 5 2012-07-27 licence merger
#> 6 2012-10-01         rename
#>                                                                                                                                                 description
#> 1                  Variation replacing North Surrey Water as water undertaker; Three Valleys Water (now Affinity Water) holds the appointment for its area.
#> 2                                                                                                     Three Valleys Water PLC renamed Veolia Water Central.
#> 3                                                                                Tendring Hundred Water Services Limited renamed Veolia Water East Limited.
#> 4                                                                       Folkestone and Dover Water Services Limited renamed Veolia Water Southeast Limited.
#> 5 Ofwat order effective 23:59 on 27 July 2012 ended the East and Southeast appointments and varied Veolia Water Central's appointment to cover their areas.
#> 6                                                                                              Veolia Water Central Limited renamed Affinity Water Limited.
```
