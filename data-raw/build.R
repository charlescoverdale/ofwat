# Rebuild every bundled table in inst/extdata from the source files.
#
# Run from the package root:
#   OFWAT_SOURCES=/path/to/sources Rscript data-raw/build.R
#
# Needs pdftools, readxl and openssl (not package dependencies). Each step
# stops on any mismatch between the parsed values and its checks.

source("data-raw/helpers.R")
source("data-raw/ofwat_pr24_cost.R")
source("data-raw/ofwat_pr24.R")
source("data-raw/cma_pr24.R")
source("data-raw/cma_pr19.R")
source("data-raw/cma_bristol.R")
source("data-raw/companies.R")

write_table <- function(x, name) {
  rownames(x) <- NULL
  utils::write.csv(x, file.path("inst", "extdata", paste0(name, ".csv")),
                   row.names = FALSE, na = "", fileEncoding = "UTF-8")
  message(name, ": ", nrow(x), " rows")
}

det <- rbind(build_cma_pr24(), build_ofwat_pr24(), build_cma_pr19(), build_cma_bristol())
det <- prefer_ofwat_pr24(det)
det <- det[order(det$review, det$company, det$metric, det$price_control,
                 det$decided_by, det$stage, det$period), ]
write_table(det, "determinations")

wacc <- rbind(build_cma_pr24_wacc(), build_cma_pr19_wacc(), build_cma_bristol_wacc())
write_table(wacc, "wacc")

# PR24 base cost models: panel (gzipped), dictionary, coefficients and
# efficiency scores.
cost <- build_ofwat_pr24_cost()
con <- gzfile(file.path("inst", "extdata", "cost_panel.csv.gz"), "w", encoding = "UTF-8")
utils::write.csv(cost$panel, con, row.names = FALSE, na = "")
close(con)
message("cost_panel: ", nrow(cost$panel), " rows")
write_table(cost$variables, "cost_variables")
write_table(cost$models, "benchmark")
write_table(cost$efficiency, "efficiency")

comp <- build_companies()
write_table(comp, "companies")
write_table(build_company_events(comp), "company_events")

# Provenance: one row per document, with the datasets that use it.
reg <- read_register()
used <- list(determinations = unique(det$source_id), wacc = unique(wacc$source_id),
             companies = unique(attr(comp, "source_ids")),
             cost_panel = unique(cost$variables$source_id),
             # The appendix is the cross-check for the coefficients.
             benchmark = c(unique(cost$models$source_id), "ofwat_pr24_cost_appendix"),
             efficiency = unique(cost$efficiency$source_id))
reg$datasets <- vapply(reg$source_id, function(id) {
  paste(names(used)[vapply(used, function(u) id %in% u, logical(1))], collapse = "; ")
}, character(1))
reg <- reg[nzchar(reg$datasets), ]
for (id in reg$source_id[!is.na(reg$download) & reg$download == "yes"]) fetch_source(id)
src <- reg[, c("source_id", "publisher", "title", "published", "url", "page_url", "file",
               "retrieved", "licence", "sha256", "datasets", "notes")]
src$file <- basename(src$file)
write_table(src, "sources")
