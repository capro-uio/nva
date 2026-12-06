#' Look up a publication channel
#'
#' Retrieve information about a journal, series, or publisher
#' from the NVA publication channels registry.
#'
#' @param type Character. Channel type: one of `"serial-publication"`
#'   (journals and series) or `"publisher"`.
#' @param id Character. The channel UUID.
#' @param year Character or integer. The reporting year.
#' @return A list with channel data (name, scientificValue, ISSN, etc.).
#' @export
#' @examplesIf requireNamespace("vcr", quietly = TRUE)
#' \dontshow{vcr::insert_example_cassette("nva-channel", package = "nva")}
#' nva_channel(
#'   "serial-publication",
#'   "D5C4192C-D093-40B6-8B49-4A0668707D6B",
#'   2025
#' )
#' \dontshow{vcr::eject_cassette()}
nva_channel <- function(type = c("serial-publication", "publisher"), id, year) {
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
