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

# Check the values given to a filter: text (or a factor) without missing
# values, each one of `valid` whatever its case. Returns them in upper case.
.ofwat_check <- function(values, valid, arg) {
  if (is.factor(values)) values <- as.character(values)
  if (!is.character(values) || anyNA(values)) {
    cli::cli_abort("{.arg {arg}} must be a character vector without missing values.",
                   class = "ofwat_bad_input")
  }
  if (!length(values)) {
    cli::cli_abort(c(
      "{.arg {arg}} is empty.",
      "i" = "Leave it out, or set it to {.code NULL}, for every value."
    ), class = "ofwat_bad_input")
  }
  values <- trimws(values)
  bad <- unique(values[!toupper(values) %in% toupper(valid)])
  if (length(bad)) {
    cli::cli_abort(c(
      "Unknown {.arg {arg}}: {.val {bad}}.",
      "i" = "Valid values: {.val {valid}}."
    ), class = "ofwat_bad_input")
  }
  toupper(values)
}

# Keep the rows of `x` that match every filter in `filters`, a named list of
# column = values in which NULL means no filter. Values are checked against
# the whole table (or `valid`, a named list), so a value is only "unknown" if
# it appears nowhere, not because another filter has removed it. Values that
# are known but have no row left are reported in a message, with `hint`.
.ofwat_filter <- function(x, filters, valid = list(), hint = NULL) {
  filters <- filters[!vapply(filters, is.null, logical(1))]
  keep <- rep(TRUE, nrow(x))
  for (col in names(filters)) {
    known <- valid[[col]]
    if (is.null(known)) known <- sort(unique(x[[col]][!is.na(x[[col]])]))
    filters[[col]] <- .ofwat_check(filters[[col]], known, col)
    keep <- keep & toupper(x[[col]]) %in% filters[[col]]
  }
  x <- x[keep, , drop = FALSE]
  gone <- lapply(names(filters), function(col) {
    setdiff(filters[[col]], toupper(x[[col]]))
  })
  names(gone) <- names(filters)
  .ofwat_report_gone(gone[lengths(gone) > 0], hint)
  x
}

# Say which of the requested values have no rows.
.ofwat_report_gone <- function(gone, hint = NULL) {
  if (!length(gone)) return(invisible())
  what <- paste0(names(gone), " ", vapply(gone, paste, character(1), collapse = ", "))
  cli::cli_inform(c("!" = "No rows for this combination of filters: {what}.", "i" = hint),
                  class = "ofwat_no_rows")
}

# A single TRUE or FALSE.
.ofwat_flag <- function(value, arg) {
  if (!is.logical(value) || length(value) != 1L || is.na(value)) {
    cli::cli_abort("{.arg {arg}} must be {.code TRUE} or {.code FALSE}.",
                   class = "ofwat_bad_input")
  }
}

.ofwat_tidy <- function(x) {
  rownames(x) <- NULL
  x
}
