# Export search results as a table

The API can return a search as a CSV table rather than JSON. It carries
a flattened contributor list, which the data frame from
[`nva_search()`](https://capro.dev/nva/reference/nva_search.md) does
not, at the cost of fewer other fields.

## Usage

``` r
nva_search_export(query = NULL, ...)
```

## Arguments

- query:

  Character. Free text search query.

- ...:

  Additional query parameters passed to the API, as for
  [`nva_search()`](https://capro.dev/nva/reference/nva_search.md).

## Value

A data frame with columns `url`, `title`, `publicationDate`, `type` and
`contributors`, as named by the API.

## Details

The whole result set is exported at once, up to 1000 records: this
endpoint ignores paging parameters, so there is no `results` or `from`
here. Narrow the search itself if you need fewer, and use
[`nva_search()`](https://capro.dev/nva/reference/nva_search.md) with
`next_results` if you need more than 1000.

## See also

[`nva_search()`](https://capro.dev/nva/reference/nva_search.md) for the
JSON search.

## Examples

``` r
nva_search_export(query = "hippocampus")
#> # A tibble: 921 × 5
#>    url                                  title publicationDate type  contributors
#>    <chr>                                <chr> <chr>           <chr> <chr>       
#>  1 https://api.nva.unit.no/publication… Proj… 2025-8-21       Acad… Friederike …
#>  2 https://api.nva.unit.no/publication… Comp… 2017            Acad… Menno Witte…
#>  3 https://api.nva.unit.no/publication… Neur… 2015            Degr… Charlotte B…
#>  4 https://api.nva.unit.no/publication… Redu… 2002            Acad… Kirsten G. …
#>  5 https://api.nva.unit.no/publication… The … 2021            Degr… Benjamin Du…
#>  6 https://api.nva.unit.no/publication… Kv1.… 2007            Acad… Ann-Sophie …
#>  7 https://api.nva.unit.no/publication… Bipo… 2010            Degr… Karianne Sæ…
#>  8 https://api.nva.unit.no/publication… An e… 2016            Acad… Lorena Deuk…
#>  9 https://api.nva.unit.no/publication… Spat… 2015            Degr… Chenglin Mi…
#> 10 https://api.nva.unit.no/publication… Neur… 2021            Acad… Joaquín Gon…
#> # ℹ 911 more rows
```
