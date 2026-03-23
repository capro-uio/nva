describe("nva_base_url", {
  it("returns production URL by default", {
    withr::local_envvar(NVA_API_ENV = NA)
    expect_equal(nva_base_url(), "https://api.nva.unit.no")
  })

  it("returns test URL when NVA_API_ENV is test", {
    withr::local_envvar(NVA_API_ENV = "test")
    expect_equal(nva_base_url(), "https://api.test.nva.aws.unit.no")
  })
})

describe("nva_env", {
  it("defaults to production", {
    withr::local_envvar(NVA_API_ENV = NA)
    expect_equal(nva_env(), "production")
  })
})
