# List projects coordinated by an organization

List projects coordinated by an organization

## Usage

``` r
nva_organization_projects(id, ...)
```

## Arguments

- id:

  Character. The Cristin organization identifier (e.g., `"185.90.0.0"`
  for University of Oslo).

- ...:

  Additional query parameters (e.g., `page`, `results`).

## Value

An `nva_search_result` data frame with columns `cristin_id` (character),
`title` (character), `status` (character), `start_date` (character),
`end_date` (character) and `coordinating_institution` (character). The
total number of matches and the URL of the next page are attached as the
`total_hits` and `next_results` attributes.

## See also

[`nva_projects()`](https://capro.dev/nva/reference/nva_projects.md) to
search all projects.

## Examples

``` r
nva_organization_projects("185.90.0.0", results = 5)
#> 2966 total hits, showing 5
#> # A tibble: 5 × 6
#>   cristin_id title             status start_date end_date coordinating_institu…¹
#>   <chr>      <chr>             <chr>  <chr>      <chr>    <chr>                 
#> 1 128        Biological-Inspi… CONCL… 2004-04-01 2009-03… Department for Inform…
#> 2 152        Mor-barn studien… CONCL… 2007-01-28 2016-01… Division of Health Se…
#> 3 162        GECHS Internatio… CONCL… 2005-07-01 2008-06… Institutt Sosiologi/s…
#> 4 2039147    Evaluering av To… CONCL… 2019-09-01 2022-08… Department of Teacher…
#> 5 2039148    Vocational and G… ACTIVE 2015-10-01 2034-10… University of Oslo    
#> # ℹ abbreviated name: ¹​coordinating_institution
```
