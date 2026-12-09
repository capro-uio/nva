#' List institutions registered in NVA
#'
#' Returns the institutions ("customers") that use NVA. The Cristin
#' identifier in the result is what [nva_search()]'s `institution` filter and
#' the organization functions expect, so this is one way to find it.
#'
#' @return An `nva_search_result` data frame with columns `identifier`
#'   (character, the NVA customer UUID), `cristin_id` (character),
#'   `display_name` (character), `sector` (character), `active` (logical) and
#'   `nvi_institution` (logical).
#' @seealso [nva_organizations()] to search the organization register.
#' @export
#' @examplesIf requireNamespace("vcr", quietly = TRUE)
#' \dontshow{vcr::insert_example_cassette("nva-customers", package = "nva")}
#' nva_customers()
#' \dontshow{vcr::eject_cassette()}
nva_customers <- function() {
  res <- nva_req() |>
    httr2::req_url_path_append("customer") |>
    httr2::req_perform() |>
    httr2::resp_body_json()
  new_nva_search_result(
    customers_to_df(res$customers),
    length(res$customers)
  )
}

#' @noRd
customers_to_df <- function(customers) {
  ret <- data.frame(
    identifier = vapply(
      customers,
      function(customer) id_from_url(customer$id),
      character(1)
    ),
    cristin_id = vapply(
      customers,
      function(customer) id_from_url(customer$cristinId),
      character(1)
    ),
    display_name = vapply(
      customers,
      function(customer) as_scalar_chr(customer$displayName),
      character(1)
    ),
    sector = vapply(
      customers,
      function(customer) as_scalar_chr(customer$sector),
      character(1)
    ),
    active = vapply(
      customers,
      function(customer) isTRUE(customer$active),
      logical(1)
    ),
    nvi_institution = vapply(
      customers,
      function(customer) isTRUE(customer$nviInstitution),
      logical(1)
    ),
    stringsAsFactors = FALSE
  )
  class(ret) <- c("tbl_df", "tbl", "data.frame")
  ret
}
