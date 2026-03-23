#' Get an organization by Cristin identifier
#'
#' Retrieves a single organization record from NVA.
#'
#' @param id Character. The Cristin organization identifier
#'   (e.g., `"185.90.0.0"` for University of Oslo).
#' @return A list with the organization data.
#' @export
nva_organization <- function(id) {
  resp <- nva_req() |>
    httr2::req_url_path_append("cristin", "organization", id) |>
    httr2::req_perform()
  httr2::resp_body_json(resp)
}

#' Search for organizations
#'
#' Search for organizations by query string.
#'
#' @param query Character. Search term.
#' @param depth Character. Organization tree depth to include.
#'   One of `"full"` or `"top"`. Defaults to `"top"`.
#' @return A list with the search results.
#' @export
nva_organizations <- function(query, depth = c("top", "full")) {
  depth <- match.arg(depth)
  resp <- nva_req() |>
    httr2::req_url_path_append("cristin", "organization") |>
    httr2::req_url_query(query = query, depth = depth) |>
    httr2::req_perform()
  httr2::resp_body_json(resp)
}
