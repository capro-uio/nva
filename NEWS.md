# nva 0.1.0

* Initial package scaffold.
* Added `nva_search()` for searching publications.
* Added `nva_publication()` for retrieving single publications.
* Added `nva_person()` and `nva_persons()` for person lookups.
* Added `nva_organization()` and `nva_organizations()` for organization lookups.
* Added `nva_sitrep()` for diagnostic checks.
* Added `nva_projects()`, `nva_project()` and `nva_organization_projects()`
  for the Cristin project register, which the package did not reach at all.
* Added `nva_customers()`, listing the institutions registered in NVA with the
  Cristin identifiers that the organization functions and `nva_search()`'s
  `institution` filter expect.
* Added `nva_search_export()`, the API's CSV view of a search. It carries a
  flattened contributor list that `nva_search()` does not, exports the whole
  result set up to 1000 records, and ignores paging parameters, so it takes
  none.
* Added `nva_channels()`, which searches the publication channel registry by
  name. `nva_channel()` needs a channel identifier and nothing in the package
  could find one, so the lookup it provides was unreachable in practice.
  `nva_channel()` also accepts `"journal"` and `"series"`, which the endpoint
  supports and the package previously rejected.
* OAuth 2.0 client credentials authentication via `NVA_CLIENT_ID` / `NVA_CLIENT_SECRET`.
* `nva_auth_file()` now also sets `NVA_TOKEN_URL` from the credentials file, so
  the token endpoint comes from SIKT rather than a hardcoded copy.
* Added `nva_facets()`, which reads the facet counts (by type, contributor,
  institution, funding source and more) that a search made with
  `aggregation = "all"` carries. `nva_search()` previously discarded them, so
  reaching them meant rebuilding the request with `nva_req()`.
* Search results print as tibbles when tibble is loaded and as plain data
  frames otherwise. The decision is made in `print()` rather than by claiming
  tibble's classes, so `[` and `$` behave the same way in every session.
  `nva_search_export()` now follows this too; it previously claimed tibble's
  classes regardless.
* Identifiers are percent-encoded into request paths, so an identifier
  containing `#`, `?` or a space no longer silently changes the URL.
* `NVA_API_ENV` is validated, and an error is raised when the token endpoint
  and the target API are different NVA instances.
* Parsing a person no longer fails when a name or identifier entry has a
  missing or non-scalar type or value, and a non-numeric publication year is
  `NA` instead of a coercion warning.
* Write endpoints retry only on rate limiting, so a gateway 503 returned after
  a record was created cannot duplicate it.
* `vcr`, `withr` and `tibble` are used conditionally, so the package checks
  cleanly with only its hard dependencies installed.
* Removed `nva_search_import_candidates()`. Its endpoint requires AWS request
  signing rather than a bearer token, so no OAuth client could call it.
* Every test fixture is a recording of a real API response. The write and
  institution-scoped endpoints are recorded as the refusal an unprivileged
  client actually receives, which still pins the request this package builds.
* Requires R >= 4.4, which the native pipe and base `%||%` already assumed.
* API requests identify themselves with a user agent and retry up to 3 times.
* `vignette("nva-auth")` now documents the scopes each function needs and the
  four-step file upload, including the `PUT` the caller performs and where the
  `ETag` comes from. Every exported function is covered by a vignette.
* `vignette("nva-custom-queries")` shows combining the package's functions with
  httr2 directly, and its examples are recorded rather than static. Its worked
  example now explains that the raw endpoint gives the fields the tidy data
  frame leaves behind, rather than claiming projects have no wrapper.
* Cross-references written as `vignette("name")` now resolve to relative links
  on the package website, and remain runnable code in R's help. This needed the
  pkgdown site URL declared in DESCRIPTION, which also settles the site's
  canonical address as <https://capro.dev/nva/>.
* Added an "Exploring the archive" article to the package website, showing
  publication trends, server-side facets and a co-authorship network. It is a
  pkgdown article rather than a vignette, so the plotting packages it uses are
  installed by the site workflow and are not dependencies of nva.
* Added `nva_req_write()` for custom requests that are not safe to repeat, and
  documented reaching unwrapped endpoints in `vignette("nva-custom-queries")`:
  path encoding, following `nextResults` with `httr2::req_url()`, and how to
  tell a missing scope from an endpoint that requires AWS request signing.
