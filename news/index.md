# Changelog

## ofwat 0.1.0

- Initial release.
- [`ofwat_companies()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_companies.md):
  register of the regulated water companies of England and Wales with
  Ofwat company codes, company type, Companies House numbers and owners,
  each with its source.
- [`ofwat_company_events()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_company_events.md):
  licence mergers, renames and acquisitions among the water companies
  since 2000, each dated from a primary source.
- [`ofwat_determinations()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_determinations.md):
  headline values (totex, allowed revenue, average bills, capital
  expenditure, K) from the redeterminations of PR09 (Bristol Water,
  2010), PR14 (Bristol Water, 2015), PR19 (four companies, 2021) and
  PR24 (five companies, 2026), with Ofwat’s final determination figures
  as reported in them. The CMA’s PR24 enhancement totex includes
  potential further funding for schemes moved into gated processes; that
  amount is given separately as `"totex_enhancement_gated"` and flagged
  in `notes`. For PR14, Ofwat’s `"totex"` is its baseline (the figure
  the CMA compared with) and the allowance after Bristol Water’s menu
  choice is `"totex_menu"`.
- [`ofwat_wacc()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_wacc.md):
  allowed return on capital and its components for PR09 to PR24, on the
  price basis in which each was set.
- [`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md):
  provenance of every bundled value.
- A getting-started vignette, and a showcase article on the website
  comparing Ofwat’s decisions with those of the appeal bodies.
