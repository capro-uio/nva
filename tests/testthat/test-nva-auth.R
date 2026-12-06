describe("nva_has_auth", {
  it("returns FALSE when credentials are missing", {
    withr::local_envvar(
      NVA_CLIENT_ID = "",
      NVA_CLIENT_SECRET = ""
    )
    expect_false(nva_has_auth())
  })

  it("returns TRUE when both credentials are set", {
    withr::local_envvar(
      NVA_CLIENT_ID = "test-id",
      NVA_CLIENT_SECRET = "test-secret"
    )
    expect_true(nva_has_auth())
  })

  it("returns FALSE when only one credential is set", {
    withr::local_envvar(
      NVA_CLIENT_ID = "test-id",
      NVA_CLIENT_SECRET = ""
    )
    expect_false(nva_has_auth())
  })
})

describe("nva_auth_file", {
  it("errors when file does not exist", {
    expect_error(nva_auth_file("nonexistent.json"), "not found")
  })

  it("errors when file is missing required fields", {
    tmp <- withr::local_tempfile(fileext = ".json")
    writeLines('{"clientId": "x"}', tmp)
    expect_error(nva_auth_file(tmp), "missing fields")
  })

  it("sets env vars from a valid credentials file", {
    tmp <- withr::local_tempfile(fileext = ".json")
    test_url <- paste0(
      "https://nva-test-ext.auth.eu-west-1",
      ".amazoncognito.com/oauth2/token"
    )
    writeLines(
      jsonlite::toJSON(
        list(
          clientId = "my-id",
          clientSecret = "my-secret",
          tokenUrl = test_url
        ),
        auto_unbox = TRUE
      ),
      tmp
    )

    withr::local_envvar(
      NVA_CLIENT_ID = NA,
      NVA_CLIENT_SECRET = NA,
      NVA_API_ENV = NA,
      NVA_TOKEN_URL = NA
    )
    expect_message(nva_auth_file(tmp), "Loaded NVA credentials")
    expect_identical(Sys.getenv("NVA_CLIENT_ID"), "my-id")
    expect_identical(Sys.getenv("NVA_CLIENT_SECRET"), "my-secret")
    expect_identical(Sys.getenv("NVA_API_ENV"), "test")
  })

  it("detects production environment from tokenUrl", {
    tmp <- withr::local_tempfile(fileext = ".json")
    prod_url <- paste0(
      "https://nva-prod-ext.auth.eu-west-1",
      ".amazoncognito.com/oauth2/token"
    )
    writeLines(
      jsonlite::toJSON(
        list(
          clientId = "id",
          clientSecret = "secret",
          tokenUrl = prod_url
        ),
        auto_unbox = TRUE
      ),
      tmp
    )

    withr::local_envvar(
      NVA_CLIENT_ID = NA,
      NVA_CLIENT_SECRET = NA,
      NVA_API_ENV = NA,
      NVA_TOKEN_URL = NA
    )
    expect_message(nva_auth_file(tmp), "Loaded NVA credentials")
    expect_identical(Sys.getenv("NVA_API_ENV"), "production")
  })
})

describe("nva_token_url", {
  it("returns test URL for test environment", {
    withr::local_envvar(NVA_API_ENV = "test", NVA_TOKEN_URL = NA)
    expect_match(nva_token_url(), "nva-test-ext")
  })

  it("returns production URL for production environment", {
    withr::local_envvar(NVA_API_ENV = "production", NVA_TOKEN_URL = NA)
    expect_match(nva_token_url(), "nva-prod-ext")
  })

  it("prefers NVA_TOKEN_URL when set", {
    withr::local_envvar(
      NVA_API_ENV = "test",
      NVA_TOKEN_URL = "https://example.com/oauth2/token"
    )
    expect_identical(nva_token_url(), "https://example.com/oauth2/token")
  })
})

describe("nva_client", {
  it("creates an OAuth client from env vars", {
    withr::local_envvar(
      NVA_CLIENT_ID = "test-id",
      NVA_CLIENT_SECRET = "test-secret",
      NVA_API_ENV = "test"
    )
    client <- nva_client()
    expect_s3_class(client, "httr2_oauth_client")
    expect_identical(client$name, "nva")
    expect_identical(client$id, "test-id")
  })
})

describe("nva_req_auth", {
  it("returns the request unchanged when credentials are empty", {
    withr::local_envvar(NVA_CLIENT_ID = "", NVA_CLIENT_SECRET = "")
    req <- httr2::request("https://example.com")
    expect_identical(nva_req_auth(req), req)
  })

  it("returns the request unchanged when credentials are unset", {
    withr::local_envvar(NVA_CLIENT_ID = NA, NVA_CLIENT_SECRET = NA)
    req <- httr2::request("https://example.com")
    expect_identical(nva_req_auth(req), req)
  })

  it("attaches a client-credentials flow built from the environment", {
    withr::local_envvar(
      NVA_CLIENT_ID = "test-id",
      NVA_CLIENT_SECRET = "test-secret",
      NVA_TOKEN_URL = "https://example.com/oauth2/token"
    )
    req <- nva_req_auth(httr2::request("https://example.com"))
    auth <- req$policies$auth_sign$params
    expect_identical(auth$flow, "oauth_flow_client_credentials")
    expect_identical(auth$flow_params$client$id, "test-id")
    expect_identical(
      auth$flow_params$client$token_url,
      "https://example.com/oauth2/token"
    )
  })
})

describe("check_token_url_instance", {
  it("aborts when the token endpoint is for the other instance", {
    withr::local_envvar(
      NVA_API_ENV = "production",
      NVA_TOKEN_URL = paste0(
        "https://nva-test-ext.auth.eu-west-1.amazoncognito.com/oauth2/token"
      )
    )
    expect_error(nva_token_url(), "targets")
  })

  it("accepts a matching instance", {
    url <- "https://nva-test-ext.auth.eu-west-1.amazoncognito.com/oauth2/token"
    withr::local_envvar(NVA_API_ENV = "test", NVA_TOKEN_URL = url)
    expect_identical(nva_token_url(), url)
  })

  it("aborts when a production endpoint is paired with the test API", {
    withr::local_envvar(
      NVA_API_ENV = "test",
      NVA_TOKEN_URL = paste0(
        "https://nva-prod-ext.auth.eu-west-1.amazoncognito.com/oauth2/token"
      )
    )
    expect_error(nva_token_url(), "targets")
  })

  it("leaves a custom token endpoint alone", {
    withr::local_envvar(
      NVA_API_ENV = "production",
      NVA_TOKEN_URL = "https://example.com/oauth2/token"
    )
    expect_identical(nva_token_url(), "https://example.com/oauth2/token")
  })
})
