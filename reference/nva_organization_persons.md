# List persons affiliated with an organization

List persons affiliated with an organization

## Usage

``` r
nva_organization_persons(id, ...)
```

## Arguments

- id:

  Character. The Cristin organization identifier (e.g., `"185.90.0.0"`
  for University of Oslo).

- ...:

  Additional query parameters (e.g., `page`, `results`).

## Value

An `nva_search_result` data frame with columns `cristin_id`,
`first_name`, `last_name`, and `verified`. The total number of matches
and the URL of the next page are attached as the `total_hits` and
`next_results` attributes.

## Examples

``` r
nva_organization_persons("185.90.0.0", results = 2)
#> 7923 total hits, showing 1
#> # A tibble: 1 × 4
#>   cristin_id first_name last_name verified
#>   <chr>      <chr>      <chr>     <lgl>   
#> 1 428956     Shadab     Abadpour  TRUE    
```
