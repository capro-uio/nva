#' Get a person by Cristin identifier
#'
#' Retrieves a single person record from NVA.
#'
#' @param id Character. The Cristin person identifier.
#' @return An `nva_person` object (S3-classed list).
#' @export
#' @examplesIf requireNamespace("vcr", quietly = TRUE)
#' \dontshow{vcr::insert_example_cassette("nva-person", package = "nva")}
#' nva_person("1234")
#' \dontshow{vcr::eject_cassette()}
nva_person <- function(id) {
  res <- nva_req() |>
    httr2::req_url_path_append("cristin", "person", path_segment(id)) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
  new_nva_person(res)
}

#' Search for persons
#'
#' Search for persons by name or organization.
#'
#' @param name Character. Surname to search for.
#' @param organization Character. Organization identifier.
#' @inheritParams nva_organizations
#' @return An `nva_search_result` data frame with columns `cristin_id`,
#'   `first_name`, `last_name`, and `verified`.
#'   The total number of matches and the URL of the next page are
#'   attached as the `total_hits` and `next_results` attributes.
#' @export
#' @examplesIf requireNamespace("vcr", quietly = TRUE)
#' \dontshow{vcr::insert_example_cassette("nva-persons", package = "nva")}
#' nva_persons(name = "Mowinckel")
#' \dontshow{vcr::eject_cassette()}
nva_persons <- function(name = NULL, organization = NULL, ...) {
  if (is.null(name) && is.null(organization)) {
    cli::cli_abort(
      "Provide at least one of {.arg name} or {.arg organization}."
    )
  }
  params <- compact(c(
    list(name = name, organization = organization),
    list(...)
  ))
  res <- nva_req() |>
    httr2::req_url_path_append("cristin", "person") |>
    httr2::req_url_query(!!!params) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
  df <- persons_to_df(res$hits)
  new_nva_search_result(df, res$size, res$nextResults)
}

#' Get person preferences
#'
#' Retrieve promoted publications and other preferences for a person.
#'
#' @param person_uri Character. The full person URI
#'   (e.g., `"https://api.nva.unit.no/cristin/person/12345"`).
#'   Will be URL-encoded automatically.
#' @return A list with person preferences.
#' @export
#' @examplesIf requireNamespace("vcr", quietly = TRUE)
#' \dontshow{
#'   vcr::insert_example_cassette("nva-person-preferences", package = "nva")
#' }
#' nva_person_preferences("https://api.nva.unit.no/cristin/person/12345")
#' \dontshow{vcr::eject_cassette()}
nva_person_preferences <- function(person_uri) {
  encoded <- utils::URLencode(person_uri, reserved = TRUE)
  nva_req() |>
    httr2::req_url_path_append("person-preferences", encoded) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
}

#' @noRd
new_nva_person <- function(x) {
  structure(x, class = c("nva_person", "list"))
}

#' @export
print.nva_person <- function(x, ...) {
  first <- extract_typed_value(x$names, "FirstName")
  last <- extract_typed_value(x$names, "LastName")
  cid <- extract_typed_value(x$identifiers, "CristinIdentifier")
  cli::cli_h1("{first} {last}")
  cli::cli_text("Cristin ID: {cid}")
  if (length(x$affiliations) > 0) {
    active <- Filter(function(a) isTRUE(a$active), x$affiliations)
    if (length(active) > 0) {
      cli::cli_h2("Active affiliations")
      roles <- vapply(
        active,
        function(a) a$role$labels$en %||% a$role$labels$nb %||% "",
        character(1)
      )
      orgs <- vapply(
        active,
        function(a) id_from_url(a$organization),
        character(1)
      )
      bullets <- paste(roles, "at", orgs)
      names(bullets) <- rep("*", length(bullets))
      cli::cli_bullets(bullets)
    }
  }
  invisible(x)
}

#' @noRd
persons_to_df <- function(hits) {
  ret <- data.frame(
    cristin_id = vapply(
      hits,
      function(h) extract_typed_value(h$identifiers, "CristinIdentifier"),
      character(1)
    ),
    first_name = vapply(
      hits,
      function(h) extract_typed_value(h$names, "FirstName"),
      character(1)
    ),
    last_name = vapply(
      hits,
      function(h) extract_typed_value(h$names, "LastName"),
      character(1)
    ),
    verified = vapply(hits, function(h) isTRUE(h$verified), logical(1)),
    stringsAsFactors = FALSE
  )
  ret
}
