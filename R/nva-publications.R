#' Get a publication by identifier
#'
#' Retrieves a single publication from NVA by its identifier.
#'
#' @param id Character. The publication identifier.
#' @return A list with the publication data.
#' @export
nva_publication <- function(id) {
  resp <- nva_req() |>
    httr2::req_url_path_append("publication", id) |>
    httr2::req_perform()
  httr2::resp_body_json(resp)
}
