# Search for organizations

Search for organizations by query string.

## Usage

``` r
nva_organizations(query, depth = c("top", "full"), ...)
```

## Arguments

- query:

  Character. Search term.

- depth:

  Character. Organization tree depth to include. One of `"full"` or
  `"top"`. Defaults to `"top"`.

- ...:

  Additional query parameters (e.g., `page`, `results`).

## Value

An `nva_search_result` data frame with columns `cristin_id`, `name_nb`,
`name_en`, and `acronym`. The total number of matches and the URL of the
next page are attached as the `total_hits` and `next_results`
attributes.

## Examples

``` r
nva_organizations(query = "Oslo")
#> 59 total hits, showing 5
#> # A tibble: 5 × 4
#>   cristin_id     name_nb                          name_en acronym   
#>   <chr>          <chr>                            <chr>   <chr>     
#> 1 11220011.0.0.0 Oslo Region European Office      NA      OSLOREGION
#> 2 1126.0.0.0     Folkeuniversitetet Oslo          NA      FUOSLO    
#> 3 11905701.0.0.0 Embassy of Greece in Oslo        NA      EMBGREECE 
#> 4 1502.0.0.0     Betanien sykepleierhøgskole Oslo NA      BETANIEN  
#> 5 1552.0.0.0     Oslo lærerhøgskole               NA      OLH       
```
