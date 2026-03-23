library(vcr)

vcr_dir <- vcr::vcr_test_path("fixtures")

if (!nva_has_auth()) {
  if (dir.exists(vcr_dir)) {
    withr::local_envvar(
      NVA_CLIENT_ID = "mock-client-id",
      NVA_CLIENT_SECRET = "mock-client-secret"
    )
  }
}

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

