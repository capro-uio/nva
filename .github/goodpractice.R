# Runs goodpractice::gp() and fails the job on any failed check, so style and
# structure regressions surface in CI rather than at review time.
library(goodpractice)

gp_result <- gp()

# goodpractice's own printing errors on advice text containing braces, which cli
# tries to evaluate as an expression, so a print failure must not mask the result.
try(print(gp_result), silent = TRUE)

failed <- failed_checks(gp_result)

if (length(failed) == 0) {
  cat("\nAll goodpractice checks passed.\n")
} else {
  cat("\nFailed goodpractice checks:\n")
  cat(paste0("  - ", failed, collapse = "\n"), "\n", sep = "")
  stop(
    "goodpractice found ",
    length(failed),
    " failed check(s).",
    call. = FALSE
  )
}
