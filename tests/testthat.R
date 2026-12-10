library(testthat)
library(nva)

# vcr and withr are Suggests: under _R_CHECK_DEPENDS_ONLY_ they are absent and
# every cassette-backed test would error rather than skip.
if (
  all(vapply(
    c("vcr", "withr"),
    requireNamespace,
    logical(1),
    quietly = TRUE
  ))
) {
  test_check("nva")
}
