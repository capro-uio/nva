# Custom API queries

``` r

library(nva)
```

The wrapper functions in nva cover the most common endpoints, but the
NVA API has far more surface area than any single package can reasonably
wrap. When you need an endpoint that doesn’t have a dedicated function,
[`nva_req()`](https://capro.dev/nva/reference/nva_req.md) gives you a
pre-configured starting point.

## The base request

[`nva_req()`](https://capro.dev/nva/reference/nva_req.md) returns an
[httr2 request](https://httr2.r-lib.org/) with the correct base URL,
authentication, user agent, retries and error handling already wired up.
Build on it with httr2’s pipe-friendly interface:

``` r

nva_req()
#> <httr2_request>
#> GET https://api.nva.unit.no
#> Headers:
#> • Accept: 'application/json'
#> Body: empty
```

## Building a custom query

[`nva_projects()`](https://capro.dev/nva/reference/nva_projects.md)
returns a data frame of the handful of fields most people want. The API
returns around thirty per project, including summaries, funding and
approvals. When you need one of the others, go to the endpoint directly:
start with [`nva_req()`](https://capro.dev/nva/reference/nva_req.md),
append the path, add query parameters, and perform.

``` r

library(httr2)

projects <- nva_req() |>
  req_url_path_append("cristin", "project") |>
  req_url_query(title = "brain", results = 5) |>
  req_perform() |>
  resp_body_json()

projects$size
#> [1] 1665
```

That’s the entire pattern. Every wrapper function in this package is
doing exactly this under the hood —
[`nva_req()`](https://capro.dev/nva/reference/nva_req.md) plus path and
query parameters.

When you pass a parameter an endpoint doesn’t recognise, the API replies
with the full list of ones it accepts, which is the fastest way to
discover what a Cristin endpoint supports:

``` r

nva_req() |>
  req_url_path_append("cristin", "project") |>
  req_url_query(nonsense = 1) |>
  req_perform()
#> Error in `req_perform()`:
#> ! HTTP 400 Bad Request.
#> • Bad Request: Invalid query parameter supplied. Valid parameters:
#>   ['approval_reference_id', 'approved_by', 'biobank', 'category', 'creator',
#>   'cristinId', 'depth', 'funding', 'funding_source', 'grantId', 'institution',
#>   'keyword', 'language', 'modified_since', 'multiple', 'name', 'organization',
#>   'page', 'participant', 'project_manager', 'query', 'results', 'sort',
#>   'status', 'title', 'unit', 'user']
```

## Combining nva with httr2

The two halves work together: use this package’s functions for the
endpoints it wraps, and
[`nva_req()`](https://capro.dev/nva/reference/nva_req.md) for the ones
it doesn’t. The identifiers that come back from a wrapper are exactly
what a custom request needs.

[`nva_persons()`](https://capro.dev/nva/reference/nva_persons.md) finds
the person and
[`nva_projects()`](https://capro.dev/nva/reference/nva_projects.md)
takes a `participant`, so this much needs no custom request. Going
through [`nva_req()`](https://capro.dev/nva/reference/nva_req.md) for
the second step is what gives you the full project records rather than
the six columns the data frame keeps:

``` r

library(httr2)

people <- nva_persons(name = "Mowinckel")
me <- people[people$first_name == "Athanasia Monika", ]
me$cristin_id
#> [1] "420242"

projects <- nva_req() |>
  req_url_path_append("cristin", "project") |>
  req_url_query(participant = me$cristin_id, results = 5) |>
  req_perform() |>
  resp_body_json()

projects$size
#> [1] 2
vapply(projects$hits, function(project) project$title, character(1))
#> [1] "Influence of stimulant medication on brain processes for decision making in Attention Deficit Hyperactivity Disorder"
#> [2] "Biologiske prediktorer for hukommelse - En oppfølgingsundersøkelse"
```

The same pattern fills in fields the search data frame does not carry.
The columns are deliberately few, so when you need something else — an
abstract, funding, the full contributor list — fetch the records the
search identified:

``` r

results <- nva_search(query = "hippocampus", results = 2)

abstracts <- vapply(results$identifier, function(id) {
  publication <- nva_req() |>
    req_url_path_append("publication", id) |>
    req_perform() |>
    resp_body_json()
  publication$entityDescription$abstract %||% NA_character_
}, character(1))

substr(unname(abstracts), 1, 60)
#> [1] "Abstract Climate change is predicted to drive species redist"
#> [2] "The hippocampus in mammals is a morphologically well-defined"
```

[`nva_publication()`](https://capro.dev/nva/reference/nva_publication.md)
would do the fetch just as well here;
[`nva_req()`](https://capro.dev/nva/reference/nva_req.md) is what you
reach for when the endpoint has no wrapper at all.

## Identifiers in the path must be encoded

[`req_url_path_append()`](https://httr2.r-lib.org/reference/req_url.html)
does **not** escape its arguments. An identifier containing `#`, `?` or
a space will change the request rather than fail:

``` r

# WRONG: everything from the # onwards is dropped, so this silently
# fetches /publication/0198cc4a1cb3 instead
nva_req() |>
  req_url_path_append("publication", "0198cc4a1cb3#fragment")

# RIGHT
nva_req() |>
  req_url_path_append(
    "publication",
    utils::URLencode("0198cc4a1cb3#fragment", reserved = TRUE)
  )
```

Real NVA identifiers are UUIDs and dotted numbers, which need no
escaping, so this matters mainly for values that reached you from a
spreadsheet or a URL. Encode anything you did not construct yourself.

## Paging through results

Search responses carry the URL of the next page, so you can follow it
rather than compute offsets:

``` r

page <- nva_req() |>
  req_url_path_append("cristin", "project") |>
  req_url_query(title = "brain", results = 100) |>
  req_perform() |>
  resp_body_json()

all_hits <- page$hits
while (!is.null(page$nextResults)) {
  page <- nva_req() |>
    req_url(page$nextResults) |>
    req_perform() |>
    resp_body_json()
  all_hits <- c(all_hits, page$hits)
}
```

[`req_url()`](https://httr2.r-lib.org/reference/req_url.html) replaces
the URL but keeps everything
[`nva_req()`](https://capro.dev/nva/reference/nva_req.md) configured, so
the follow-up request is still authenticated and still parses errors the
same way.

The wrapper functions expose the same thing as attributes:
`attr(results, "next_results")` and `attr(results, "total_hits")`.

## POST and other writes

For a request that is not safe to repeat, use
[`nva_req_write()`](https://capro.dev/nva/reference/nva_req_write.md)
rather than [`nva_req()`](https://capro.dev/nva/reference/nva_req.md).
Both are identical except that
[`nva_req()`](https://capro.dev/nva/reference/nva_req.md) retries HTTP
503, which the API may return *after* a record was created — retrying
would then create it twice:

``` r

nva_req_write() |>
  req_url_path_append("publication") |>
  req_method("POST") |>
  req_body_json(list(
    entityDescription = list(
      mainTitle = "My publication",
      type = "EntityDescription"
    )
  )) |>
  req_perform() |>
  resp_body_json()
```

## Versioned endpoints

Some endpoints support version negotiation through the Accept header.
Override it when needed:

``` r

nva_req() |>
  req_url_path_append("cristin", "organization", "185.90.0.0") |>
  req_headers(Accept = "application/json; version=2023-05-26") |>
  req_perform() |>
  resp_body_json()
```

## Error handling

[`nva_req()`](https://capro.dev/nva/reference/nva_req.md) parses API
errors into readable messages, so a failed request reports the API’s own
`detail` rather than raw JSON. Override the behaviour with httr2’s tools
when you want to inspect a response instead of erroring:

``` r

resp <- nva_req() |>
  req_url_path_append("search", "resources") |>
  req_url_query(query = "neuroscience") |>
  req_error(is_error = function(resp) FALSE) |>
  req_perform()

resp_status(resp)
```

## What your credentials can reach

Not every endpoint is open to every client, and the API signals the two
cases differently. Knowing which you have saves a lot of guessing:

| Response | Meaning | What to do |
|----|----|----|
| `401 Unauthorized` or `403 Forbidden` | The token was accepted, but your client’s scopes don’t cover this endpoint. | Ask Sikt to add the scope to your client. |
| `403` with `Invalid key=value pair ... in Authorization header` | The endpoint expects AWS SigV4 request signing, not a bearer token. No OAuth client reaches it, whatever its scopes. | Nothing — these routes are for internal callers. |

Your token’s granted scopes are visible in its `scope` claim. Standard
external (“third-party”) credentials typically carry only
`https://api.nva.unit.no/scopes/third-party/publication-read`, which is
enough for every read endpoint this package wraps, but not for the
customer-scoped search, publication creation or file upload functions.

## Switching environments

[`nva_req()`](https://capro.dev/nva/reference/nva_req.md) respects the
`NVA_API_ENV` environment variable. Set it to `"test"` to hit the
sandbox:

``` r

withr::with_envvar(c(NVA_API_ENV = "test"), {
  nva_req() |>
    req_url_path_append("search", "resources") |>
    req_url_query(query = "test", results = 1) |>
    req_perform() |>
    resp_body_json()
})
```

Credentials are issued per environment, so switch credentials with
[`nva_auth_file()`](https://capro.dev/nva/reference/nva_auth_file.md)
rather than changing `NVA_API_ENV` alone.

## API reference

For the full list of available endpoints, parameters, and response
schemas, see the [NVA Swagger
documentation](https://swagger-ui.nva.unit.no/).

The Swagger docs are the authoritative reference for what the API can
do. If you find an endpoint there that would benefit from a dedicated
wrapper function in this package, [open an
issue](https://github.com/capro-uio/nva/issues).
