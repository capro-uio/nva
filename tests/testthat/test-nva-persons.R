describe("nva_persons", {
  it("errors when no arguments are provided", {
    expect_error(
      nva_persons(),
      "name.*organization"
    )
  })
})
