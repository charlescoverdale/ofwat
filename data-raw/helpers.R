# Shared helpers for the data-raw build scripts. Not part of the package.
#
# Source documents are not committed (data-raw/sources/ is gitignored). Put
# them in data-raw/sources/ or set OFWAT_SOURCES to another folder. GOV.UK
# documents download on first use; any other file must be saved by hand,
# under the path given in data-raw/source_register.csv.

sources_dir <- function() {
  path <- Sys.getenv("OFWAT_SOURCES", "")
  if (!nzchar(path)) {
    path <- file.path("data-raw", "sources")
    dir.create(path, showWarnings = FALSE)
  }
  if (!dir.exists(path)) {
    stop("Source folder not found: ", path, ". Set OFWAT_SOURCES.")
  }
  normalizePath(path)
}

source_path <- function(file) file.path(sources_dir(), file)

# Read the hand-maintained source register (one row per document).
read_register <- function() {
  utils::read.csv(file.path("data-raw", "source_register.csv"),
                  stringsAsFactors = FALSE, na.strings = "")
}

# Return the local path of a registered source, downloading it first if it
# is missing and the register allows a download (gov.uk documents only:
# nothing is ever fetched from ofwat.gov.uk). The file's SHA-256 must match
# the register, so a silently re-issued document stops the build.
fetch_source <- function(source_id) {
  reg <- read_register()
  row <- reg[reg$source_id == source_id, ]
  if (nrow(row) != 1L) stop("Unknown source_id: ", source_id)
  path <- source_path(row$file)
  if (!file.exists(path)) {
    if (is.na(row$download) || row$download != "yes") {
      stop("Missing source file ", path, ". Save it by hand from the page_url in ",
           "data-raw/source_register.csv.")
    }
    if (grepl("ofwat\\.gov\\.uk", row$url)) stop("Refusing to fetch from ofwat.gov.uk.")
    dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
    utils::download.file(row$url, path, mode = "wb", quiet = TRUE)
  }
  sha <- sha256_file(path)
  if (!is.na(row$sha256) && sha != row$sha256) {
    stop("SHA-256 mismatch for ", source_id, ": the document has changed. ",
         "Check it and update source_register.csv.")
  }
  path
}

sha256_file <- function(path) {
  con <- file(path, "rb")
  on.exit(close(con))
  paste(openssl::sha256(con))
}

# PDF text, one element per line, with page numbers kept alongside.
pdf_lines <- function(path) {
  pages <- pdftools::pdf_text(path)
  out <- lapply(seq_along(pages), function(i) {
    l <- strsplit(pages[[i]], "\n", fixed = TRUE)[[1]]
    data.frame(page = i, text = l, stringsAsFactors = FALSE)
  })
  do.call(rbind, out)
}

# The lines of one table: from the line that starts with `heading` (for
# example "Table 10.3:") to the first "Source:" line after it. Stops if the
# heading is not found exactly once.
table_block <- function(lines, heading, end = "^\\s*Source:", max_lines = 80) {
  start <- which(startsWith(trimws(lines$text), heading))
  if (length(start) != 1L) {
    stop("Expected one line starting with '", heading, "', found ", length(start))
  }
  rest <- seq(start, min(start + max_lines, nrow(lines)))
  stop_at <- rest[grepl(end, lines$text[rest])][1]
  if (is.na(stop_at)) stop("No end line found for '", heading, "'")
  block <- lines[start:stop_at, ]
  attr(block, "heading") <- heading
  block
}

# Parse the numbers on a text line. Handles GBP signs, thousands commas,
# percentages, unicode minus and en dash minus, and (x) negatives. A lone
# "-" (a not-applicable cell) becomes NA.
parse_numbers <- function(text) {
  text <- gsub("\u00a3", "", text)
  text <- gsub("[\u2013\u2212]", "-", text)
  tokens <- regmatches(text, gregexpr("\\(?[-+]?[0-9][0-9,]*\\.?[0-9]*\\)?%?|(?<=\\s)-(?=\\s|$)",
                                      text, perl = TRUE))[[1]]
  vapply(tokens, function(tok) {
    if (tok == "-") return(NA_real_)
    neg <- grepl("^\\(.*\\)%?$", tok)
    pct <- grepl("%$", tok)
    x <- as.numeric(gsub("[(),%+]", "", tok))
    if (neg) x <- -x
    if (pct) x <- x / 100
    x
  }, numeric(1), USE.NAMES = FALSE)
}

# Numbers on the row of a table block whose label matches `label` at the
# start of the line (after trimming). `n` is the number of values expected;
# the row must yield exactly that many.
row_values <- function(block, label, n, fixed_label = TRUE) {
  txt <- trimws(block$text)
  hit <- if (fixed_label) startsWith(txt, label) else grepl(label, txt, perl = TRUE)
  idx <- which(hit)
  if (length(idx) != 1L) {
    stop("Expected one row '", label, "' in ", attr(block, "heading"), ", found ", length(idx))
  }
  rest <- if (fixed_label) substring(txt[idx], nchar(label) + 1L) else
    sub(label, "", txt[idx], perl = TRUE)
  vals <- parse_numbers(rest)
  if (length(vals) != n) {
    stop("Row '", label, "' in ", attr(block, "heading"), " has ", length(vals),
         " values, expected ", n, ": ", txt[idx])
  }
  list(values = vals, page = block$page[idx])
}

# One output row in the long determinations layout.
det_row <- function(review, decided_by, stage, company, price_control, metric,
                    value, unit, price_base, period, source_id, location,
                    notes = NA_character_) {
  data.frame(review = review, regulator = "Ofwat", decided_by = decided_by,
             stage = stage, company = company, price_control = price_control,
             metric = metric, period = period, value = value, unit = unit,
             price_base = price_base, source_id = source_id,
             location = location, notes = notes, stringsAsFactors = FALSE)
}

# One output row in the long allowed-return layout.
wacc_row <- function(review, decided_by, company, component, value, basis,
                     source_id, location, notes = NA_character_) {
  data.frame(review = review, regulator = "Ofwat", decided_by = decided_by,
             company = company, component = component, value = value,
             basis = basis, source_id = source_id, location = location,
             notes = notes, stringsAsFactors = FALSE)
}

page_ref <- function(table, page) paste0(table, " (PDF page ", page, ")")
