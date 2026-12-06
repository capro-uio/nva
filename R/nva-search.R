#' Search NVA publications
#'
#' Search publications in the NVA database. Common filters are
#' provided as named arguments, but any valid API query parameter
#' can be passed via `...`.
#'
#' @param query Character. Free text search query.
#' @param title Character. Search in publication titles.
#' @param contributor Character. Search by contributor name.
#' @param category Character. Publication category filter.
#' @param doi Character. Filter by DOI.
#' @param orcid Character. Filter by ORCID identifier.
#' @param institution Character. Filter by institution identifier.
#' @param results Integer. Number of results per page. Default 10.
#' @param from Integer. Result offset for pagination. Default 0.
#' @param ... Additional query parameters passed directly to the API
#'   (e.g., `funding`, `isbn`, `issn`, `journal`, `publisher`,
#'   `series`, `project_code`, `published_since`, `published_before`,
#'   `sort`, `sortOrder`, `aggregation`).
#' @return An `nva_search_result` data frame with columns `identifier`
#'   (character), `title` (character), `year` (integer),
#'   `type` (character), and `status` (character).
#'   The total number of matches and the URL of the next page are
#'   attached as the `total_hits` and `next_results` attributes.
#' @export
#' @examplesIf requireNamespace("vcr", quietly = TRUE)
#' \dontshow{vcr::insert_example_cassette("nva-search", package = "nva")}
#' nva_search(query = "neuroscience", results = 2)
#' \dontshow{vcr::eject_cassette()}
nva_search <- function(
  query = NULL,
  title = NULL,
  contributor = NULL,
  category = NULL,
  doi = NULL,
  orcid = NULL,
  institution = NULL,
  results = 10,
  from = 0,
  ...
) {
  params <- compact(c(
    list(
      query = query,
      title = title,
      contributor = contributor,
      category = category,
      doi = doi,
      orcid = orcid,
      institution = institution,
      results = results,
      from = from
    ),
    list(...)
  ))
  res <- nva_req() |>
    httr2::req_url_path_append("search", "resources") |>
    httr2::req_url_query(!!!params) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
  df <- publications_to_df(res$hits)
  new_nva_search_result(df, res$totalHits, res$nextResults)
}

#' Search customer resources
#'
#' Search resources scoped to the authenticated customer.
#'
#' @note Requires a customer/write-scoped API token.
#' Standard external credentials (web client) are not sufficient.
#'
#' @inheritParams nva_search
#' @return An `nva_search_result` data frame with columns `identifier`
#'   (character), `title` (character), `year` (integer),
#'   `type` (character), and `status` (character).
#'   The total number of matches and the URL of the next page are
#'   attached as the `total_hits` and `next_results` attributes.
#' @export
#' @examples
#' \dontrun{
#' nva_search_customer(query = "neuroscience")
#' }
nva_search_customer <- function(query = NULL, results = 10, from = 0, ...) {
  params <- compact(c(
    list(query = query, results = results, from = from),
    list(...)
  ))
  res <- nva_req() |>
    httr2::req_url_path_append("search", "customer", "resources") |>
    httr2::req_url_query(!!!params) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
  df <- publications_to_df(res$hits)
  new_nva_search_result(df, res$totalHits, res$nextResults)
}

#' Search tickets
#'
#' Search publishing tickets (publishing requests, DOI requests, etc.)
#' scoped to the authenticated customer.
#'
#' @note Requires a customer/write-scoped API token.
#' Standard external credentials (web client) are not sufficient.
#'
#' @param ... Query parameters passed to the API (e.g., `type`,
#'   `status`, `assignee`, `owner`, `publication_id`,
#'   `organization_id`, `results`, `from`).
#' @return A list with search results.
#' @export
#' @examples
#' \dontrun{
#' nva_search_tickets(type = "PublishingRequest", status = "Pending")
#' }
nva_search_tickets <- function(...) {
  params <- list(...)
  nva_req() |>
    httr2::req_url_path_append("search", "customer", "tickets") |>
    httr2::req_url_query(!!!params) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
}

#' Search import candidates
#'
#' Search import candidates from external sources (Scopus, Cristin).
#'
#' @note Requires a customer/write-scoped API token.
#' Standard external credentials (web client) are not sufficient.
#'
#' @param ... Query parameters passed to the API (e.g., `query`,
#'   `doi`, `category`, `contributor`, `import_status`,
#'   `top_level_organization`, `results`, `from`).
#' @return A list with search results.
#' @export
#' @examples
#' \dontrun{
#' nva_search_import_candidates(query = "climate", results = 5)
#' }
nva_search_import_candidates <- function(...) {
  params <- list(...)
  nva_req() |>
    httr2::req_url_path_append("search", "import-candidates2") |>
    httr2::req_url_query(!!!params) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
}

#' @noRd
new_nva_search_result <- function(df, total_hits, next_results = NULL) {
  structure(
    df,
    total_hits = total_hits,
    next_results = next_results,
    class = c("nva_search_result", "data.frame")
  )
}

#' @export
print.nva_search_result <- function(x, ...) {
  total <- attr(x, "total_hits")
  if (!is.null(total)) {
    cat(
      cli::format_inline("{total} total hit{?s}, showing {nrow(x)}"),
      "\n",
      sep = ""
    )
  }
  if (tibble_loaded()) {
    print(tibble::as_tibble(x), ...)
  } else {
    NextMethod()
  }
  invisible(x)
}
