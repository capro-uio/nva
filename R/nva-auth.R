#' Check if NVA authentication is configured
#'
#' Checks whether the environment variables `NVA_CLIENT_ID` and
#' `NVA_CLIENT_SECRET` are set.
#'
#' @return Logical, `TRUE` if both credentials are available.
#' @export
#' @examples
#' nva_has_auth()
nva_has_auth <- function() {
  id <- Sys.getenv("NVA_CLIENT_ID", "")
  secret <- Sys.getenv("NVA_CLIENT_SECRET", "")
  nzchar(id) && nzchar(secret)
}

#' Load NVA credentials from a SIKT JSON file
#'
#' Reads a credentials JSON file (as provided by SIKT) and sets the
#' `NVA_CLIENT_ID`, `NVA_CLIENT_SECRET`, `NVA_API_ENV`, and
#' `NVA_TOKEN_URL` environment variables for the current R session.
#'
#' @param path Path to the JSON credentials file. The file should contain
#'   `clientId`, `clientSecret`, and `tokenUrl` fields.
#' @return Invisible `TRUE`, called for its side effect of setting
#'   environment variables.
#' @export
#' @examples
#' \dontrun{
#' nva_auth_file("path/to/sikt-credentials.json")
#' }
nva_auth_file <- function(path) {
  if (!file.exists(path)) {
    cli::cli_abort("Credentials file not found: {.file {path}}")
  }
  creds <- jsonlite::read_json(path)

  required <- c("clientId", "clientSecret", "tokenUrl")
  missing <- setdiff(required, names(creds))
  if (length(missing) > 0) {
    cli::cli_abort(
      "Credentials file missing fields: {.field {missing}}"
    )
  }

  env <- if (grepl("test", creds$tokenUrl, fixed = TRUE)) {
    "test"
  } else {
    "production"
  }

  Sys.setenv(
    NVA_CLIENT_ID = creds$clientId,
    NVA_CLIENT_SECRET = creds$clientSecret,
    NVA_API_ENV = env,
    NVA_TOKEN_URL = creds$tokenUrl
  )

  cli::cli_alert_success(
    "Loaded NVA credentials for {.val {env}} environment"
  )
  invisible(TRUE)
}

#' Build the OAuth client for NVA API authentication
#'
#' @return An `httr2_oauth_client` object.
#' @noRd
nva_client <- function() {
  httr2::oauth_client(
    id = Sys.getenv("NVA_CLIENT_ID"),
    secret = Sys.getenv("NVA_CLIENT_SECRET"),
    token_url = nva_token_url(),
    name = "nva"
  )
}

#' Get the OAuth token URL
#'
#' Uses `NVA_TOKEN_URL` when set (by [nva_auth_file()] or by the user),
#' otherwise the default endpoint for the configured environment.
#'
#' @return Character. The Cognito token endpoint URL.
#' @noRd
nva_token_url <- function() {
  from_creds <- Sys.getenv("NVA_TOKEN_URL", "")
  if (nzchar(from_creds)) {
    check_token_url_instance(from_creds)
    return(from_creds)
  }
  if (nva_env() == "test") {
    "https://nva-test-ext.auth.eu-west-1.amazoncognito.com/oauth2/token"
  } else {
    "https://nva-prod-ext.auth.eu-west-1.amazoncognito.com/oauth2/token"
  }
}

#' Add OAuth authentication to an NVA request
#'
#' @param req An `httr2_request` object.
#' @return The request, with authentication added if credentials are available.
#' @noRd
nva_req_auth <- function(req) {
  if (!nva_has_auth()) {
    return(req)
  }
  httr2::req_oauth_client_credentials(req, client = nva_client())
}

#' Abort when the token endpoint and the target API are different instances
#'
#' Switching `NVA_API_ENV` without reloading credentials would otherwise send a
#' token minted for one instance to the other, which the API rejects with an
#' opaque 401. Only NVA's own Cognito hosts are checked, so a custom token
#' endpoint is left alone.
#'
#' @noRd
check_token_url_instance <- function(token_url) {
  instance <- if (grepl("nva-test-ext", token_url, fixed = TRUE)) {
    "test"
  } else if (grepl("nva-prod-ext", token_url, fixed = TRUE)) {
    "production"
  } else {
    return(invisible(NULL))
  }

  env <- nva_env()
  if (!identical(instance, env)) {
    cli::cli_abort(c(
      paste0(
        "{.envvar NVA_TOKEN_URL} is for the {.val {instance}} instance, ",
        "but {.envvar NVA_API_ENV} targets {.val {env}}."
      ),
      "i" = paste0(
        "Load credentials for {.val {env}} with {.fn nva_auth_file}, ",
        "or unset {.envvar NVA_TOKEN_URL}."
      )
    ))
  }
  invisible(NULL)
}
