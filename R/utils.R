#' Remove NULL elements from a list
#'
#' @param x A list.
#' @return The list with `NULL` elements removed.
#' @noRd
compact <- function(x) {
  x[!vapply(x, is.null, logical(1))]
}

#' Coerce an API value to a single string, or `NA`
#'
#' Fields the API documents as scalar strings occasionally arrive as `null`,
#' absent, or a nested list. Without this, one malformed record would abort
#' the whole page inside [vapply()].
#'
#' @noRd
as_scalar_chr <- function(x) {
  if (length(x) != 1 || !is.atomic(x)) NA_character_ else as.character(x)
}

#' @noRd
extract_typed_value <- function(x, type) {
  types <- vapply(x, function(el) as_scalar_chr(el$type), character(1))
  i <- match(type, types)
  if (is.na(i)) {
    return(NA_character_)
  }
  as_scalar_chr(x[[i]]$value)
}

#' @noRd
id_from_url <- function(url) {
  if (length(url) != 1) {
    return(NA_character_)
  }
  basename(sub("[?#].*$", "", url))
}

#' Percent-encode a value for use as a single URL path segment
#'
#' [httr2::req_url_path_append()] does not escape its arguments, so an
#' identifier containing `#`, `?` or a space would silently truncate the
#' path, inject a query string, or produce a malformed URL.
#'
#' @noRd
path_segment <- function(x) {
  if (length(x) != 1 || !is.atomic(x) || is.na(x)) {
    cli::cli_abort("Identifier must be a single, non-missing value.")
  }
  utils::URLencode(as.character(x), reserved = TRUE)
}

#' Is tibble loaded in the current session?
#'
#' Search results render as tibbles when tibble is loaded and as plain data
#' frames otherwise. tibble is only a soft dependency, so this is checked at
#' print time rather than assumed.
#'
#' @noRd
tibble_loaded <- function() {
  isNamespaceLoaded("tibble")
}
