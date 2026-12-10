# Search tickets

Search publishing tickets (publishing requests, DOI requests, etc.)
scoped to the authenticated customer.

## Usage

``` r
nva_search_tickets(...)
```

## Arguments

- ...:

  Query parameters passed to the API (e.g., `type`, `status`,
  `assignee`, `owner`, `publication_id`, `organization_id`, `results`,
  `from`).

## Value

A list with search results.

## Note

Requires a customer/write-scoped API token. Standard external
credentials (web client) are not sufficient.

## Examples

``` r
if (FALSE) { # \dontrun{
nva_search_tickets(type = "PublishingRequest", status = "Pending")
} # }
```
