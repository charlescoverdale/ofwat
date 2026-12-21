# Regulated water companies of England and Wales

Returns the register of companies holding an appointment (licence) from
Ofwat as water and sewerage companies (WaSCs) or water only companies
(WoCs), with the three-letter codes Ofwat uses in its data. Former
companies that merged into another appointee are kept with
`active = FALSE` and the code of their `successor`, so that historical
rows in
[`ofwat_determinations()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_determinations.md)
can be matched.

## Usage

``` r
ofwat_companies(code = NULL, type = NULL, active = TRUE)
```

## Arguments

- code:

  Optional. Ofwat company codes to keep, for example `c("ANH", "TMS")`.

- type:

  Optional. `"WaSC"` or `"WoC"`.

- active:

  If `TRUE` (default), only companies holding an appointment today.
  `FALSE` returns former companies too.

## Value

A data frame with one row per company and columns:

- code:

  Ofwat company code.

- name:

  Short name.

- legal_name:

  Name of the appointed company.

- type:

  `"WaSC"` or `"WoC"`.

- active:

  Whether the company holds an appointment today.

- successor:

  For a former company, the code of the appointee its area moved to.

- company_number:

  Companies House number of the appointed company.

- trading_names:

  Other names used, for example Essex and Suffolk Water within
  Northumbrian Water.

- region:

  Area served.

- owner:

  Ultimate owner, from the document in `owner_url`.

- owner_as_of:

  Date of the document the owner is taken from.

- source_id:

  Source of the code and legal name; see
  [`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md).

- company_url:

  Companies House record.

- owner_url:

  Source of the owner.

- notes:

  Sources of the area and owner, former names and caveats.

## Details

Codes and legal names follow the company acronyms in Ofwat's PR24
glossary, as listed by the CMA (`source_id`), and each company's type is
checked against the CMA's PR19 cost models (water and sewerage companies
are the ones in the wastewater model). Companies House numbers link to
the register; owners are as stated in the company's annual report or
performance report, or the Companies House register, at `owner_as_of`,
with the document in `owner_url`. Ownership changes, so check
`owner_as_of` before relying on it.

## See also

[`ofwat_company_events()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_company_events.md)
for mergers and renames,
[`ofwat_determinations()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_determinations.md),
[`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md).

## Examples

``` r
ofwat_companies()[, c("code", "name", "type")]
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

# Former companies and where their areas went
co <- ofwat_companies(active = FALSE)
co[!co$active, c("code", "name", "successor", "notes")]
#>   code          name successor
#> 3  BRL Bristol Water       SWB
#>                                                                                                                                                                                                                                                                                                                                                              notes
#> 3 Bristol Water plc (02662226) held the appointment until the business transferred to South West Water on 2023-02-01. Bristol is still a separate wholesale water price control within South West Water, so later determinations can report BRL. Pennon acquired Bristol Water's parent on 2021-06-03 (Companies House). The company number is South West Water's.
```
