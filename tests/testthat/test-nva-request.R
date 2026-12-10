describe("nva_base_url", {
  it("returns production URL by default", {
    withr::local_envvar(NVA_API_ENV = NA)
    expect_identical(nva_base_url(), "https://api.nva.unit.no")
  })

  it("returns test URL when NVA_API_ENV is test", {
    withr::local_envvar(NVA_API_ENV = "test")
    expect_identical(nva_base_url(), "https://api.test.nva.aws.unit.no")
  })
})

describe("nva_req_write", {
  it("retries rate limiting but not a 503 that may have been applied", {
    is_transient <- nva_req_write()$policies$retry_is_transient
    expect_true(is_transient(httr2::response(429)))
    expect_false(is_transient(httr2::response(503)))
  })

  it("keeps the rest of the base request", {
    withr::local_envvar(NVA_API_ENV = "test")
    expect_identical(nva_req_write()$url, "https://api.test.nva.aws.unit.no")
    expect_match(nva_req_write()$options$useragent, "^nva/")
  })
})

describe("nva_env", {
  it("defaults to production", {
    withr::local_envvar(NVA_API_ENV = NA)
    expect_identical(nva_env(), "production")
  })

  it("is case insensitive", {
    withr::local_envvar(NVA_API_ENV = "TEST")
    expect_identical(nva_env(), "test")
  })

  it("tolerates surrounding whitespace", {
    withr::local_envvar(NVA_API_ENV = " test ")
    expect_identical(nva_env(), "test")
  })

  it("aborts on an unrecognised value rather than defaulting to production", {
    withr::local_envvar(NVA_API_ENV = "staging")
    expect_error(nva_env(), "Invalid")
  })
})

describe("nva_req", {
  it("builds a request with correct base URL", {
    withr::local_envvar(
      NVA_API_ENV = "test",
      NVA_CLIENT_ID = "",
      NVA_CLIENT_SECRET = ""
    )
    req <- nva_req()
    expect_s3_class(req, "httr2_request")
    expect_identical(req$url, "https://api.test.nva.aws.unit.no")
  })

  it("sets Accept header to application/json", {
    withr::local_envvar(
      NVA_API_ENV = "test",
      NVA_CLIENT_ID = "",
      NVA_CLIENT_SECRET = ""
    )
    req <- nva_req()
    expect_identical(req$headers$Accept, "application/json")
  })

  it("sets a package user agent", {
    expect_match(nva_req()$options$useragent, "^nva/")
  })

  it("retries transient failures", {
    expect_identical(nva_req()$policies$retry_max_tries, 3)
  })

  it("leaves the default transient set in place for reads", {
    expect_null(nva_req()$policies$retry_is_transient)
  })

  it("installs the NVA error body handler", {
    expect_identical(nva_req()$policies$error_body, nva_error_body)
  })

  it("surfaces the API error detail on a failed request", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("publication-404", {
      expect_error(
        nva_publication("00000000aaaa-00000000-0000-0000-0000-000000000000"),
        "Not Found: Publication not found"
      )
    })
  })
})

describe("nva_error_body", {
  it("extracts title and detail from JSON error response", {
    resp <- httr2::response(
      status_code = 400,
      headers = list("Content-Type" = "application/json"),
      body = charToRaw('{"title":"Bad Request","detail":"Missing parameter"}')
    )
    msg <- nva_error_body(resp)
    expect_identical(msg, "Bad Request: Missing parameter")
  })

  it("extracts error and message fields as fallback", {
    resp <- httr2::response(
      status_code = 500,
      headers = list("Content-Type" = "application/json"),
      body = charToRaw(
        '{"error":"Server Error","message":"Something went wrong"}'
      )
    )
    msg <- nva_error_body(resp)
    expect_identical(msg, "Server Error: Something went wrong")
  })

  it("handles title-only error without detail", {
    resp <- httr2::response(
      status_code = 404,
      headers = list("Content-Type" = "application/json"),
      body = charToRaw('{"title":"Not Found"}')
    )
    msg <- nva_error_body(resp)
    expect_identical(msg, "Not Found")
  })

  it("returns fallback when response body is not JSON", {
    resp <- httr2::response(
      status_code = 500,
      headers = list("Content-Type" = "text/plain"),
      body = charToRaw("Internal Server Error")
    )
    msg <- nva_error_body(resp)
    expect_identical(msg, "Internal Server Error")
  })

  it("returns generic message for empty JSON object", {
    resp <- httr2::response(
      status_code = 400,
      headers = list("Content-Type" = "application/json"),
      body = charToRaw("{}")
    )
    msg <- nva_error_body(resp)
    expect_identical(msg, "API error")
  })
})
