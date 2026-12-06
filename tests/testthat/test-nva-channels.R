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
