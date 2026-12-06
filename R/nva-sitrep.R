#' NVA situation report
#'
#' Checks package configuration and API connectivity.
#' Useful for diagnosing setup issues.
#'
#' @return None, called for its side effects (prints diagnostic info).
#' @export
#' @examples
#' \dontrun{
#' nva_sitrep()
#' }
nva_sitrep <- function() {
  cli::cli_h1("NVA situation report")

  cli::cli_h2("Package info")
  cli::cli_alert_info("nva version: {utils::packageVersion('nva')}")
  cli::cli_alert_info("R version: {R.version.string}")
  cli::cli_alert_info("OS: {Sys.info()[['sysname']]} {Sys.info()[['release']]}")

  cli::cli_h2("API environment")
  env <- nva_env()
  cli::cli_alert_info("Target: {.val {env}}")
  cli::cli_alert_info("Base URL: {.url {nva_base_url()}}")
  cli::cli_alert_info("Token URL: {.url {nva_token_url()}}")

  cli::cli_h2("Authentication")
  sitrep_check_auth()

  cli::cli_h2("API connectivity")
  sitrep_check_connectivity()

  invisible(NULL)
}

#' Check and report authentication status
#'
#' @return Called for side effects (prints auth diagnostics).
#' @noRd
sitrep_check_auth <- function() {
  id <- Sys.getenv("NVA_CLIENT_ID", "")
  secret <- Sys.getenv("NVA_CLIENT_SECRET", "")

  if (nzchar(id)) {
    cli::cli_alert_success("{.envvar NVA_CLIENT_ID} is set")
  } else {
    cli::cli_alert_danger("{.envvar NVA_CLIENT_ID} is not set")
  }

  if (nzchar(secret)) {
    cli::cli_alert_success("{.envvar NVA_CLIENT_SECRET} is set")
  } else {
    cli::cli_alert_danger("{.envvar NVA_CLIENT_SECRET} is not set")
  }

  if (!nva_has_auth()) {
    cli::cli_alert_warning(
      "Authentication not configured. Most read endpoints work without auth,
       but you may be throttled."
    )
    cli::cli_alert_info(
      "Request API credentials at
       {.url https://nettskjema.no/a/nva-api-tilgang}"
    )
  }
}

#' Check and report API connectivity
#'
#' @return Called for side effects (prints connectivity diagnostics).
#' @noRd
sitrep_check_connectivity <- function() {
  resp <- tryCatch(
    nva_req() |>
      httr2::req_url_path_append("search", "resources") |>
      httr2::req_url_query(results = 1) |>
      httr2::req_perform(),
    error = function(e) {
      cli::cli_alert_danger("Cannot reach API: {conditionMessage(e)}")
      NULL
    }
  )
  if (is.null(resp)) {
    return(invisible(NULL))
  }

  cli::cli_alert_success("API is reachable")
  total <- tryCatch(
    httr2::resp_body_json(resp)$totalHits %||% "unknown",
    error = function(e) {
      cli::cli_alert_warning("Reachable, but the response was not valid JSON")
      NULL
    }
  )
  if (!is.null(total)) {
    cli::cli_alert_info("Total publications in archive: {.val {total}}")
  }
}
