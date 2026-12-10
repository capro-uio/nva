# Search NVA publications

Search publications in the NVA database. Common filters are provided as
named arguments, but any valid API query parameter can be passed via
`...`.

## Usage

``` r
nva_search(
  query = NULL,
  title = NULL,
  contributor = NULL,
  category = NULL,
  doi = NULL,
  orcid = NULL,
  institution = NULL,
  results = 10,
  from = 0,
  ...
)
```

## Arguments

- query:

  Character. Free text search query.

- title:

  Character. Search in publication titles.

- contributor:

  Character. Search by contributor name.

- category:

  Character. Publication category filter.

- doi:

  Character. Filter by DOI.

- orcid:

  Character. Filter by ORCID identifier.

- institution:

  Character. Filter by institution identifier.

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

## Examples

``` r
nva_search(query = "neuroscience", results = 2)
#> 8023 total hits, showing 2
#> # A tibble: 2 × 5
#>   identifier                                        title      year type  status
#>   <chr>                                             <chr>     <int> <chr> <chr> 
#> 1 0198cc4a1cb3-62cd9b58-5e5f-48ca-87a7-aad47164250e Society …  2009 Repo… PUBLI…
#> 2 0198cc84d348-74251e76-6db3-442f-95e2-ec9492f1bd4b Enhancin…  2023 Acad… PUBLI…
```
