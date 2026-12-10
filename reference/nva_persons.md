# Search for persons

Search for persons by name or organization.

## Usage

``` r
nva_persons(name = NULL, organization = NULL, ...)
```

## Arguments

- name:

  Character. Surname to search for.

- organization:

  Character. Organization identifier.

- ...:

  Additional query parameters (e.g., `page`, `results`).

## Value

An `nva_search_result` data frame with columns `cristin_id`,
`first_name`, `last_name`, and `verified`. The total number of matches
and the URL of the next page are attached as the `total_hits` and
`next_results` attributes.

## Examples

``` r
nva_persons(name = "Mowinckel")
#> 20 total hits, showing 5
#> # A tibble: 5 × 4
#>   cristin_id first_name                last_name verified
#>   <chr>      <chr>                     <chr>     <lgl>   
#> 1 1314868    Christine Marie Mowinckel Fagg      TRUE    
#> 2 51381      Joachim Mowinckel         Keyser    TRUE    
#> 3 757779     Ann Storm                 Mowinckel TRUE    
#> 4 420242     Athanasia Monika          Mowinckel TRUE    
#> 5 16578      Caroline Christ           Mowinckel TRUE    
```
