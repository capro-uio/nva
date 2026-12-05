#' Get a person by Cristin identifier
#'
#' Retrieves a single person record from NVA.
#'
#' @param id Character. The Cristin person identifier.
#' @return A list with the person data.
#' @export
nva_person <- function(id) {
  resp <- nva_req() |>
    httr2::req_url_path_append("cristin", "person", id) |>
    httr2::req_perform()
  httr2::resp_body_json(resp)
}

#' Search for persons
#'
#' Search for persons by name or organization.
#'
#' @param name Character. Surname to search for.
#' @param organization Character. Organization identifier.
#' @return A list with the search results.
#' @export
nva_persons <- function(name = NULL, organization = NULL) {
  if (is.null(name) && is.null(organization)) {
    cli::cli_abort(
      "Provide at least one of {.arg name} or {.arg organization}."
    )
  }
  query <- compact(list(name = name, organization = organization))
  resp <- nva_req() |>
    httr2::req_url_path_append("cristin", "person") |>
    httr2::req_url_query(!!!query) |>
    httr2::req_perform()
  httr2::resp_body_json(resp)
}
