# Search NVA publications

Search publications in the NVA database with various filters.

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
  funding = NULL,
  published_since = NULL,
  results = 10,
  from = 0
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

- funding:

  Character. Filter by funding source.

- published_since:

  Character. Filter publications after this year (YYYY).

- results:

  Integer. Number of results per page. Default 10.

- from:

  Integer. Result offset for pagination. Default 0.

## Value

A list with search results including `hits` and `totalHits`.
