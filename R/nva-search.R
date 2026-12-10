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
#'   `sort`, `sortOrder`). Pass `aggregation = "all"` to have the result
#'   carry facet counts, and read them with [nva_facets()].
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
  search_publications(c("search", "resources"), params)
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
  search_publications(c("search", "customer", "resources"), params)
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

#' Export search results as a table
#'
#' The API can return a search as a CSV table rather than JSON. It carries a
#' flattened contributor list, which the data frame from [nva_search()] does
#' not, at the cost of fewer other fields.
#'
#' The whole result set is exported at once, up to 1000 records: this endpoint
#' ignores paging parameters, so there is no `results` or `from` here. Narrow
#' the search itself if you need fewer, and use [nva_search()] with
#' `next_results` if you need more than 1000.
#'
#' @param query Character. Free text search query.
#' @param ... Additional query parameters passed to the API, as for
#'   [nva_search()].
#' @return An `nva_search_result` data frame with columns `url`, `title`,
#'   `publicationDate`, `type` and `contributors`, as named by the API.
#' @seealso [nva_search()] for the JSON search.
#' @export
#' @examplesIf requireNamespace("vcr", quietly = TRUE)
#' \dontshow{vcr::insert_example_cassette("nva-search-export", package = "nva")}
#' nva_search_export(query = "hippocampus")
#' \dontshow{vcr::eject_cassette()}
nva_search_export <- function(query = NULL, ...) {
  params <- compact(c(list(query = query), list(...)))
  csv <- nva_req() |>
    httr2::req_url_path_append("search", "resources", "export") |>
    httr2::req_url_query(!!!params) |>
    httr2::req_perform() |>
    httr2::resp_body_string()
  # the API sends a UTF-8 byte order mark, which would otherwise end up in
  # the first column name
  csv <- sub("^\ufeff", "", csv)
  new_nva_search_result(
    utils::read.csv2(text = csv, stringsAsFactors = FALSE),
    total_hits = NULL
  )
}

#' Perform a publication search and shape the response
#'
#' [nva_search()] and [nva_search_customer()] differ only in the path they
#' query, so the request and the parsing live here.
#'
#' @param segments Character vector of URL path segments.
#' @param params Named list of query parameters.
#' @return An `nva_search_result` data frame.
#' @noRd
search_publications <- function(segments, params) {
  req <- do.call(
    httr2::req_url_path_append,
    c(list(nva_req()), as.list(segments))
  )
  res <- req |>
    httr2::req_url_query(!!!params) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
  new_nva_search_result(
    publications_to_df(res$hits),
    res$totalHits,
    res$nextResults,
    res$aggregations
  )
}

#' @noRd
new_nva_search_result <- function(
  df,
  total_hits,
  next_results = NULL,
  aggregations = NULL
) {
  structure(
    df,
    total_hits = total_hits,
    next_results = next_results,
    aggregations = aggregations,
    class = c("nva_search_result", "data.frame")
  )
}

#' Facet counts from a publication search
#'
#' A publication search can count its matches by type, contributor,
#' institution, funding source and other facets, without downloading the
#' records. Ask for the counts with `aggregation = "all"` in [nva_search()],
#' then read them here.
#'
#' The counts cover the whole result set, not just the rows returned, so
#' `results = 1` is enough. They are stored on the search result as an
#' attribute, which selecting columns or using dplyr verbs such as
#' `dplyr::mutate()` drops, so call this on the search result directly.
#'
#' @param x An `nva_search_result` from [nva_search()] or
#'   [nva_search_customer()].
#' @param facet Character. Names of the facets to return, such as `"type"`,
#'   `"contributor"`, `"topLevelOrganization"` or `"fundingSource"`. Default
#'   `NULL` returns every facet the API sent.
#' @return A data frame with one row per facet value and columns `facet`
#'   (character), `key` (character, the value the API filters on), `label`
#'   (character, English where available, else Norwegian, else the key) and
#'   `n` (integer, the number of matching records), in the order the API sent
#'   them.
#' @export
#' @examplesIf requireNamespace("vcr", quietly = TRUE)
#' \dontshow{vcr::insert_example_cassette("nva-facets", package = "nva")}
#' hits <- nva_search(query = "hippocampus", results = 1, aggregation = "all")
#' nva_facets(hits, "type")
#' \dontshow{vcr::eject_cassette()}
nva_facets <- function(x, facet = NULL) {
  aggregations <- attr(x, "aggregations", exact = TRUE)
  if (!inherits(x, "nva_search_result") || !is.list(aggregations)) {
    cli::cli_abort(c(
      "{.arg x} carries no facet counts.",
      "i" = "Search with {.code aggregation = \"all\"} and pass the result
             to {.fn nva_facets} before modifying it."
    ))
  }
  facet <- facet %||% as.character(names(aggregations))
  unknown <- setdiff(facet, names(aggregations))
  if (length(unknown) > 0) {
    cli::cli_abort(c(
      "Unknown facet{?s}: {.val {unknown}}.",
      "i" = "Available: {.val {names(aggregations)}}."
    ))
  }
  bucket_lists <- lapply(aggregations[facet], valid_buckets)
  buckets <- unlist(unname(bucket_lists), recursive = FALSE)
  data.frame(
    facet = rep(facet, lengths(bucket_lists)),
    key = vapply(buckets, function(b) as_scalar_chr(b$key), character(1)),
    label = vapply(buckets, bucket_label, character(1)),
    n = vapply(
      buckets,
      function(b) as.integer(as_scalar_chr(b$count)),
      integer(1)
    ),
    stringsAsFactors = FALSE
  )
}

#' A facet is an array of bucket objects; anything else carries no counts
#' @noRd
valid_buckets <- function(facet) {
  if (!is.list(facet) || !is.null(names(facet))) {
    return(list())
  }
  Filter(is.list, facet)
}

#' @noRd
bucket_label <- function(bucket) {
  labels <- if (is.list(bucket$labels)) bucket$labels else list()
  as_scalar_chr(labels$en %||% labels$nb %||% bucket$key)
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
