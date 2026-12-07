## R CMD check results

0 errors | 0 warnings | 0 notes

Checked with `R CMD check --as-cran` on R 4.6.1 (macOS), and additionally with
`_R_CHECK_DEPENDS_ONLY_=true` to confirm the package checks cleanly with only
its hard dependencies installed. GitHub Actions is green on R release, devel
and oldrel-1 (Linux), plus macOS and Windows.

We expect the usual

    New submission

NOTE from CRAN's incoming checks.

## First submission

This is a first submission to CRAN.

## No network access during checks

The package is a client for a web API, but nothing in the checks reaches the
network. Examples and tests replay recorded API responses with 'vcr'. A
separate scheduled workflow, which does not run as part of the package checks,
calls the live API weekly so that upstream changes surface for us rather than
for users.

## Use of \dontrun

Ten topics are wrapped in `\dontrun{}`. Each one needs either API credentials
with a write or institution scope that cannot be obtained non-interactively, or
a live request whose response depends on the caller's own holdings, so there is
no toy example that could be executed and checked. Every other example runs,
against recorded responses.

## Method References

There are no published references describing the methods in this package.
The package provides an R interface to the Nasjonalt Vitenarkiv (NVA)
REST API maintained by Sikt (Norwegian Agency for Shared Services in
Education and Research).
