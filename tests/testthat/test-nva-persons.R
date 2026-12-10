describe("nva_persons", {
  it("errors when no arguments are provided", {
    expect_error(
      nva_persons(),
      "name.*organization"
    )
  })

  it("searches for persons by name", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("persons-search-mowinckel", {
      res <- nva_persons(name = "Mowinckel")
    })
    expect_s3_class(res, "nva_search_result")
    expect_s3_class(res, "data.frame")
    expect_gt(nrow(res), 0)
    expect_named(res, c("cristin_id", "first_name", "last_name", "verified"))
    expect_gt(attr(res, "total_hits"), 0)
  })
})

describe("nva_person", {
  it("retrieves a person by Cristin ID", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("person-by-id", {
      res <- nva_person("1234")
    })
    expect_s3_class(res, "nva_person")
    expect_true("id" %in% names(res))
  })
})

describe("nva_person_preferences", {
  it("retrieves preferences for a person URI", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("person-preferences", {
      res <- nva_person_preferences(
        "https://api.nva.unit.no/cristin/person/12345"
      )
    })
    expect_type(res, "list")
  })
})
