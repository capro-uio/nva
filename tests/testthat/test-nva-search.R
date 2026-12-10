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
    expect_s3_class(res, c("nva_search_result", "data.frame"), exact = TRUE)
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

describe("nva_facets", {
  facet_result <- function(aggregations) {
    new_nva_search_result(data.frame(x = 1), 1, NULL, aggregations)
  }

  it("returns the facet counts the API sent with a search", {
    withr::local_envvar(NVA_API_ENV = "production")
    vcr::use_cassette("search-facets", {
      hits <- nva_search(
        query = "hippocampus",
        results = 1,
        aggregation = "all"
      )
    })
    types <- nva_facets(hits, "type")
    expect_named(types, c("facet", "key", "label", "n"))
    expect_true(all(types$facet == "type"))
    expect_type(types$n, "integer")
    expect_true("AcademicArticle" %in% types$key)
    expect_setequal(
      unique(nva_facets(hits)$facet),
      names(attr(hits, "aggregations"))
    )
  })

  it("keeps the requested facets in the order given", {
    res <- facet_result(list(
      type = list(list(key = "A", count = 2L)),
      license = list(list(key = "L", count = 1L), list(key = "M", count = 3L))
    ))
    out <- nva_facets(res, c("license", "type"))
    expect_identical(out$facet, c("license", "license", "type"))
    expect_identical(out$n, c(1L, 3L, 2L))
  })

  it("labels in English, then Norwegian, then the key", {
    res <- facet_result(list(
      type = list(
        list(key = "a", count = 1L, labels = list(nb = "nb", en = "en")),
        list(key = "b", count = 1L, labels = list(nb = "nb")),
        list(key = "c", count = 1L),
        list(key = "d", count = 1L, labels = "not a list")
      )
    ))
    expect_identical(nva_facets(res)$label, c("en", "nb", "c", "d"))
  })

  it("returns NA for a malformed key or count rather than failing", {
    res <- facet_result(list(type = list(list(key = list("a", "b")))))
    out <- nva_facets(res)
    expect_identical(out$key, NA_character_)
    expect_identical(out$n, NA_integer_)
  })

  it("returns a typed empty frame for a facet with no values", {
    out <- nva_facets(facet_result(list(type = list())))
    expect_identical(nrow(out), 0L)
    expect_type(out$n, "integer")
  })

  it("returns a typed empty frame when the search sent no facets", {
    out <- nva_facets(facet_result(list()))
    expect_named(out, c("facet", "key", "label", "n"))
    expect_identical(nrow(out), 0L)
  })

  it("skips values that are not buckets rather than failing", {
    res <- facet_result(list(
      type = list("junk", NULL, list(key = "A", count = 2L)),
      object = list(key = "B", count = 1L),
      scalar = 5L
    ))
    out <- nva_facets(res)
    expect_identical(out$facet, "type")
    expect_identical(out$key, "A")
  })

  it("errors when the search did not ask for facets", {
    expect_error(nva_facets(facet_result(NULL)), "no facet counts")
  })

  it("errors on an object that is not a search result", {
    not_a_result <- structure(
      data.frame(x = 1),
      aggregations = list(type = list())
    )
    expect_error(nva_facets(not_a_result), "no facet counts")
  })

  it("names the available facets when asked for an unknown one", {
    res <- facet_result(list(type = list(), license = list()))
    expect_snapshot(nva_facets(res, "nope"), error = TRUE)
  })
})
