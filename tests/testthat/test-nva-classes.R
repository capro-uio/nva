describe("extract_typed_value", {
  it("extracts a value by type", {
    names_list <- list(
      list(type = "FirstName", value = "Athanasia"),
      list(type = "LastName", value = "Mowinckel")
    )
    expect_identical(extract_typed_value(names_list, "FirstName"), "Athanasia")
    expect_identical(extract_typed_value(names_list, "LastName"), "Mowinckel")
  })

  it("returns NA when type is not found", {
    names_list <- list(list(type = "FirstName", value = "Athanasia"))
    expect_identical(extract_typed_value(names_list, "LastName"), NA_character_)
  })

  it("returns NA for empty list", {
    expect_identical(extract_typed_value(list(), "FirstName"), NA_character_)
  })

  it("returns NA when the matched entry has a null value", {
    names_list <- list(list(type = "FirstName", value = NULL))
    expect_identical(
      extract_typed_value(names_list, "FirstName"),
      NA_character_
    )
  })

  it("returns NA when the matched entry has no value field", {
    names_list <- list(list(type = "FirstName"))
    expect_identical(
      extract_typed_value(names_list, "FirstName"),
      NA_character_
    )
  })

  it("returns NA when the value is not a scalar", {
    names_list <- list(list(type = "FirstName", value = list("a", "b")))
    expect_identical(
      extract_typed_value(names_list, "FirstName"),
      NA_character_
    )
  })

  it("coerces a non-character value", {
    ids <- list(list(type = "CristinIdentifier", value = 12345))
    expect_identical(extract_typed_value(ids, "CristinIdentifier"), "12345")
  })

  it("returns NA when the entry type is not a scalar string", {
    names_list <- list(list(type = list("FirstName"), value = "Athanasia"))
    expect_identical(
      extract_typed_value(names_list, "FirstName"),
      NA_character_
    )
  })

  it("tolerates an entry with no type", {
    names_list <- list(
      list(value = "orphan"),
      list(type = "LastName", value = "Mowinckel")
    )
    expect_identical(extract_typed_value(names_list, "LastName"), "Mowinckel")
  })
})

describe("id_from_url", {
  it("takes the last path segment", {
    expect_identical(id_from_url("https://x/cristin/person/123"), "123")
  })

  it("strips a query string or fragment", {
    expect_identical(id_from_url("https://x/person/123?a=1"), "123")
    expect_identical(id_from_url("https://x/person/123#f"), "123")
  })

  it("returns NA for a missing url", {
    expect_identical(id_from_url(NULL), NA_character_)
  })
})

describe("path_segment", {
  it("percent-encodes characters that would change the path", {
    expect_identical(path_segment("a b"), "a%20b")
    expect_identical(path_segment("x#y"), "x%23y")
    expect_identical(path_segment("x?y"), "x%3Fy")
    expect_identical(path_segment("a/b"), "a%2Fb")
  })

  it("aborts on a missing or non-scalar identifier", {
    expect_error(path_segment(NULL), "single, non-missing")
    expect_error(path_segment(NA), "single, non-missing")
    expect_error(path_segment(c("a", "b")), "single, non-missing")
  })

  it("leaves real identifiers untouched", {
    expect_identical(path_segment("185.90.0.0"), "185.90.0.0")
    expect_identical(
      path_segment("0198cc4a1cb3-62cd9b58-5e5f-48ca-87a7-aad47164250e"),
      "0198cc4a1cb3-62cd9b58-5e5f-48ca-87a7-aad47164250e"
    )
  })
})

describe("new_nva_person", {
  it("creates an nva_person object", {
    x <- new_nva_person(list(id = "test"))
    expect_s3_class(x, "nva_person")
    expect_s3_class(x, "list")
    expect_identical(x$id, "test")
  })
})

describe("print.nva_person", {
  it("prints person details", {
    person <- new_nva_person(list(
      names = list(
        list(type = "FirstName", value = "Kjetil"),
        list(type = "LastName", value = "Telle")
      ),
      identifiers = list(
        list(type = "CristinIdentifier", value = "1234")
      ),
      affiliations = list(
        list(
          active = TRUE,
          organization = org_url("185.90.0.0"),
          role = list(labels = list(en = "Researcher"))
        ),
        list(
          active = FALSE,
          organization = org_url("999.0.0.0"),
          role = list(labels = list(en = "Guest"))
        )
      )
    ))
    expect_snapshot(print(person))
  })

  it("handles person with no active affiliations", {
    person <- new_nva_person(list(
      names = list(
        list(type = "FirstName", value = "Test"),
        list(type = "LastName", value = "Person")
      ),
      identifiers = list(
        list(type = "CristinIdentifier", value = "999")
      ),
      affiliations = list(
        list(
          active = FALSE,
          organization = "https://example.com/org/1",
          role = list(labels = list(en = "Guest"))
        )
      )
    ))
    expect_snapshot(print(person))
  })

  it("handles person with no affiliations", {
    person <- new_nva_person(list(
      names = list(
        list(type = "FirstName", value = "No"),
        list(type = "LastName", value = "Affils")
      ),
      identifiers = list(
        list(type = "CristinIdentifier", value = "000")
      ),
      affiliations = list()
    ))
    expect_snapshot(print(person))
  })

  it("returns the object invisibly", {
    person <- new_nva_person(list(
      names = list(
        list(type = "FirstName", value = "A"),
        list(type = "LastName", value = "B")
      ),
      identifiers = list(list(type = "CristinIdentifier", value = "1")),
      affiliations = list()
    ))
    expect_invisible(suppressMessages(print(person)))
  })
})

describe("new_nva_organization", {
  it("creates an nva_organization object", {
    x <- new_nva_organization(list(id = "test"))
    expect_s3_class(x, "nva_organization")
    expect_s3_class(x, "list")
  })
})

describe("print.nva_organization", {
  it("prints organization details", {
    org <- new_nva_organization(list(
      id = org_url("185.90.0.0"),
      labels = list(en = "University of Oslo", nb = "Universitetet i Oslo"),
      acronym = "UIO",
      country = "NO",
      hasPart = list(list(), list(), list())
    ))
    expect_snapshot(print(org))
  })

  it("falls back to nb label when en is missing", {
    org <- new_nva_organization(list(
      id = org_url("1.0.0.0"),
      labels = list(nb = "Norsk Org"),
      hasPart = list()
    ))
    expect_snapshot(print(org))
  })

  it("handles missing optional fields", {
    org <- new_nva_organization(list(
      id = org_url("1.0.0.0"),
      labels = list(),
      hasPart = list()
    ))
    expect_snapshot(print(org))
  })

  it("returns the object invisibly", {
    org <- new_nva_organization(list(
      id = "https://example.com/org/1",
      labels = list(en = "Test"),
      hasPart = list()
    ))
    expect_invisible(suppressMessages(print(org)))
  })
})

describe("new_nva_publication", {
  it("creates an nva_publication object", {
    x <- new_nva_publication(list(identifier = "abc"))
    expect_s3_class(x, "nva_publication")
    expect_s3_class(x, "list")
  })
})

describe("print.nva_publication", {
  it("prints publication details", {
    pub <- new_nva_publication(list(
      identifier = "abc-123",
      status = "PUBLISHED",
      entityDescription = list(
        mainTitle = "A Great Paper",
        publicationDate = list(year = "2024"),
        reference = list(
          publicationInstance = list(type = "AcademicArticle")
        ),
        contributors = list(
          list(identity = list(name = "Alice Smith")),
          list(identity = list(name = "Bob Jones"))
        )
      )
    ))
    expect_snapshot(print(pub))
  })

  it("truncates long contributor lists", {
    contribs <- lapply(1:8, function(i) {
      list(identity = list(name = paste("Author", i)))
    })
    pub <- new_nva_publication(list(
      identifier = "x",
      entityDescription = list(
        mainTitle = "Many Authors",
        publicationDate = list(year = "2025"),
        reference = list(publicationInstance = list(type = "AcademicArticle")),
        contributors = contribs
      )
    ))
    expect_snapshot(print(pub))
  })

  it("handles missing optional fields", {
    pub <- new_nva_publication(list(
      identifier = "minimal",
      entityDescription = list(
        contributors = list()
      )
    ))
    expect_snapshot(print(pub))
  })

  it("returns the object invisibly", {
    pub <- new_nva_publication(list(
      identifier = "x",
      entityDescription = list(contributors = list())
    ))
    expect_invisible(suppressMessages(print(pub)))
  })
})

describe("persons_to_df", {
  it("converts person hits to a data frame", {
    hits <- list(
      list(
        identifiers = list(list(type = "CristinIdentifier", value = "111")),
        names = list(
          list(type = "FirstName", value = "Alice"),
          list(type = "LastName", value = "Smith")
        ),
        verified = TRUE
      ),
      list(
        identifiers = list(list(type = "CristinIdentifier", value = "222")),
        names = list(
          list(type = "FirstName", value = "Bob"),
          list(type = "LastName", value = "Jones")
        ),
        verified = FALSE
      )
    )
    df <- persons_to_df(hits)
    expect_s3_class(df, "data.frame")
    expect_identical(nrow(df), 2L)
    expect_named(df, c("cristin_id", "first_name", "last_name", "verified"))
    expect_identical(df$cristin_id, c("111", "222"))
    expect_identical(df$first_name, c("Alice", "Bob"))
    expect_identical(df$last_name, c("Smith", "Jones"))
    expect_identical(df$verified, c(TRUE, FALSE))
  })

  it("returns empty data frame for empty hits", {
    df <- persons_to_df(list())
    expect_s3_class(df, "data.frame")
    expect_identical(nrow(df), 0L)
    expect_named(df, c("cristin_id", "first_name", "last_name", "verified"))
    expect_identical(df$cristin_id, character(0))
    expect_identical(df$first_name, character(0))
    expect_identical(df$last_name, character(0))
    expect_identical(df$verified, logical(0))
  })

  it("handles missing names gracefully", {
    hits <- list(
      list(
        identifiers = list(list(type = "CristinIdentifier", value = "333")),
        names = list(list(type = "LastName", value = "OnlyLast")),
        verified = TRUE
      )
    )
    df <- persons_to_df(hits)
    expect_identical(df$first_name, NA_character_)
    expect_identical(df$last_name, "OnlyLast")
  })
})

describe("organizations_to_df", {
  it("converts organization hits to a data frame", {
    hits <- list(
      list(
        id = org_url("185.90.0.0"),
        labels = list(nb = "Universitetet i Oslo", en = "University of Oslo"),
        acronym = "UIO"
      ),
      list(
        id = org_url("184.0.0.0"),
        labels = list(nb = "Universitetet i Bergen"),
        acronym = "UIB"
      )
    )
    df <- organizations_to_df(hits)
    expect_s3_class(df, "data.frame")
    expect_identical(nrow(df), 2L)
    expect_named(df, c("cristin_id", "name_nb", "name_en", "acronym"))
    expect_identical(df$cristin_id, c("185.90.0.0", "184.0.0.0"))
    expect_identical(df$name_en[2], NA_character_)
  })

  it("returns empty data frame for empty hits", {
    df <- organizations_to_df(list())
    expect_s3_class(df, "data.frame")
    expect_identical(nrow(df), 0L)
    expect_named(df, c("cristin_id", "name_nb", "name_en", "acronym"))
    expect_identical(
      vapply(df, class, character(1)),
      c(
        cristin_id = "character",
        name_nb = "character",
        name_en = "character",
        acronym = "character"
      )
    )
  })

  it("handles missing acronym", {
    hits <- list(
      list(
        id = org_url("1.0.0.0"),
        labels = list(nb = "Test Org")
      )
    )
    df <- organizations_to_df(hits)
    expect_identical(df$acronym, NA_character_)
  })
})

describe("publications_to_df", {
  it("converts publication hits to a data frame", {
    hits <- list(
      list(
        identifier = "pub-001",
        status = "PUBLISHED",
        entityDescription = list(
          mainTitle = "Paper One",
          publicationDate = list(year = "2024"),
          reference = list(
            publicationInstance = list(type = "AcademicArticle")
          )
        )
      ),
      list(
        identifier = "pub-002",
        status = "DRAFT",
        entityDescription = list(
          mainTitle = "Paper Two",
          publicationDate = list(year = "2023"),
          reference = list(
            publicationInstance = list(type = "ReportResearch")
          )
        )
      )
    )
    df <- publications_to_df(hits)
    expect_s3_class(df, "data.frame")
    expect_identical(nrow(df), 2L)
    expect_named(df, c("identifier", "title", "year", "type", "status"))
    expect_identical(df$identifier, c("pub-001", "pub-002"))
    expect_identical(df$title, c("Paper One", "Paper Two"))
    expect_identical(df$year, c(2024L, 2023L))
    expect_identical(df$status, c("PUBLISHED", "DRAFT"))
  })

  it("returns empty data frame for empty hits", {
    df <- publications_to_df(list())
    expect_s3_class(df, "data.frame")
    expect_identical(nrow(df), 0L)
    expect_named(df, c("identifier", "title", "year", "type", "status"))
    expect_identical(
      vapply(df, class, character(1)),
      c(
        identifier = "character",
        title = "character",
        year = "integer",
        type = "character",
        status = "character"
      )
    )
  })

  it("returns NA without warning for a non-numeric year", {
    hits <- list(
      list(
        identifier = "pub-003",
        entityDescription = list(publicationDate = list(year = "n.d."))
      )
    )
    expect_silent(df <- publications_to_df(hits))
    expect_identical(df$year, NA_integer_)
  })

  it("handles missing nested fields", {
    hits <- list(
      list(
        identifier = "pub-003",
        entityDescription = list()
      )
    )
    df <- publications_to_df(hits)
    expect_identical(df$title, NA_character_)
    expect_identical(df$year, NA_integer_)
    expect_identical(df$type, NA_character_)
    expect_identical(df$status, NA_character_)
  })
})

describe("new_nva_search_result", {
  it("creates an nva_search_result with attributes", {
    df <- data.frame(x = 1:3)
    res <- new_nva_search_result(df, 100, "https://next-page")
    expect_s3_class(res, "nva_search_result")
    expect_s3_class(res, "data.frame")
    expect_identical(attr(res, "total_hits"), 100)
    expect_identical(attr(res, "next_results"), "https://next-page")
    expect_identical(nrow(res), 3L)
  })

  it("works without next_results", {
    df <- data.frame(x = 1)
    res <- new_nva_search_result(df, 1)
    expect_null(attr(res, "next_results"))
  })
})

describe("print.nva_search_result", {
  it("prints total hits and row count", {
    res <- new_nva_search_result(data.frame(x = 1:2), 50)
    expect_output(print(res), "50 total hits, showing 2", fixed = TRUE)
  })

  it("uses singular for 1 hit", {
    res <- new_nva_search_result(data.frame(x = 1), 1)
    expect_output(print(res), "1 total hit, showing 1", fixed = TRUE)
  })

  it("omits the hit count when total is missing", {
    res <- new_nva_search_result(data.frame(x = 1:2), NULL)
    out <- capture.output(print(res))
    expect_false(any(grepl("total hit", out, fixed = TRUE)))
    expect_match(out[1], "x")
  })

  it("returns the object invisibly", {
    res <- new_nva_search_result(data.frame(x = 1), 1)
    capture.output(expect_invisible(print(res)))
  })

  it("is a plain data frame, not a claimed tibble", {
    res <- new_nva_search_result(data.frame(x = 1:2), 2)
    expect_s3_class(res, c("nva_search_result", "data.frame"), exact = TRUE)
  })

  it("renders rows with base R when tibble is not loaded", {
    res <- new_nva_search_result(data.frame(x = 1:2), 2)
    local_mocked_bindings(tibble_loaded = function() FALSE)
    out <- capture.output(print(res))
    expect_false(any(grepl("A tibble", out, fixed = TRUE)))
    expect_match(out[2], "^  x$")
  })

  it("renders rows with tibble when tibble is loaded", {
    skip_if_not_installed("tibble")
    res <- new_nva_search_result(data.frame(x = 1:2), 2)
    local_mocked_bindings(tibble_loaded = function() TRUE)
    out <- capture.output(print(res))
    expect_match(out[2], "A tibble")
  })
})
