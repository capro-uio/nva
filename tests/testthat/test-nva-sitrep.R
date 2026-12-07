describe("nva_sitrep", {
  it("runs without error when authenticated", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("sitrep-authenticated", {
      expect_no_error(suppressMessages(nva_sitrep()))
    })
  })

  it("runs without error when unauthenticated", {
    withr::local_envvar(
      NVA_CLIENT_ID = "",
      NVA_CLIENT_SECRET = "",
      NVA_API_ENV = "test"
    )
    vcr::use_cassette("sitrep-unauthenticated", {
      expect_no_error(suppressMessages(nva_sitrep()))
    })
  })
})

describe("sitrep_check_auth", {
  it("reports missing credentials", {
    withr::local_envvar(
      NVA_CLIENT_ID = "",
      NVA_CLIENT_SECRET = ""
    )
    msgs <- capture_messages(sitrep_check_auth())
    expect_match(paste(msgs, collapse = "\n"), "not set", all = FALSE)
  })

  it("reports present credentials", {
    withr::local_envvar(
      NVA_CLIENT_ID = "test-id",
      NVA_CLIENT_SECRET = "test-secret"
    )
    msgs <- capture_messages(sitrep_check_auth())
    expect_match(paste(msgs, collapse = "\n"), "NVA_CLIENT_ID")
  })

  it("warns about partial credentials", {
    withr::local_envvar(
      NVA_CLIENT_ID = "test-id",
      NVA_CLIENT_SECRET = ""
    )
    msgs <- capture_messages(sitrep_check_auth())
    expect_match(paste(msgs, collapse = "\n"), "not set", all = FALSE)
  })
})

describe("sitrep_check_connectivity", {
  it("reports successful connectivity", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("sitrep-connectivity-ok", {
      msgs <- capture_messages(sitrep_check_connectivity())
      expect_match(paste(msgs, collapse = "\n"), "reachable")
    })
  })

  it("separates a reachable API from an unparseable response", {
    # The API always answers with JSON, so there is nothing to record here: a
    # proxy sign-in page or a truncated body is simulated instead.
    withr::local_envvar(NVA_API_ENV = "test")
    local_mocked_bindings(
      resp_body_json = function(...) stop("not json"),
      .package = "httr2"
    )
    vcr::use_cassette("sitrep-connectivity-ok", {
      msgs <- paste(
        capture_messages(sitrep_check_connectivity()),
        collapse = "\n"
      )
    })
    expect_match(msgs, "reachable")
    expect_match(msgs, "not valid JSON")
  })

  it("reports failure when API is unreachable", {
    withr::local_envvar(
      NVA_API_ENV = "test",
      NVA_CLIENT_ID = "",
      NVA_CLIENT_SECRET = ""
    )
    local_mocked_bindings(
      nva_req = function() {
        httr2::request("https://localhost:1") |>
          httr2::req_headers(Accept = "application/json") |>
          httr2::req_error(body = nva_error_body) |>
          httr2::req_options(timeout = 1)
      }
    )
    msgs <- capture_messages(sitrep_check_connectivity())
    expect_match(paste(msgs, collapse = "\n"), "Cannot reach API")
  })
})
