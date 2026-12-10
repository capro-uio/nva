describe("nva_organization", {
  it("retrieves UiO by Cristin ID", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("organization-uio", {
      org <- nva_organization("185.90.0.0")
    })
    expect_s3_class(org, "nva_organization")
    expect_true("id" %in% names(org))
  })

  it("supports API versioning", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("organization-uio-versioned", {
      org <- nva_organization("185.90.0.0", version = "2023-05-26")
    })
    expect_s3_class(org, "nva_organization")
    expect_true("id" %in% names(org))
  })
})

describe("nva_organizations", {
  it("searches for organizations by query", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("organizations-search-oslo", {
      res <- nva_organizations(query = "Oslo")
    })
    expect_s3_class(res, "nva_search_result")
    expect_s3_class(res, "data.frame")
    expect_gt(nrow(res), 0)
    expect_named(res, c("cristin_id", "name_nb", "name_en", "acronym"))
  })
})

describe("nva_organization_persons", {
  it("lists persons at an organization", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("organization-persons", {
      res <- nva_organization_persons("185.90.0.0", results = 2)
    })
    expect_s3_class(res, "nva_search_result")
    expect_s3_class(res, "data.frame")
    expect_named(res, c("cristin_id", "first_name", "last_name", "verified"))
  })
})

describe("nva_organization_req", {
  it("sets the versioned Accept header", {
    withr::local_envvar(NVA_API_ENV = "test")
    expect_identical(
      nva_organization_req("185.90.0.0", "2023-05-26")$headers$Accept,
      "application/json; version=2023-05-26"
    )
  })

  it("leaves the default Accept header when no version is given", {
    withr::local_envvar(NVA_API_ENV = "test")
    expect_identical(
      nva_organization_req("185.90.0.0")$headers$Accept,
      "application/json"
    )
  })

  it("encodes the identifier into the path", {
    withr::local_envvar(NVA_API_ENV = "test")
    expect_match(
      nva_organization_req("a b")$url,
      "organization/a%20b",
      fixed = TRUE
    )
  })
})
