# Search customer resources

Search resources scoped to the authenticated customer.

## Usage

``` r
nva_search_customer(query = NULL, results = 10, from = 0, ...)
```

## Arguments

- query:

  Character. Free text search query.

- results:

  Integer. Number of results per page. Default 10.

- from:

  Integer. Result offset for pagination. Default 0.

- ...:

  Additional query parameters passed directly to the API (e.g.,
  `funding`, `isbn`, `issn`, `journal`, `publisher`, `series`,
  `project_code`, `published_since`, `published_before`, `sort`,
  `sortOrder`, `aggregation`).

## Value

An `nva_search_result` data frame with columns `identifier` (character),
`title` (character), `year` (integer), `type` (character), and `status`
(character). The total number of matches and the URL of the next page
are attached as the `total_hits` and `next_results` attributes.

## Note

Requires a customer/write-scoped API token. Standard external
credentials (web client) are not sufficient.

## Examples

``` r
if (FALSE) { # \dontrun{
nva_search_customer(query = "neuroscience")
} # }
```
