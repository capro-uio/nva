library(vcr)

vcr_dir <- vcr::vcr_test_path("fixtures")

invisible(
  vcr::vcr_configure(
    dir = vcr_dir,
    filter_request_headers = list(Authorization = "Bearer mock-token"),
    filter_sensitive_data = list(
      "<<<NVA_CLIENT_ID>>>" = Sys.getenv("NVA_CLIENT_ID"),
      "<<<NVA_CLIENT_SECRET>>>" = Sys.getenv("NVA_CLIENT_SECRET")
    )
  )
)


org_url <- function(id) {
  paste0("https://api.nva.unit.no/cristin/organization/", id)
}
