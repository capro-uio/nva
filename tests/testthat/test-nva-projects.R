# Recorded against production: the test instance's Cristin project register
# does not mirror production.
describe("nva_projects", {
  it("searches projects and shapes the result", {
    withr::local_envvar(NVA_API_ENV = "production")
    vcr::use_cassette("projects-search-brain", {
      res <- nva_projects(query = "brain", results = 5)
    })
    expect_s3_class(res, "nva_search_result")
    expect_named(
      res,
      c(
        "cristin_id",
        "title",
        "status",
        "start_date",
        "end_date",
        "coordinating_institution"
      )
    )
    expect_identical(nrow(res), 5L)
    expect_false(anyNA(res$cristin_id))
    expect_false(anyNA(res$title))
    expect_true(all(res$status %in% c("NOTSTARTED", "ACTIVE", "CONCLUDED")))
    expect_match(res$start_date[1], "^[0-9]{4}-[0-9]{2}-[0-9]{2}$")
    expect_gt(attr(res, "total_hits"), 5)
  })

  it("returns a typed empty result when nothing matches", {
    withr::local_envvar(NVA_API_ENV = "production")
    vcr::use_cassette("projects-search-empty", {
      res <- nva_projects(query = "zzzqqqnotathing")
    })
    expect_identical(nrow(res), 0L)
    expect_identical(res$cristin_id, character(0))
    expect_identical(res$title, character(0))
  })
})

describe("nva_project", {
  it("retrieves one project by Cristin identifier", {
    withr::local_envvar(NVA_API_ENV = "production")
    vcr::use_cassette("project-by-id", {
      project <- nva_project("113")
    })
    expect_s3_class(project, "nva_project")
    expect_identical(
      extract_typed_value(project$identifiers, "CristinIdentifier"),
      "113"
    )
    # the print method writes through cli, which signals messages
    out <- paste(capture_messages(print(project)), collapse = "\n")
    expect_match(out, "Cristin ID: 113")
    expect_match(out, "Status: CONCLUDED")
    expect_match(out, "Period: 2006-01-01 to 2009-12-31")
    expect_match(out, "participant")
  })
})

describe("nva_organization_projects", {
  it("lists projects coordinated by an organization", {
    withr::local_envvar(NVA_API_ENV = "production")
    vcr::use_cassette("organization-projects", {
      res <- nva_organization_projects("185.90.0.0", results = 3)
    })
    expect_identical(nrow(res), 3L)
    expect_false(anyNA(res$cristin_id))
    expect_gt(attr(res, "total_hits"), 3)
  })
})

describe("project_title", {
  it("takes a plain string as given", {
    expect_identical(project_title("A title"), "A title")
  })

  it("prefers English, then Norwegian, from a language-keyed title", {
    expect_identical(
      project_title(list(en = "English", nb = "Norsk")),
      "English"
    )
    expect_identical(project_title(list(nb = "Norsk")), "Norsk")
  })

  it("returns NA when there is no title", {
    expect_identical(project_title(NULL), NA_character_)
  })
})
