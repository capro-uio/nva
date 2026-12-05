#' Check if NVA authentication is configured
#'
#' Checks whether the environment variables `NVA_CLIENT_ID` and
#' `NVA_CLIENT_SECRET` are set.
#'
#' @return Logical, `TRUE` if both credentials are available.
#' @export
nva_has_auth <- function() {
  id <- Sys.getenv("NVA_CLIENT_ID", "")
  secret <- Sys.getenv("NVA_CLIENT_SECRET", "")
  nzchar(id) && nzchar(secret)
}

nva_client <- function() {
  httr2::oauth_client(
    id = Sys.getenv("NVA_CLIENT_ID"),
    secret = Sys.getenv("NVA_CLIENT_SECRET"),
    token_url = nva_token_url(),
    name = "nva"
  )
}

nva_token_url <- function() {
  env <- nva_env()
  if (env == "test") {
    "https://nva-test-ext.auth.eu-west-1.amazoncognito.com/oauth2/token"
  } else {
    "https://nva-prod-ext.auth.eu-west-1.amazoncognito.com/oauth2/token"
  }
}

nva_req_auth <- function(req) {
  if (!nva_has_auth()) {
    return(req)
  }
  httr2::req_oauth_client_credentials(req, client = nva_client())
}
