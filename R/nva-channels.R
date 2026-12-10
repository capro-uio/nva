#' Look up a publication channel
#'
#' Retrieve information about a journal, series, or publisher
#' from the NVA publication channels registry.
#'
#' @param type Character. Channel type: one of `"serial-publication"`
#'   (journals and series), `"journal"`, `"series"` or `"publisher"`.
#' @param id Character. The channel UUID.
#' @param year Character or integer. The reporting year.
#' @return A list with channel data (name, scientificValue, ISSN, etc.).
#' @seealso [nva_channels()] to find a channel's identifier by name.
#' @export
#' @examplesIf requireNamespace("vcr", quietly = TRUE)
#' \dontshow{vcr::insert_example_cassette("nva-channel", package = "nva")}
#' nva_channel(
#'   "serial-publication",
#'   "D5C4192C-D093-40B6-8B49-4A0668707D6B",
#'   2025
#' )
#' \dontshow{vcr::eject_cassette()}
nva_channel <- function(
  type = c("serial-publication", "journal", "series", "publisher"),
  id,
  year
) {
  type <- match.arg(type)
  nva_req() |>
    httr2::req_url_path_append(
      "publication-channels-v2",
      type,
      path_segment(id),
      year
    ) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
}

#' Search publication channels
#'
#' Finds journals, series and publishers in the NVA publication channels
#' registry. [nva_channel()] needs a channel identifier, and this is how you
#' find one.
#'
#' @param query Character. Search term, matched against the channel name.
#'   Required.
#' @param type Character. Channel type to search: one of
#'   `"serial-publication"` (journals and series), `"journal"`, `"series"`
#'   or `"publisher"`.
#' @param year Character or integer. Restrict to a reporting year. The
#'   scientific level of a channel can change from year to year.
#' @param ... Additional query parameters passed to the API. This endpoint
#'   pages with `size` and `offset` rather than `results` and `from`.
#' @return An `nva_search_result` data frame with columns `identifier`
#'   (character), `name` (character), `type` (character), `scientific_value`
#'   (character), `print_issn` (character), `online_issn` (character) and
#'   `year` (character). Series and publishers have no ISSNs, so those
#'   columns are `NA` for them.
#'   The total number of matches and the URL of the next page are
#'   attached as the `total_hits` and `next_results` attributes.
#' @seealso [nva_channel()] to retrieve one channel once you have its
#'   identifier.
#' @export
#' @examplesIf requireNamespace("vcr", quietly = TRUE)
#' \dontshow{vcr::insert_example_cassette("nva-channels", package = "nva")}
#' nva_channels("Nature", year = 2025)
#' \dontshow{vcr::eject_cassette()}
nva_channels <- function(
  query,
  type = c("serial-publication", "journal", "series", "publisher"),
  year = NULL,
  ...
) {
  type <- match.arg(type)
  params <- compact(c(list(query = query, year = year), list(...)))
  res <- nva_req() |>
    httr2::req_url_path_append("publication-channels-v2", type) |>
    httr2::req_url_query(!!!params) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
  new_nva_search_result(
    channels_to_df(res$hits),
    res$totalHits,
    res$nextResults
  )
}

#' @noRd
channels_to_df <- function(hits) {
  field <- function(name) {
    vapply(hits, function(hit) as_scalar_chr(hit[[name]]), character(1))
  }
  ret <- data.frame(
    identifier = field("identifier"),
    name = field("name"),
    type = field("type"),
    scientific_value = field("scientificValue"),
    print_issn = field("printIssn"),
    online_issn = field("onlineIssn"),
    year = field("year"),
    stringsAsFactors = FALSE
  )
  class(ret) <- c("tbl_df", "tbl", "data.frame")
  ret
}
