# Authentication and diagnostics

``` r

library(nva)
```

## Do you need authentication?

Most of the NVA API is publicly readable. Searching publications,
looking up persons and organizations — all of that works without
credentials.

Authentication is required when you need to:

- Create or modify publications
- Upload files
- Search customer-scoped resources or tickets
- Avoid rate limiting on heavy workloads

If you’re only reading public data, skip ahead to the
[diagnostics](#diagnostics) section.

## Getting credentials

NVA API credentials are managed by [Sikt](https://sikt.no). Request
access through the [NVA API access
form](https://nettskjema.no/a/401860).

You’ll receive a JSON file containing a `clientId`, `clientSecret`, and
`tokenUrl`. The package handles OAuth 2.0 client-credentials flow
automatically once configured.

## Setting up credentials

### Option 1: Load from the SIKT JSON file

The most straightforward path — point
[`nva_auth_file()`](https://capro.dev/nva/reference/nva_auth_file.md) at
the JSON file you received from Sikt:

``` r

nva_auth_file("path/to/credentials.json")
```

This sets the environment variables for your current R session and
auto-detects whether the credentials target the production or test
environment.

### Option 2: Set environment variables directly

Set `NVA_CLIENT_ID` and `NVA_CLIENT_SECRET` in your `.Renviron` file for
persistent access across sessions:

``` r

usethis::edit_r_environ()
```

Then add:

    NVA_CLIENT_ID=your-client-id
    NVA_CLIENT_SECRET=your-client-secret

Restart R for the changes to take effect.

### Switching environments

The NVA API has two environments: production (default) and test. To use
the test/sandbox environment:

``` r

Sys.setenv(NVA_API_ENV = "test")
```

Or add `NVA_API_ENV=test` to your `.Renviron`.

Credentials are issued per environment, so switching environments means
switching credentials too. If you loaded a credentials file with
[`nva_auth_file()`](https://capro.dev/nva/reference/nva_auth_file.md),
load the one for the other environment rather than changing
`NVA_API_ENV` on its own — otherwise the token would be minted against
the wrong instance, and nva stops with an error telling you so.

You can check which environment you’re pointing at:

``` r

nva_base_url()
#> [1] "https://api.nva.unit.no"
```

## Scopes, and what each one unlocks

Credentials are issued per scope, and a client only gets what it was
granted. The scopes appear in the access token’s `scope` claim, as full
URLs such as
`https://api.nva.unit.no/scopes/third-party/publication-read`.

Standard external credentials typically carry read access only. That is
enough for everything in
[`vignette("nva-search")`](https://capro.dev/nva/articles/nva-search.md),
and not enough for the functions below — they answer
`HTTP 401 Unauthorized` without the matching scope.

| What you want to do | Function |
|----|----|
| Create a publication | [`nva_publication_create()`](https://capro.dev/nva/reference/nva_publication_create.md) |
| Get a presigned download link for a file | [`nva_publication_filelink()`](https://capro.dev/nva/reference/nva_publication_filelink.md) |
| Upload a file | [`nva_upload_create()`](https://capro.dev/nva/reference/nva_upload_create.md), [`nva_upload_prepare()`](https://capro.dev/nva/reference/nva_upload_prepare.md), [`nva_upload_complete()`](https://capro.dev/nva/reference/nva_upload_complete.md) |
| Search your institution’s own records | [`nva_search_customer()`](https://capro.dev/nva/reference/nva_search_customer.md) |
| Search publishing tickets | [`nva_search_tickets()`](https://capro.dev/nva/reference/nva_search_tickets.md) |

If one of these fails with a 401, the scope is missing rather than the
credentials being wrong; ask Sikt to widen the client. A `403` whose
message mentions an invalid `Authorization` header means something
different — see
[`vignette("nva-custom-queries")`](https://capro.dev/nva/articles/nva-custom-queries.md).

## Writing to NVA

Creating a record takes one call:

``` r

new <- nva_publication_create(list(
  entityDescription = list(
    mainTitle = "A new publication",
    reference = list(
      publicationInstance = list(type = "AcademicArticle")
    )
  )
))

new$identifier
```

Attaching a file takes four steps, and the third one is yours. NVA hands
you a presigned S3 URL; you `PUT` the bytes to it, and the `ETag` that
`PUT` returns is what completes the upload:

``` r

path <- "manuscript.pdf"

# 1. start the upload
started <- nva_upload_create(
  publication_id = new$identifier,
  filename = basename(path),
  size = file.size(path),
  mime_type = "application/pdf"
)

# 2. ask for a presigned URL for this part
prepared <- nva_upload_prepare(
  publication_id = new$identifier,
  upload_id = started$uploadId,
  key = started$key,
  body = readChar(path, file.size(path), useBytes = TRUE),
  part_number = 1
)

# 3. upload the bytes yourself, and keep the ETag
resp <- httr2::request(prepared$url) |>
  httr2::req_method("PUT") |>
  httr2::req_body_file(path) |>
  httr2::req_perform()

etag <- httr2::resp_header(resp, "etag")

# 4. finish, naming every part and its ETag
nva_upload_complete(
  publication_id = new$identifier,
  upload_id = started$uploadId,
  key = started$key,
  parts = list(list(partNumber = 1, eTag = etag)),
  license = "https://creativecommons.org/licenses/by/4.0",
  file_type = "PublishedFile"
)
```

Larger files are split into several parts: repeat steps 2 and 3 for each
one, incrementing `part_number`, and pass every part’s `ETag` to
[`nva_upload_complete()`](https://capro.dev/nva/reference/nva_upload_complete.md).

These examples are not run when this vignette is built, because they
need a write scope and would create real records.

## Your institution’s own records

Two searches are scoped to the institution behind your credentials
rather than the whole archive:

``` r

# everything your institution owns, including unpublished records
nva_search_customer(query = "climate", results = 10)

# publishing requests, DOI requests and similar, for your institution
nva_search_tickets(type = "PublishingRequest", status = "Pending")
```

## Diagnostics

[`nva_sitrep()`](https://capro.dev/nva/reference/nva_sitrep.md) is your
first stop when something isn’t working. It checks three things: package
info, authentication status, and API connectivity.

``` r

nva_sitrep()
#> 
#> ── NVA situation report ────────────────────────────────────────────────────────
#> 
#> ── Package info ──
#> 
#> ℹ nva version: 0.1.0
#> ℹ R version: R version 4.6.2 (2026-10-29)
#> ℹ OS: Linux 7.0.0-1020-azure
#> 
#> ── API environment ──
#> 
#> ℹ Target: "production"
#> ℹ Base URL: <https://api.nva.unit.no>
#> ℹ Token URL: <https://nva-prod-ext.auth.eu-west-1.amazoncognito.com/oauth2/token>
#> 
#> ── Authentication ──
#> 
#> ✖ `NVA_CLIENT_ID` is not set
#> ✖ `NVA_CLIENT_SECRET` is not set
#> ! Authentication not configured. Most read endpoints work without auth,
#> but you may be throttled.
#> ℹ Request API credentials at
#> <https://nettskjema.no/a/nva-api-tilgang>
#> 
#> ── API connectivity ──
#> 
#> ✔ API is reachable
#> ℹ Total publications in archive: 2577831
```

If credentials are missing,
[`nva_sitrep()`](https://capro.dev/nva/reference/nva_sitrep.md) tells
you exactly what’s unset and where to request access. If the API is
unreachable, it reports the error so you know whether the issue is on
your end or upstream.

## Checking authentication programmatically

For scripts that should bail early when credentials are missing:

``` r

nva_has_auth()
#> [1] FALSE
```
