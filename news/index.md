# Changelog

## ofwat (development version)

Every bundled table was checked again against its source. The figures in
[`ofwat_determinations()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_determinations.md),
[`ofwat_wacc()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_wacc.md)
and
[`ofwat_cost_panel()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_cost_panel.md)
have not changed; some of what the package said about them was wrong.

### Removed

- `ofwat_company_events()`, a list of mergers and renames.
  `ofwat_companies(active = FALSE)` still has Bristol Water with the
  company it merged into.

### Corrections

- [`ofwat_cost_panel()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_cost_panel.md)
  has a column `location` with the sheet of the workbook, like the other
  tables of figures. The package description said that every value has
  one.

- The notes on the CMA’s revenue for Southern Water say how much of the
  delivery mechanism it leaves out: about GBP 155m of totex, which would
  add about GBP 14m to revenue. They did not say that about GBP 392m had
  already moved into the allowances. No figure has changed.

- The help of
  [`ofwat_benchmark()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_benchmark.md)
  said that counting columns instead of the rank moves the coefficients
  by up to 3.4 percent. It is up to 18 percent: the largest move is in
  the intercept of model RTC4.

- The help and the README said that Ofwat’s allowed return applies
  across the sector. At PR14 four companies got more, and at PR19 two
  did. The help of
  [`ofwat_wacc()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_wacc.md)
  names them, with the CMA’s paragraphs. The figures in the table are
  right for the rest.

- The help gave the asset beta as using notional gearing. It uses the
  gearing of the listed companies it is estimated from.

- PR24 totex for Southern Water and Thames Water includes the delivery
  mechanism for large schemes (GBP 537.7m and GBP 1,183.7m). The help
  said that it does not. Revenue and bills do leave it out.

- Bristol Water’s PR24 revenue for its two wholesale water controls is
  now under `"BRL"`. It was under `"SWB"` as `"additional_control_1"`
  and `"additional_control_2"`, with a note that no figure for Bristol
  exists. South West Water’s own water controls were marked as including
  Bristol; they do not.

- Thames Water’s `"additional_control_1"` is now
  `"thames_tideway_tunnel"`.

- An empty filter, such as `company = character(0)`, is an error.

- `rlang` is now installed with the package. On a computer without it,
  every error message was replaced by “there is no package called
  ‘rlang’”.

- All 43 of Ofwat’s PR24 base cost models re-estimate from the bundled
  panel. Version 0.1.0 said that six retail models did not, and that
  Ofwat’s bill series appeared to differ from the one it had estimated
  on. That was wrong: the fault was in this package’s own check, which
  miscounted the degrees of freedom when the two Covid-19 dummies are
  collinear between companies.
  [`ofwat_benchmark()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_benchmark.md)
  loses its `reproduced` column, and its help page describes the
  estimator.

- [`ofwat_efficiency()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_efficiency.md)
  gains a `period` column. The help said that every score covers the
  five years to 2023-24, but the bioresources scores are ratios of unit
  costs over the thirteen years from 2011-12.

- The `location` of the 85 retail scores in
  [`ofwat_efficiency()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_efficiency.md)
  named the column to the left of the right one. The scores were right.

- The article on appeals had the CMA’s confirmed increase in enhancement
  money the wrong way round. More of it comes from the CMA’s changes to
  modelling and scheme assessments (GBP 284m) than from a lower frontier
  shift (GBP 163m). It also gave one reason for Northumbrian Water’s
  lower revenue where the CMA gives several changes.

- The CMA’s PR19 and PR24 returns in
  [`ofwat_wacc()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_wacc.md)
  apply to the companies that appealed. The help called them industry
  values.

- Retail totex in
  [`ofwat_determinations()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_determinations.md)
  covers residential and non-household retail together, so its
  `price_control` is now `"retail"`, not `"residential_retail"`. Notes
  on South West Water’s totex say that it leaves out Bristol Water,
  while its revenue and bills do not.

- In
  [`ofwat_companies()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_companies.md),
  Southern Water’s owner is up to date (Sandstone Bidco Limited, since
  July 2025) and so is Affinity Water’s population.

### New

- [`ofwat_benchmark()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_benchmark.md)
  gains `group_weight`, the weight of each cost group in the modelled
  cost of its area. With it, the efficiency scores can be rebuilt from
  the bundled tables; the tests do so for all of them.
- Filters accept factors, and are checked against the whole table. A
  value that exists but has no rows with the other filters now gives an
  empty table and a message, where some gave an error saying the value
  was unknown: `ofwat_companies("BRL")` was one.

## ofwat 0.1.0

- Initial release.
- [`ofwat_companies()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_companies.md):
  register of the regulated water companies of England and Wales with
  Ofwat company codes, company type, Companies House numbers and owners,
  each with its source.
- `ofwat_company_events()`: licence mergers, renames and acquisitions
  among the water companies since 2000, each dated from a primary
  source.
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
