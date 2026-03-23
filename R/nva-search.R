#' Search NVA publications
#'
#' Search publications in the NVA database with various filters.
#'
#' @param query Character. Free text search query.
#' @param title Character. Search in publication titles.
#' @param contributor Character. Search by contributor name.
#' @param category Character. Publication category filter.
#' @param doi Character. Filter by DOI.
#' @param orcid Character. Filter by ORCID identifier.
#' @param institution Character. Filter by institution identifier.
#' @param funding Character. Filter by funding source.
#' @param published_since Character. Filter publications after this year (YYYY).
#' @param results Integer. Number of results per page. Default 10.
#' @param from Integer. Result offset for pagination. Default 0.
#' @return A list with search results including `hits` and `totalHits`.
#' @export
nva_search <- function(query = NULL,
                       title = NULL,
                       contributor = NULL,
                       category = NULL,
                       doi = NULL,
                       orcid = NULL,
                       institution = NULL,
                       funding = NULL,
                       published_since = NULL,
                       results = 10,
                       from = 0) {
  params <- compact(list(
    query = query,
    title = title,
    contributor = contributor,
    category = category,
    doi = doi,
    orcid = orcid,
    institution = institution,
    funding = funding,
    published_since = published_since,
    results = results,
    from = from
  ))
  resp <- nva_req() |>
    httr2::req_url_path_append("search", "resources") |>
    httr2::req_url_query(!!!params) |>
    httr2::req_perform()
  httr2::resp_body_json(resp)
}
