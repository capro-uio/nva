# Search research projects

Searches the Cristin project register through NVA.

## Usage

``` r
nva_projects(query = NULL, participant = NULL, status = NULL, ...)
```

## Arguments

- query:

  Character. Free text search, matched against project titles.

- participant:

  Character. Cristin person identifier of a participant.

- status:

  Character. One of `"NOTSTARTED"`, `"ACTIVE"` or `"CONCLUDED"`.

- ...:

  Additional query parameters passed to the API (for example
  `institution`, `keyword`, `funding`, `project_manager`, `page`,
  `results`). Passing one the API does not recognise makes it reply with
  the full list of those it accepts.

## Value

An `nva_search_result` data frame with columns `cristin_id` (character),
`title` (character), `status` (character), `start_date` (character),
`end_date` (character) and `coordinating_institution` (character). The
total number of matches and the URL of the next page are attached as the
`total_hits` and `next_results` attributes.

## See also

[`nva_project()`](https://capro.dev/nva/reference/nva_project.md) to
retrieve one project,
[`nva_organization_projects()`](https://capro.dev/nva/reference/nva_organization_projects.md)
for an organization's projects.

## Examples

``` r
nva_projects(query = "brain", results = 5)
#> 1665 total hits, showing 5
#> # A tibble: 5 × 6
#>   cristin_id title             status start_date end_date coordinating_institu…¹
#>   <chr>      <chr>             <chr>  <chr>      <chr>    <chr>                 
#> 1 113        The Spatial Embe… CONCL… 2006-01-01 2009-12… Department of Geograp…
#> 2 1179456    Data collection … ACTIVE 2019-12-13 2028-12… Western Norway Univer…
#> 3 1232261    Developing Readi… CONCL… 2018-06-01 2021-05… Western Norway Univer…
#> 4 2039608    Body and Space M… CONCL… 2016-01-01 2025-12… The Oslo School of Ar…
#> 5 2040289    Virtue based eth… CONCL… 2018-01-01 2021-12… Vrije Universiteit Am…
#> # ℹ abbreviated name: ¹​coordinating_institution
```
