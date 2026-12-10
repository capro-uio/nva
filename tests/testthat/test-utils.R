describe("compact", {
  it("removes NULL elements from a list", {
    expect_identical(compact(list(a = 1, b = NULL, c = 3)), list(a = 1, c = 3))
  })

  it("returns empty list when all elements are NULL", {
    expect_length(compact(list(a = NULL, b = NULL)), 0)
  })

  it("returns unchanged list when no NULLs", {
    expect_identical(compact(list(a = 1, b = 2)), list(a = 1, b = 2))
  })
})
