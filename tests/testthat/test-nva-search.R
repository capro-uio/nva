describe("nva_search", {
  it("returns search results for a query", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("search-neuroscience", {
      res <- nva_search(query = "neuroscience", results = 2)
    })
    expect_s3_class(res, "nva_search_result")
    expect_s3_class(res, "data.frame")
    expect_named(res, c("identifier", "title", "year", "type", "status"))
    expect_gt(attr(res, "total_hits"), 0)
    expect_identical(nrow(res), 2L)
  })

  it("supports title search", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("search-title-brain", {
      res <- nva_search(title = "brain imaging", results = 1)
    })
    expect_s3_class(res, "nva_search_result")
    expect_gt(attr(res, "total_hits"), 0)
  })

  it("returns empty results for nonsense query", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("search-nonsense", {
      res <- nva_search(query = "xyzzy12345zyxzy", results = 1)
    })
    expect_identical(attr(res, "total_hits"), 0L)
    expect_identical(nrow(res), 0L)
  })

  it("passes extra parameters via ...", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("search-extra-params", {
      res <- nva_search(
        query = "neuroscience",
        results = 1,
        published_since = "2020",
        sort = "modifiedDate"
      )
    })
    expect_s3_class(res, "nva_search_result")
  })
})

describe("nva_search_customer", {
  # The cassette for this endpoint is hand-written from the API docs: a
  # customer/write-scoped token is needed to record it. These tests pin the
  # request this package builds, not the real response shape.
  it("builds the customer-scoped search request", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("search-customer", {
      res <- nva_search_customer(results = 1)
    })
    expect_s3_class(res, "nva_search_result")
    expect_identical(attr(res, "total_hits"), 1L)
    expect_identical(res$title, "A customer-scoped publication")
  })
})

describe("nva_search_tickets", {
  # The cassette for this endpoint is hand-written from the API docs: a
  # customer/write-scoped token is needed to record it. These tests pin the
  # request this package builds, not the real response shape.
  it("builds the ticket search request", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("search-tickets", {
      res <- nva_search_tickets(results = 1)
    })
    expect_type(res, "list")
    expect_identical(res$hits[[1]]$identifier, "ticket-001")
  })
})

describe("nva_search_import_candidates", {
  # The cassette for this endpoint is hand-written from the API docs: a
  # customer/write-scoped token is needed to record it. These tests pin the
  # request this package builds, not the real response shape.
  it("builds the import-candidate search request", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("search-import-candidates", {
      res <- nva_search_import_candidates(results = 1)
    })
    expect_type(res, "list")
    expect_identical(res$hits[[1]]$identifier, "candidate-001")
  })
})
