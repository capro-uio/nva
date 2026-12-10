# Get a research project by Cristin identifier

Retrieves a single project record from NVA.

## Usage

``` r
nva_project(id)
```

## Arguments

- id:

  Character. The Cristin project identifier.

## Value

An `nva_project` object (S3-classed list).

## See also

[`nva_projects()`](https://capro.dev/nva/reference/nva_projects.md) to
search for projects.

## Examples

``` r
nva_project("113")
#> 
#> ── The Spatial Embeddedness of Foreign Direct Investment. Investigating the comp
#> Cristin ID: 113
#> Status: CONCLUDED
#> Period: 2006-01-01 to 2009-12-31
#> Coordinated by: Department of Geography
#> 3 participants
```
