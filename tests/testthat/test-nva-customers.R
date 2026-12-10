describe("nva_customers", {
  it("lists institutions with their Cristin identifiers", {
    withr::local_envvar(NVA_API_ENV = "production")
    vcr::use_cassette("customers-list", {
      res <- nva_customers()
    })
    expect_s3_class(res, "nva_search_result")
    expect_named(
      res,
      c(
        "identifier",
        "cristin_id",
        "display_name",
        "sector",
        "active",
        "nvi_institution"
      )
    )
    expect_gt(nrow(res), 100)
    expect_false(anyNA(res$cristin_id))
    expect_type(res$active, "logical")
    expect_type(res$nvi_institution, "logical")
    # the Cristin id is the one the organization functions take
    expect_match(res$cristin_id[1], "^[0-9.]+$")
    expect_identical(attr(res, "total_hits"), nrow(res))
  })
})
