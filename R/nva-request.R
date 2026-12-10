#' NVA API base URL
#'
#' Returns the base URL for the configured API environment.
#'
#' @return Character. The API base URL.
#' @export
#' @examples
#' nva_base_url()
nva_base_url <- function() {
  env <- nva_env()
  if (env == "test") {
    "https://api.test.nva.aws.unit.no"
  } else {
    "https://api.nva.unit.no"
  }
}

#' Build a base NVA API request
#'
#' Creates an [httr2::request] pre-configured with the correct base URL,
#' authentication, user agent, retries and error handling. Use this as a
#' starting point for API calls not covered by another function in this
#' package; see `vignette("nva-custom-queries")`.
#'
#' Identifiers interpolated into the path must be percent-encoded with
#' `utils::URLencode(id, reserved = TRUE)`, because
#' [httr2::req_url_path_append()] does not escape its arguments: an identifier
#' containing `#` would otherwise silently truncate the path and fetch a
#' different record.
#'
#' @return An `httr2_request` object.
#' @seealso [nva_req_write()] for requests that are not safe to retry.
#' @export
#' @examples
#' nva_req()
nva_req <- function() {
  httr2::request(nva_base_url()) |>
    httr2::req_headers(
      Accept = "application/json"
    ) |>
    httr2::req_user_agent(nva_user_agent()) |>
    httr2::req_retry(max_tries = 3) |>
    nva_req_auth() |>
    httr2::req_error(body = nva_error_body)
}

#' Build a base NVA API request for a write endpoint
#'
#' Like [nva_req()], but only rate limiting (HTTP 429) is retried. httr2 also
#' treats HTTP 503 as transient, which is safe for a read and not for a write:
#' a gateway that returns 503 after the record was already created would
#' duplicate it on retry. Use this instead of [nva_req()] for any request that
#' is not safe to repeat.
#'
#' @return An `httr2_request` object.
#' @seealso [nva_req()] for read requests.
#' @export
#' @examples
#' nva_req_write()
nva_req_write <- function() {
  httr2::req_retry(
    nva_req(),
    max_tries = 3,
    is_transient = function(resp) httr2::resp_status(resp) == 429
  )
}

#' User agent string identifying the package to the API
#'
#' @return Character. The user agent string.
#' @noRd
nva_user_agent <- function() {
  paste0(
    "nva/",
    utils::packageVersion("nva"),
    " (https://github.com/capro-uio/nva)"
  )
}

#' Get the configured NVA API environment
#'
#' @return Character. Either `"test"` or `"production"`.
#' @noRd
nva_env <- function() {
  env <- tolower(trimws(Sys.getenv("NVA_API_ENV", "production")))
  if (!env %in% c("test", "production")) {
    cli::cli_abort(c(
      "Invalid {.envvar NVA_API_ENV} value: {.val {env}}.",
      "i" = "Use {.val test} or {.val production}."
    ))
  }
  env
}

#' Extract a human-readable error message from an NVA API response
#'
#' @param resp An `httr2_response` object.
#' @return Character. A formatted error message for httr2's error handler.
#' @noRd
nva_error_body <- function(resp) {
  body <- tryCatch(
    httr2::resp_body_json(resp),
    error = function(e) NULL
  )
  if (is.null(body)) {
    return(httr2::resp_status_desc(resp))
  }

  msg <- body$title %||% body$error %||% "API error"
  detail <- body$detail %||% body$message %||% ""
  if (nzchar(detail)) paste0(msg, ": ", detail) else msg
}
