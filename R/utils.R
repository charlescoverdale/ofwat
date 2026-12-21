# Internal helpers (not exported)

# Path to a bundled CSV in inst/extdata.
.ofwat_extdata <- function(file) {
  path <- system.file("extdata", file, package = "ofwat")
  if (!nzchar(path)) {
    cli::cli_abort("Bundled data file {.file {file}} not found in the ofwat package.")
  }
  path
}

# Read a bundled table (a gzipped CSV when `ext` is ".csv.gz"; read.csv
# decompresses it). Empty strings are missing values; text columns stay
# character, as do the columns named in `character` (codes with leading
# zeros).
.ofwat_read <- function(name, character = NULL, ext = ".csv") {
  classes <- NA
  if (length(character)) {
    classes <- rep("character", length(character))
    names(classes) <- character
  }
  utils::read.csv(.ofwat_extdata(paste0(name, ext)), stringsAsFactors = FALSE,
                  na.strings = "", encoding = "UTF-8", colClasses = classes)
}

# Keep rows whose `col` is in `values` (case-insensitive), or all rows when
# `values` is NULL. Unknown values are an error that lists the valid ones.
.ofwat_filter <- function(x, col, values, arg = col) {
  if (is.null(values)) return(x)
  if (!is.character(values) || anyNA(values)) {
    cli::cli_abort("{.arg {arg}} must be a character vector without missing values.")
  }
  valid <- sort(unique(x[[col]][!is.na(x[[col]])]))
  bad <- values[!toupper(values) %in% toupper(valid)]
  if (length(bad)) {
    cli::cli_abort(c(
      "Unknown {.arg {arg}}: {.val {bad}}.",
      "i" = "Valid values: {.val {valid}}."
    ))
  }
  x[!is.na(x[[col]]) & toupper(x[[col]]) %in% toupper(values), , drop = FALSE]
}

.ofwat_tidy <- function(x) {
  rownames(x) <- NULL
  x
}
