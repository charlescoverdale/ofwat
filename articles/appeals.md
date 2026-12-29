# Fifteen years of water price appeals in five charts

Every five years Ofwat sets how much each water company in England and
Wales may spend, how much it may charge and what return it may earn on
its regulated capital. A company that rejects the decision can ask for a
redetermination: from the Competition Commission until 2014 and from the
Competition and Markets Authority (CMA) since. There have been appeals
in four years from 2010 on: by Bristol Water in 2010 and 2015, by four
companies in 2020, and by five in 2025.

`ofwat` bundles the numbers from those decisions, each traced to a table
and page. Everything below comes from three of its functions, except one
small table in section 5 copied from the CMA’s report.

``` r

library(ofwat)

wacc <- ofwat_wacc()
det  <- ofwat_determinations()
```

## 1. Every appeal since 2015 has raised the allowed return

The allowed return was set in RPI-real terms up to PR14 and in CPIH-real
terms since, so the raw numbers are not comparable. The CMA’s PR19
report assumed CPIH inflation of 2.0% and an RPI-CPI wedge of 0.9
percentage points; the Fisher relation turns an RPI-real rate into a
CPIH-real one on those assumptions.

``` r

to_cpih <- function(rate, basis, cpih = 0.02, wedge = 0.009) {
  ifelse(basis == "RPI-real", (1 + rate) * (1 + cpih + wedge) / (1 + cpih) - 1, rate)
}

ret <- wacc[wacc$component == "wacc_appointee", ]
# The return without a company code, and Bristol Water's where only Bristol appealed.
ret <- ret[is.na(ret$company) | ret$review %in% c("PR09", "PR14") & ret$company == "BRL", ]
ret <- ret[!(ret$review == "PR14" & ret$decided_by == "Ofwat" & !is.na(ret$company)), ]
ret$cpih_real <- to_cpih(ret$value, ret$basis)
ret$body <- ifelse(ret$decided_by == "Ofwat", "Ofwat", "Appeal body")
ret[, c("review", "decided_by", "company", "value", "basis", "cpih_real")]
#>     review             decided_by company  value     basis  cpih_real
#> 35    PR24                    CMA    <NA> 0.0420 CPIH-real 0.04200000
#> 36    PR24                  Ofwat    <NA> 0.0403 CPIH-real 0.04030000
#> 67    PR19                    CMA    <NA> 0.0320 CPIH-real 0.03200000
#> 68    PR19                  Ofwat    <NA> 0.0296 CPIH-real 0.02960000
#> 86    PR14                  Ofwat    <NA> 0.0374  RPI-real 0.04655353
#> 100   PR14                    CMA     BRL 0.0378  RPI-real 0.04695706
#> 113   PR09 Competition Commission     BRL 0.0500  RPI-real 0.05926471
#> 114   PR09                  Ofwat     BRL 0.0550  RPI-real 0.06430882
```

![Line chart of the allowed return on capital at four price reviews, in
CPIH-real terms. Ofwat's return falls from 6.43% at PR09 (for Bristol
Water) to 2.96% at PR19 and rises to 4.03% at PR24. The appeal body's
return is below Ofwat's at PR09 and above it at PR14, PR19 and PR24,
where the CMA set 4.20%.](figures/appeals-hero-1.png)

Ofwat’s return fell from 4.66% at PR14 to 2.96% at PR19, then rose to
4.03% at PR24. Only once in these four reviews has an appeal body set a
lower return than Ofwat: in 2010 the Competition Commission set Bristol
Water’s return at 5.93%, below Ofwat’s 6.43%. Since then the CMA has
come out above Ofwat each time, by 0.04 points for Bristol in 2015, 0.24
points in 2021 and 0.17 points in 2026.

The conversion matters at the margin. The CMA’s own comparison table
(Table 9-39 of its 2021 report) shows Ofwat’s PR19 return of 2.96%
CPIH-real as 1.96% RPI-real, a gap of a full point; with a one-point
wedge the PR09 and PR14 points above would be about 0.1 percentage
points higher.

## 2. The risk-free rate swung; the market return moved far less

An allowed return is built up from a risk-free rate, an expected return
on the whole equity market (TMR), a beta and a cost of debt. Ofwat’s own
components show what moved.

``` r

parts <- wacc[wacc$decided_by == "Ofwat" &
                wacc$component %in% c("rfr", "tmr", "cost_of_debt", "wacc_appointee") &
                (is.na(wacc$company) | wacc$review == "PR09"), ]
parts$cpih_real <- to_cpih(parts$value, parts$basis)
reshape(parts[, c("review", "component", "cpih_real")], idvar = "review",
        timevar = "component", direction = "wide")
#>     review cpih_real.rfr cpih_real.tmr cpih_real.cost_of_debt
#> 4     PR24    0.01520000    0.06830000             0.03150000
#> 41    PR19   -0.01390000    0.06500000             0.02140000
#> 73    PR14    0.02143382    0.07691912             0.03495206
#> 110   PR09    0.02900000            NA             0.04917647
#>     cpih_real.wacc_appointee
#> 4                 0.04030000
#> 41                0.02960000
#> 73                0.04655353
#> 110               0.06430882
```

![Line chart of Ofwat's risk-free rate, cost of debt and allowed return
at four price reviews, CPIH-real. The risk-free rate falls from 2.14% at
PR14 to -1.39% at PR19 and rises to 1.52% at PR24; the allowed return
follows it, from 4.66% to 2.96% and back to
4.03%.](figures/appeals-drivers-1.png)

The total market return stayed between 6.5% and 7.7% from PR14 to PR24.
With the market return held steady, a lower risk-free rate is offset by
a higher equity risk premium, so the cost of equity moves less than the
risk-free rate does. The cost of debt has no such offset: it went down
to 2.14% at PR19 and back up to 3.15% at PR24.

The risk-free rate has not always followed the market. In 2010 the
Competition Commission noted that index-linked gilts yielded about 1%
but, as yields might be distorted, took a range of 1% to 2% and set 2.0%
(RPI-real) for Bristol Water. At PR14 Ofwat kept 1.25% although ten-year
index-linked gilts yielded -0.6% in October 2014 and -0.9% in November;
the CMA later read this as Ofwat choosing not to update its estimate for
falling market rates.

The cost of equity is the return Ofwat expects shareholders to earn, not
what they get. The National Audit Office found that the average return
on regulatory equity was 6.30% over PR14, above the 5.65% Ofwat allowed,
and 2.78% over the first four years of PR19, below the 4.19% allowed.

## 3. At PR24 the CMA paid more for equity and less for debt

``` r

pr24 <- wacc[wacc$review == "PR24" & is.na(wacc$company) &
               wacc$component %in% c("rfr", "tmr", "erp", "cost_of_equity",
                                     "cost_of_new_debt", "cost_of_embedded_debt",
                                     "cost_of_debt", "wacc_appointee"), ]
pr24 <- reshape(pr24[, c("component", "decided_by", "value")], idvar = "component",
                timevar = "decided_by", direction = "wide")
pr24$change <- pr24$value.CMA - pr24$value.Ofwat
pr24
#>                component value.CMA value.Ofwat  change
#> 3                    rfr    0.0240      0.0152  0.0088
#> 5                    tmr    0.0695      0.0683  0.0012
#> 7                    erp    0.0455      0.0531 -0.0076
#> 23        cost_of_equity    0.0570      0.0510  0.0060
#> 25 cost_of_embedded_debt    0.0238      0.0277 -0.0039
#> 27      cost_of_new_debt    0.0378      0.0374  0.0004
#> 33          cost_of_debt    0.0297      0.0315 -0.0018
#> 35        wacc_appointee    0.0420      0.0403  0.0017
```

![Dot plot comparing Ofwat's and the CMA's PR24 cost of capital
components. The CMA's cost of equity is 5.70% against Ofwat's 5.10%; its
cost of debt is lower, 2.97% against
3.15%.](figures/appeals-components-1.png)

The CMA’s cost of equity was 0.60 points higher than Ofwat’s, and its
cost of debt 0.18 points lower. With 55% notional gearing, the equity
change outweighs the debt change, and the allowed return rose from 4.03%
to 4.20%. The CMA attributes the increase to market movements, chiefly
higher interest rates since Ofwat decided, together with some changes of
method, and says it accounts for over half of the extra revenue it
allowed. By the CMA’s count, real government bond yields had risen by
around 90 basis points since Ofwat’s cut-off date of 30 September 2024.

## 4. Appeals won more revenue in 2021 than in 2026

``` r

# PR19: wholesale revenue against Ofwat's final determination.
# PR24: total revenue against Ofwat's determination as updated afterwards.
pr19 <- det[det$review == "PR19" & det$metric == "allowed_revenue" &
              det$price_control == "wholesale", ]
r24 <- det[det$review == "PR24" & det$metric == "allowed_revenue" &
             det$price_control == "appointee" & det$stage != "final_determination", ]
rev <- rbind(pr19, r24)
uplift <- reshape(rev[, c("review", "company", "decided_by", "value")],
                  idvar = c("review", "company"), timevar = "decided_by", direction = "wide")
uplift$change_pct <- 100 * (uplift$value.CMA / uplift$value.Ofwat - 1)
uplift
#>     review company value.CMA value.Ofwat change_pct
#> 23    PR19     ANH      5916        5708  3.6440084
#> 39    PR19     BRL       547         502  8.9641434
#> 57    PR19     NES      3230        3115  3.6918138
#> 75    PR19     YKY      4971        4823  3.0686295
#> 108   PR24     ANH      9797        9647  1.5548875
#> 189   PR24     NES      5190        5199 -0.1731102
#> 270   PR24     SEW      1740        1679  3.6331149
#> 303   PR24     SRN      6646        6491  2.3879217
#> 502   PR24     WSX      3734        3628  2.9217200
```

![Dot plot of the change in allowed revenue won on appeal, by company.
At PR19 the four appellants gained between 3.1% and 9%. At PR24 the five
gained between -0.2% and 3.6%, with Northumbrian slightly below
Ofwat.](figures/appeals-revenue-1.png)

The four companies that appealed PR19 gained between 3.1% and 9.0% in
wholesale revenue, GBP 516m between them in 2017-18 prices; Bristol
Water gained the most. In 2026 the five appellants gained GBP 463m
between them, which the CMA put at 17% of what they had sought. Anglian
and Northumbrian appealed both times. Northumbrian’s second appeal left
it with 0.2% less revenue than Ofwat had allowed. The CMA allowed it GBP
90m less for base costs, and moved its Suffolk network scheme (GBP 129m)
out of the allowance and into a gated process, where Northumbrian can
apply to Ofwat for the funding later.

## 5. Two thirds of the extra enhancement money is conditional

The CMA’s totex tables show its enhancement allowances including
“potential further funding” for schemes moved into gated processes.
`ofwat` keeps that amount as a separate metric.

``` r

# Ofwat's figures as the CMA compared them: appointee level, as updated.
d24 <- det[det$review == "PR24" & det$price_control == "appointee" &
             det$stage != "final_determination", ]
pick <- function(metric, who, codes) {
  x <- d24[d24$metric == metric & d24$decided_by == who, ]
  x$value[match(codes, x$company)]
}
enh <- data.frame(company = c("ANH", "NES", "SEW", "SRN", "WSX"))
enh$ofwat <- pick("totex_enhancement", "Ofwat", enh$company)
enh$cma <- pick("totex_enhancement", "CMA", enh$company)
enh$gated <- pick("totex_enhancement_gated", "CMA", enh$company)
enh$increase <- enh$cma - enh$ofwat
enh
#>   company ofwat  cma gated increase
#> 1     ANH  4942 5195   184      253
#> 2     NES  2642 3110   450      468
#> 3     SEW   566  690    40      124
#> 4     SRN  4574 4796   223      222
#> 5     WSX  2093 2370     0      277
```

![Bar chart of the increase in PR24 enhancement totex the CMA allowed
over Ofwat, by company, next to the part that is potential further
funding for gated schemes. In total the increase is GBP 1,344m, of which
GBP 897m is gated.](figures/appeals-gated-1.png)

The other GBP 447m or so is confirmed. It is a rough figure, because the
gated amounts are before frontier shift and the increase is after it.
The CMA’s tables show where it comes from:

``` r

# CMA (2026), Volume 5, Tables 10.2 to 14.2, GBP m. Changes to modelling and
# individual assessments, less schemes taken out ("Total CMA determination
# changes"), and the deductions for frontier shift, net of real price effects.
rest <- data.frame(
  company     = c("ANH", "NES", "SEW", "SRN", "WSX"),
  assessment  = c(8, -9, 78, -45, 252),
  shift_ofwat = c(5058 - 4942, 2691 - 2642, 580 - 566, 4654 - 4574, 2146 - 2093),
  shift_cma   = c(55, 22, 8, 36, 28)
)
rest$shift_change <- rest$shift_ofwat - rest$shift_cma
colSums(rest[, -1])
#>   assessment  shift_ofwat    shift_cma shift_change 
#>          284          312          149          163
```

The larger part, GBP 284m, is the CMA’s changes to Ofwat’s modelling and
assessment of schemes, of which Wessex accounts for GBP 252m. (The CMA’s
summary gives GBP 289m in all.) The remaining GBP 163m is a smaller
deduction for frontier shift, the yearly efficiency improvement asked of
every company, which the CMA set at 0.7% against Ofwat’s 1.0%.

Southern’s gated amount, GBP 223m, is the size of its whole increase:
without its gated schemes its enhancement allowance would be what Ofwat
set. Wessex is the exception the other way: none of its GBP 277m
increase depends on a gated scheme.

## Sources

The data come from the Competition Commission’s 2010 report on Bristol
Water and the CMA’s reports of 2015 (Bristol Water), 2021 (Anglian,
Bristol, Northumbrian and Yorkshire) and 2026 (Anglian, Northumbrian,
South East, Southern and Wessex), all published on GOV.UK under the Open
Government Licence.
[`ofwat_sources()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_sources.md)
lists each document with its URL and checksum, and every row of
[`ofwat_wacc()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_wacc.md)
and
[`ofwat_determinations()`](https://charlescoverdale.github.io/ofwat/reference/ofwat_determinations.md)
names the table and page it comes from.

Facts quoted from other documents: the Competition Commission’s 2010
report, paragraph 9.13; the CMA’s 2021 report, footnote 2264, and its
2026 final determinations, Volume 4, paragraph 7.11 and the summary,
paragraphs 34 and 35; and National Audit Office (2025), paragraph 3.11.

### Further reading

- Competition and Markets Authority (2026). *Water PR24 references:
  final determinations*.
  <https://www.gov.uk/cma-cases/water-pr24-price-redeterminations>
- Economic Consulting Associates (2017). *Recommendations for the
  weighted average cost of capital 2020-2025*, for the Consumer Council
  for Water. Allowed returns in energy and water, 2004 to 2017, as
  vanilla WACCs.
  <https://www.ccw.org.uk/app/uploads/2017/12/Recommendations-for-the-Weighted-Average-Cost-of-Capital-2020-2025.pdf>
- Helm, D. (2020). Thirty years after water privatization: is the
  English model the envy of the world? *Oxford Review of Economic
  Policy* 36(1), 69-85. <https://doi.org/10.1093/oxrep/grz031>
- Independent Water Commission (2025). *Final report*.
  <https://assets.publishing.service.gov.uk/media/687dfcc4312ee8a5f0806be6/Independent_Water_Commission_-_Final_Report_-_21_July.pdf>
- National Audit Office (2025). *Regulating for investment and outcomes
  in the water sector*. HC 853.
  <https://www.nao.org.uk/wp-content/uploads/2025/04/regulating-for-investment-and-outcomes-in-the-water-sector.pdf>
- UK Regulators Network (2025). *Cost of capital: annual update report*.
  Allowed returns across UK regulators, in separate tables for CPIH-real
  and RPI-real decisions.
  <https://ukrn.org.uk/app/uploads/2025/12/UKRN-Annual-Cost-of-Capital-Report-2025-edition-final-Dec-2025.pdf>

The full source of this article, including the chart code, is in the
package repository at `vignettes/articles/appeals.Rmd.orig`.
