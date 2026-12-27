# Company register and company history.
#
# Both tables are curated by hand in data-raw/: companies.csv has one row
# per Ofwat appointee, current and former, and company_events.csv one row
# per licence merger, variation, rename or acquisition by another water
# group. Every row carries the URL of its source. This script checks:
#
# * each code and legal name against the CMA's PR24 glossary, which lists
#   the company acronyms in Ofwat's PR24 glossary;
# * each company's type against the CMA's PR19 report, whose wastewater
#   cost model (Table 4-8) covers exactly the water and sewerage companies
#   and whose water model (Table 4-7) covers every company.

read_curated <- function(file) {
  utils::read.csv(file.path("data-raw", file), stringsAsFactors = FALSE, na.strings = "",
                  encoding = "UTF-8", colClasses = c(company_number = "character"))
}

build_companies <- function() {
  co <- read_curated("companies.csv")
  need <- c("code", "name", "legal_name", "type", "active", "successor", "company_number",
            "trading_names", "region", "owner", "owner_as_of", "source_id", "company_url",
            "owner_url", "notes")
  if (!identical(names(co), need)) stop("data-raw/companies.csv columns are not as expected.")
  stopifnot(
    !anyDuplicated(co$code),
    all(co$type %in% c("WaSC", "WoC")),
    is.logical(co$active), !anyNA(co$active),
    all(is.na(co$successor[co$active])),
    all(co$successor[!co$active] %in% co$code[co$active]),
    !anyNA(co$source_id),
    all(grepl("^[0-9]{8}$", co$company_number)),
    all(grepl("^https://", c(co$company_url, co$owner_url))),
    !anyNA(as.Date(co$owner_as_of)),
    sum(co$active) == 16L
  )

  # Codes and legal names: each legal name must appear in the CMA glossary,
  # followed within a short distance by its code in quotes (the glossary is
  # in two columns, so the text around each entry is jumbled).
  lines <- pdf_lines(fetch_source("cma_pr24_vol6"))
  start <- which(trimws(lines$text) == "Glossary")
  if (length(start) != 1L) stop("Glossary heading not found in CMA PR24 volume 6.")
  gl <- gsub("\\s+", " ", paste(trimws(lines$text[start:nrow(lines)]), collapse = " "))
  for (i in seq_len(nrow(co))) {
    at <- gregexpr(co$legal_name[i], gl, fixed = TRUE)[[1]]
    if (at[1] < 0) stop("Legal name not in the CMA glossary: ", co$legal_name[i])
    windows <- substr(rep(gl, length(at)), at, at + nchar(co$legal_name[i]) + 150L)
    if (!any(grepl(paste0("\u2018", co$code[i], "\u2019"), windows, fixed = TRUE))) {
      stop("Code ", co$code[i], " does not follow '", co$legal_name[i], "' in the CMA glossary.")
    }
  }

  # Types: the PR19 tables use NWT for United Utilities.
  pr19 <- pdf_lines(fetch_source("cma_pr19_final"))
  model_codes <- function(heading) {
    block <- table_block(pr19, heading, end = "^\\s*Total\\b", max_lines = 40)
    codes <- sub("^\\s*([A-Z]{3})\\s+[0-9].*$", "\\1", block$text)
    codes <- codes[grepl("^[A-Z]{3}$", codes)]
    sort(sub("^NWT$", "UUW", codes))
  }
  water <- model_codes("Table 4-7:")
  wastewater <- model_codes("Table 4-8:")
  if (!identical(water, sort(co$code))) stop("Codes differ from CMA PR19 Table 4-7.")
  if (!identical(wastewater, sort(co$code[co$type == "WaSC"]))) {
    stop("Water and sewerage companies differ from CMA PR19 Table 4-8.")
  }

  attr(co, "source_ids") <- c(unique(co$source_id), "cma_pr19_final")
  co
}

build_company_events <- function(companies) {
  ev <- utils::read.csv(file.path("data-raw", "company_events.csv"), stringsAsFactors = FALSE,
                        na.strings = "", encoding = "UTF-8")
  need <- c("date", "event", "code", "companies", "description", "source_url", "retrieved")
  if (!identical(names(ev), need)) stop("data-raw/company_events.csv columns are not as expected.")
  codes <- unlist(strsplit(ev$code, "; ", fixed = TRUE))
  stopifnot(
    !anyNA(ev),
    !anyNA(as.Date(ev$date)),
    all(ev$event %in% c("licence merger", "licence variation", "rename", "acquisition")),
    all(codes %in% companies$code),
    all(grepl("^https://", ev$source_url)),
    !anyDuplicated(ev[, c("date", "event", "companies")])
  )
  ev[order(ev$date, ev$code), ]
}
