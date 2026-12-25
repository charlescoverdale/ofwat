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
- PR24 final determination figures from Ofwat’s own publications for all
  17 companies: totex by price control after frontier shift and real
  price effects, allowed revenue by price control and average bills
  (annual and the 2025-30 mean). The CMA’s reports of the same figures
  for the five appellants agree to its rounding.
- [`ofwat_wacc()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_wacc.md):
  allowed return on capital and its components for PR09 to PR24, on the
  price basis in which each was set.
- [`ofwat_cost_panel()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_cost_panel.md),
  [`ofwat_benchmark()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_benchmark.md)
  and
  [`ofwat_efficiency()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_efficiency.md):
  the panel, coefficients and weights, and efficiency scores of Ofwat’s
  43 PR24 base cost models, from the final determination workbooks. 37
  models re-estimate exactly from the bundled panel; the six retail
  models that use the average bill come within about 3.5 percent and are
  flagged.
- [`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md):
  provenance of every bundled value.
- A getting-started vignette, and a showcase article on the website
  comparing Ofwat’s decisions with those of the appeal bodies.
