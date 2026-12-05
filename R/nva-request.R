nva_base_url <- function() {
  env <- nva_env()
  if (env == "test") {
    "https://api.test.nva.aws.unit.no"
  } else {
    "https://api.nva.unit.no"
  }
}

nva_env <- function() {
  tolower(Sys.getenv("NVA_API_ENV", "production"))
}

nva_req <- function() {
  httr2::request(nva_base_url()) |>
    httr2::req_headers(
      Accept = "application/json"
    ) |>
    nva_req_auth() |>
    httr2::req_error(body = nva_error_body)
}

nva_error_body <- function(resp) {
  body <- tryCatch(
    httr2::resp_body_json(resp),
    error = function(e) NULL
  )
  if (is.null(body)) {
    return("Unable to parse error details.")
  }
  msg <- body$title %||% body$error %||% "API error"
  detail <- body$detail %||% body$message %||% ""
  if (nzchar(detail)) {
    paste0(msg, ": ", detail)
  } else {
    msg
  }
}
