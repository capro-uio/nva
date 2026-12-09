describe("nva_channel", {
  it("retrieves a serial publication by ID and year", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("channel-serial-publication", {
      res <- nva_channel(
        "serial-publication",
        "D5C4192C-D093-40B6-8B49-4A0668707D6B",
        2025
      )
    })
    expect_type(res, "list")
    expect_true("name" %in% names(res))
  })

  it("validates the type argument", {
    expect_error(
      nva_channel("invalid", "ABC123", 2024),
      "arg"
    )
  })
})

describe("nva_channels", {
  # Recorded against production: the test instance reports a total for this
  # endpoint but returns no records, so a cassette from there proves nothing.
  it("finds a journal by name and returns its identifier", {
    withr::local_envvar(NVA_API_ENV = "production")
    vcr::use_cassette("channels-search-nature", {
      res <- nva_channels("Nature", year = 2025, size = 5)
    })
    expect_s3_class(res, "nva_search_result")
    expect_named(
      res,
      c(
        "identifier",
        "name",
        "type",
        "scientific_value",
        "print_issn",
        "online_issn",
        "year"
      )
    )
    expect_identical(attr(res, "total_hits"), 149L)
    expect_match(res$identifier[1], "^[A-F0-9-]+$")
    expect_identical(unique(res$year), "2025")
    expect_true(all(grepl("Nat", res$name, ignore.case = TRUE)))
  })

  it("searches publishers, which carry no ISSN", {
    withr::local_envvar(NVA_API_ENV = "production")
    vcr::use_cassette("channels-publisher", {
      res <- nva_channels("Springer", type = "publisher", year = 2025, size = 3)
    })
    expect_identical(unique(res$type), "Publisher")
    expect_true(all(is.na(res$print_issn)))
    expect_true(all(is.na(res$online_issn)))
    expect_false(anyNA(res$identifier))
  })

  it("returns a typed empty result when nothing matches", {
    withr::local_envvar(NVA_API_ENV = "production")
    vcr::use_cassette("channels-search-empty", {
      res <- nva_channels("zzzqqqnotathing", year = 2025)
    })
    expect_identical(nrow(res), 0L)
    expect_identical(res$identifier, character(0))
    expect_identical(res$year, character(0))
    expect_identical(attr(res, "total_hits"), 0L)
  })

  it("rejects an unknown channel type", {
    expect_error(nva_channels("Nature", type = "newspaper"), "should be one of")
  })
})
