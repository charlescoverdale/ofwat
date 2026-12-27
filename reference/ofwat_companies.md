# Regulated water companies of England and Wales

Returns the 16 regional water and sewerage companies (WaSCs) and water
only companies (WoCs) appointed (licensed) under the Water Industry Act
1991, with the three-letter codes Ofwat uses in its data. Bristol Water,
which merged into South West Water in 2023 but appears in the
determinations as a company of its own, is kept as a former company with
the code of its `successor`.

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

  If `TRUE` (default), only companies that held an appointment when the
  register was last checked (December 2026). `FALSE` returns Bristol
  Water too.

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

  Whether the company held an appointment when the register was last
  checked.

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

The register covers the companies that have price reviews of the kind in
[`ofwat_determinations()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_determinations.md).
It leaves out the smaller providers appointed through "new appointments
and variations" (NAVs), and the companies that had merged into another
before the PR24 cost models or the redeterminations covered here:
[`ofwat_company_events()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_company_events.md)
has those.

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

# Bristol Water and the company its area moved to
ofwat_companies("BRL", active = FALSE)[, c("code", "name", "successor")]
#>   code          name successor
#> 1  BRL Bristol Water       SWB
```
