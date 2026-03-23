describe("nva_has_auth", {
  it("returns FALSE when credentials are missing", {
    withr::local_envvar(
      NVA_CLIENT_ID = "",
      NVA_CLIENT_SECRET = ""
    )
    expect_false(nva_has_auth())
  })

  it("returns TRUE when both credentials are set", {
    withr::local_envvar(
      NVA_CLIENT_ID = "test-id",
      NVA_CLIENT_SECRET = "test-secret"
    )
    expect_true(nva_has_auth())
  })

  it("returns FALSE when only one credential is set", {
    withr::local_envvar(
      NVA_CLIENT_ID = "test-id",
      NVA_CLIENT_SECRET = ""
    )
    expect_false(nva_has_auth())
  })
})
