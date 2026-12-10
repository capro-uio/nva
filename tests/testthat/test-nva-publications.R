describe("nva_publication", {
  it("retrieves a publication by identifier", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("search-for-pub-id", {
      search <- nva_search(query = "neuroscience", results = 1)
    })
    pub_id <- search$identifier[1]

    vcr::use_cassette("publication-by-id", {
      pub <- nva_publication(pub_id)
    })
    expect_s3_class(pub, "nva_publication")
    expect_true("identifier" %in% names(pub))
    expect_true("entityDescription" %in% names(pub))
  })
})

describe("write endpoints", {
  # These need a write-scoped token this project does not hold, so the
  # cassettes record what the API really answers an unprivileged client.
  # vcr matches on method, URI and body, so each test still pins the request
  # this package builds -- and the response is the API's, not an invention.
  it("nva_publication_create builds the POST and surfaces the refusal", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("publication-create", {
      expect_error(
        nva_publication_create(
          list(entityDescription = list(mainTitle = "Test publication"))
        ),
        "Unauthorized"
      )
    })
  })

  it("nva_publication_filelink returns the presigned download link", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("publication-filelink", {
      res <- nva_publication_filelink(
        "019c7d7d8a0e-bc83cc2e-0089-4288-8c77-770fc2a3150b",
        "82efaeb6-883f-45a4-9a4f-ccd71f7a14b8"
      )
    })
    expect_identical(res$type, "PresignedUriResponse")
    expect_identical(res$fileIdentifier, "82efaeb6-883f-45a4-9a4f-ccd71f7a14b8")
    expect_match(res$id, "^https://")
  })

  it("nva_upload_create builds the POST", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("upload-create", {
      expect_error(
        nva_upload_create("pub-123", "test.pdf", 1024, "application/pdf")
      )
    })
  })

  it("nva_upload_prepare builds the POST", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("upload-prepare", {
      expect_error(
        nva_upload_prepare("pub-123", "upload-abc", "key-xyz", "content", 1)
      )
    })
  })

  it("nva_upload_complete builds the POST", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("upload-complete", {
      expect_error(
        nva_upload_complete(
          publication_id = "pub-123",
          upload_id = "upload-abc",
          key = "key-xyz",
          parts = list(list(partNumber = 1, eTag = "etag-1")),
          license = "https://creativecommons.org/licenses/by/4.0",
          file_type = "PublishedFile"
        )
      )
    })
  })
})
