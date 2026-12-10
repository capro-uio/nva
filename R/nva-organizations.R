#' Get an organization by Cristin identifier
#'
#' Retrieves a single organization record from NVA.
#'
#' @param id Character. The Cristin organization identifier
#'   (e.g., `"185.90.0.0"` for University of Oslo).
#' @param version Character. API version string for the Accept header
#'   (e.g., `"2023-05-26"`). If `NULL` (default), uses the default
#'   API version.
#' @return An `nva_organization` object (S3-classed list).
#' @export
#' @examplesIf requireNamespace("vcr", quietly = TRUE)
#' \dontshow{vcr::insert_example_cassette("nva-organization", package = "nva")}
#' nva_organization("185.90.0.0")
#' \dontshow{vcr::eject_cassette()}
nva_organization <- function(id, version = NULL) {
  res <- nva_organization_req(id, version) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
  new_nva_organization(res)
}

#' Build the request for a single organization
#'
#' Separate from [nva_organization()] so the `version` Accept header can be
#' tested without performing a request: vcr matches on method, URI and body,
#' never on headers.
#'
#' @noRd
nva_organization_req <- function(id, version = NULL) {
  req <- nva_req() |>
    httr2::req_url_path_append("cristin", "organization", path_segment(id))
  if (is.null(version)) {
    return(req)
  }
  httr2::req_headers(
    req,
    Accept = paste0("application/json; version=", version)
  )
}

#' Search for organizations
#'
#' Search for organizations by query string.
#'
#' @param query Character. Search term.
#' @param depth Character. Organization tree depth to include.
#'   One of `"full"` or `"top"`. Defaults to `"top"`.
#' @param ... Additional query parameters (e.g., `page`, `results`).
#' @return An `nva_search_result` data frame with columns `cristin_id`,
#'   `name_nb`, `name_en`, and `acronym`.
#'   The total number of matches and the URL of the next page are
#'   attached as the `total_hits` and `next_results` attributes.
#' @export
#' @examplesIf requireNamespace("vcr", quietly = TRUE)
#' \dontshow{vcr::insert_example_cassette("nva-organizations", package = "nva")}
#' nva_organizations(query = "Oslo")
#' \dontshow{vcr::eject_cassette()}
nva_organizations <- function(query, depth = c("top", "full"), ...) {
  depth <- match.arg(depth)
  params <- compact(c(list(query = query, depth = depth), list(...)))
  res <- nva_req() |>
    httr2::req_url_path_append("cristin", "organization") |>
    httr2::req_url_query(!!!params) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
  df <- organizations_to_df(res$hits)
  new_nva_search_result(df, res$size, res$nextResults)
}

#' List persons affiliated with an organization
#'
#' @inheritParams nva_organization
#' @param ... Additional query parameters (e.g., `page`, `results`).
#' @return An `nva_search_result` data frame with columns `cristin_id`,
#'   `first_name`, `last_name`, and `verified`.
#'   The total number of matches and the URL of the next page are
#'   attached as the `total_hits` and `next_results` attributes.
#' @export
#' @examplesIf requireNamespace("vcr", quietly = TRUE)
#' \dontshow{
#'   vcr::insert_example_cassette("nva-organization-persons", package = "nva")
#' }
#' nva_organization_persons("185.90.0.0", results = 2)
#' \dontshow{vcr::eject_cassette()}
nva_organization_persons <- function(id, ...) {
  params <- list(...)
  res <- nva_req() |>
    httr2::req_url_path_append(
      "cristin",
      "organization",
      path_segment(id),
      "persons"
    ) |>
    httr2::req_url_query(!!!params) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
  df <- persons_to_df(res$hits)
  new_nva_search_result(df, res$size, res$nextResults)
}

#' List projects coordinated by an organization
#'
#' @inheritParams nva_organization
#' @param ... Additional query parameters (e.g., `page`, `results`).
#' @inherit nva_projects return
#' @seealso [nva_projects()] to search all projects.
#' @export
#' @examplesIf requireNamespace("vcr", quietly = TRUE)
#' \dontshow{
#'   vcr::insert_example_cassette("nva-organization-projects", package = "nva")
#' }
#' nva_organization_projects("185.90.0.0", results = 5)
#' \dontshow{vcr::eject_cassette()}
nva_organization_projects <- function(id, ...) {
  params <- list(...)
  res <- nva_req() |>
    httr2::req_url_path_append(
      "cristin",
      "organization",
      path_segment(id),
      "projects"
    ) |>
    httr2::req_url_query(!!!params) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
  new_nva_search_result(projects_to_df(res$hits), res$size, res$nextResults)
}

#' @noRd
new_nva_organization <- function(x) {
  structure(x, class = c("nva_organization", "list"))
}

#' @export
print.nva_organization <- function(x, ...) {
  name <- x$labels$en %||% x$labels$nb %||% "Unknown"
  cli::cli_h1("{name}")
  if (!is.null(x$acronym)) {
    cli::cli_text("Acronym: {x$acronym}")
  }
  cid <- id_from_url(x$id)
  cli::cli_text("Cristin ID: {cid}")
  if (!is.null(x$country)) {
    cli::cli_text("Country: {x$country}")
  }
  n_parts <- length(x$hasPart)
  if (n_parts > 0) {
    cli::cli_text("{n_parts} sub-unit{?s}")
  }
  invisible(x)
}

#' @noRd
organizations_to_df <- function(hits) {
  ret <- data.frame(
    cristin_id = vapply(hits, function(h) id_from_url(h$id), character(1)),
    name_nb = vapply(
      hits,
      function(h) h$labels$nb %||% NA_character_,
      character(1)
    ),
    name_en = vapply(
      hits,
      function(h) h$labels$en %||% NA_character_,
      character(1)
    ),
    acronym = vapply(
      hits,
      function(h) h$acronym %||% NA_character_,
      character(1)
    ),
    stringsAsFactors = FALSE
  )
  ret
}
