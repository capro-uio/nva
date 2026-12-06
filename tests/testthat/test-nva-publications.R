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

describe("nva_publication_create", {
  # The cassette for this endpoint is hand-written from the API docs: a
  # customer/write-scoped token is needed to record it. These tests pin the
  # request this package builds, not the real response shape.
  it("builds the documented POST for a new publication", {
    withr::local_envvar(NVA_API_ENV = "test")
    body <- list(
      entityDescription = list(
        mainTitle = "Test publication"
      )
    )
    vcr::use_cassette("publication-create", {
      res <- nva_publication_create(body)
    })
    expect_type(res, "list")
    expect_true("identifier" %in% names(res))
  })
})

describe("nva_publication_filelink", {
  # The cassette for this endpoint is hand-written from the API docs: a
  # customer/write-scoped token is needed to record it. These tests pin the
  # request this package builds, not the real response shape.
  it("builds the documented filelink request", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("publication-filelink", {
      res <- nva_publication_filelink(
        "019c7d7d8a0e-bc83cc2e-0089-4288-8c77-770fc2a3150b",
        "82efaeb6-883f-45a4-9a4f-ccd71f7a14b8"
      )
    })
    expect_type(res, "list")
  })
})

describe("nva_upload_create", {
  # The cassette for this endpoint is hand-written from the API docs: a
  # customer/write-scoped token is needed to record it. These tests pin the
  # request this package builds, not the real response shape.
  it("builds the documented create-upload POST", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("upload-create", {
      res <- nva_upload_create(
        "pub-123",
        "test.pdf",
        1024,
        "application/pdf"
      )
    })
    expect_type(res, "list")
    expect_true("uploadId" %in% names(res))
    expect_true("key" %in% names(res))
  })
})

describe("nva_upload_prepare", {
  # The cassette for this endpoint is hand-written from the API docs: a
  # customer/write-scoped token is needed to record it. These tests pin the
  # request this package builds, not the real response shape.
  it("builds the documented prepare-part POST", {
    withr::local_envvar(NVA_API_ENV = "test")
    vcr::use_cassette("upload-prepare", {
      res <- nva_upload_prepare(
        publication_id = "pub-123",
        upload_id = "upload-abc",
        key = "key-xyz",
        body = "file-content",
        part_number = 1
      )
    })
    expect_type(res, "list")
    expect_true("url" %in% names(res))
  })
})

describe("nva_upload_complete", {
  # The cassette for this endpoint is hand-written from the API docs: a
  # customer/write-scoped token is needed to record it. These tests pin the
  # request this package builds, not the real response shape.
  it("builds the documented complete-upload POST", {
    withr::local_envvar(NVA_API_ENV = "test")
    parts <- list(
      list(partNumber = 1, eTag = "etag-1")
    )
    vcr::use_cassette("upload-complete", {
      res <- nva_upload_complete(
        publication_id = "pub-123",
        upload_id = "upload-abc",
        key = "key-xyz",
        parts = parts,
        license = "https://creativecommons.org/licenses/by/4.0",
        file_type = "PublishedFile"
      )
    })
    expect_type(res, "list")
  })
})
