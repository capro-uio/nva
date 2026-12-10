#' Get a research project by Cristin identifier
#'
#' Retrieves a single project record from NVA.
#'
#' @param id Character. The Cristin project identifier.
#' @return An `nva_project` object (S3-classed list).
#' @seealso [nva_projects()] to search for projects.
#' @export
#' @examplesIf requireNamespace("vcr", quietly = TRUE)
#' \dontshow{vcr::insert_example_cassette("nva-project", package = "nva")}
#' nva_project("113")
#' \dontshow{vcr::eject_cassette()}
nva_project <- function(id) {
  res <- nva_req() |>
    httr2::req_url_path_append("cristin", "project", path_segment(id)) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
  new_nva_project(res)
}

#' Search research projects
#'
#' Searches the Cristin project register through NVA.
#'
#' @param query Character. Free text search, matched against project titles.
#' @param participant Character. Cristin person identifier of a participant.
#' @param status Character. One of `"NOTSTARTED"`, `"ACTIVE"` or
#'   `"CONCLUDED"`.
#' @param ... Additional query parameters passed to the API (for example
#'   `institution`, `keyword`, `funding`, `project_manager`, `page`,
#'   `results`). Passing one the API does not recognise makes it reply with
#'   the full list of those it accepts.
#' @return An `nva_search_result` data frame with columns `cristin_id`
#'   (character), `title` (character), `status` (character), `start_date`
#'   (character), `end_date` (character) and `coordinating_institution`
#'   (character).
#'   The total number of matches and the URL of the next page are
#'   attached as the `total_hits` and `next_results` attributes.
#' @seealso [nva_project()] to retrieve one project,
#'   [nva_organization_projects()] for an organization's projects.
#' @export
#' @examplesIf requireNamespace("vcr", quietly = TRUE)
#' \dontshow{vcr::insert_example_cassette("nva-projects", package = "nva")}
#' nva_projects(query = "brain", results = 5)
#' \dontshow{vcr::eject_cassette()}
nva_projects <- function(
  query = NULL,
  participant = NULL,
  status = NULL,
  ...
) {
  params <- compact(c(
    list(query = query, participant = participant, status = status),
    list(...)
  ))
  res <- nva_req() |>
    httr2::req_url_path_append("cristin", "project") |>
    httr2::req_url_query(!!!params) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
  new_nva_search_result(projects_to_df(res$hits), res$size, res$nextResults)
}

#' @noRd
new_nva_project <- function(x) {
  structure(x, class = c("nva_project", "list"))
}

#' @export
print.nva_project <- function(x, ...) {
  cli::cli_h1("{project_title(x$title)}")
  cli::cli_text(
    "Cristin ID: {extract_typed_value(x$identifiers, 'CristinIdentifier')}"
  )
  if (!is.null(x$status)) {
    cli::cli_text("Status: {x$status}")
  }
  period <- paste(
    substr(as_scalar_chr(x$startDate), 1, 10),
    substr(as_scalar_chr(x$endDate), 1, 10),
    sep = " to "
  )
  if (!grepl("^NA", period)) {
    cli::cli_text("Period: {period}")
  }
  institution <- x$coordinatingInstitution$labels
  if (!is.null(institution)) {
    cli::cli_text("Coordinated by: {institution$en %||% institution$nb}")
  }
  n <- length(x$contributors)
  if (n > 0) {
    cli::cli_text("{n} participant{?s}")
  }
  invisible(x)
}

#' Pick a project title
#'
#' Cristin returns a title either as a plain string or as an object keyed by
#' language, depending on the record.
#'
#' @noRd
project_title <- function(title) {
  if (is.null(title)) {
    return(NA_character_)
  }
  if (is.character(title) && length(title) == 1) {
    return(title)
  }
  as_scalar_chr(title$en %||% title$nb %||% title[[1]])
}

#' @noRd
projects_to_df <- function(hits) {
  ret <- data.frame(
    cristin_id = vapply(
      hits,
      function(hit) extract_typed_value(hit$identifiers, "CristinIdentifier"),
      character(1)
    ),
    title = vapply(hits, function(hit) project_title(hit$title), character(1)),
    status = vapply(
      hits,
      function(hit) as_scalar_chr(hit$status),
      character(1)
    ),
    start_date = vapply(
      hits,
      function(hit) substr(as_scalar_chr(hit$startDate), 1, 10),
      character(1)
    ),
    end_date = vapply(
      hits,
      function(hit) substr(as_scalar_chr(hit$endDate), 1, 10),
      character(1)
    ),
    coordinating_institution = vapply(
      hits,
      function(hit) {
        labels <- hit$coordinatingInstitution$labels
        as_scalar_chr(labels$en %||% labels$nb)
      },
      character(1)
    ),
    stringsAsFactors = FALSE
  )
  class(ret) <- c("tbl_df", "tbl", "data.frame")
  ret
}
