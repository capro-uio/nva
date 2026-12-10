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

describe("customer-scoped search", {
  # Needs an institution-scoped token this project does not hold; the
  # cassettes record the API's real answer to an unprivileged client.
  it("nva_search_customer builds the request", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("search-customer", {
      expect_error(nva_search_customer(results = 1), "Unauthorized")
    })
  })

  it("nva_search_tickets builds the request", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("search-tickets", {
      expect_error(nva_search_tickets(results = 1), "Unauthorized")
    })
  })
})

describe("nva_search_export", {
  # Recorded against production, where the archive holds the records this
  # exports.
  it("returns the CSV view as a data frame", {
    withr::local_envvar(NVA_API_ENV = "production")
    vcr::use_cassette("search-export", {
      res <- nva_search_export(query = "hippocampus")
    })
    expect_s3_class(res, "data.frame")
    expect_named(
      res,
      c("url", "title", "publicationDate", "type", "contributors")
    )
    expect_gt(nrow(res), 100)
    # the byte order mark must not survive into the first column name
    expect_identical(names(res)[1], "url")
    expect_match(res$url[1], "^https://")
    # the flattened contributor list is the reason to use this over nva_search()
    expect_true(any(grepl(",", res$contributors, fixed = TRUE)))
  })
})
