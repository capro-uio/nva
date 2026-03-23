`%||%` <- function(x, y) if (is.null(x)) y else x

null2na <- function(x) {
  if (is.null(x)) NA else x
}

compact <- function(x) {
  x[!vapply(x, is.null, logical(1))]
}
