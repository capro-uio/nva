# Get an organization by Cristin identifier

Retrieves a single organization record from NVA.

## Usage

``` r
nva_organization(id, version = NULL)
```

## Arguments

- id:

  Character. The Cristin organization identifier (e.g., `"185.90.0.0"`
  for University of Oslo).

- version:

  Character. API version string for the Accept header (e.g.,
  `"2023-05-26"`). If `NULL` (default), uses the default API version.

## Value

An `nva_organization` object (S3-classed list).

## Examples

``` r
nva_organization("185.90.0.0")
#> 
#> ── University of Oslo ──────────────────────────────────────────────────────────
#> Acronym: UIO
#> Cristin ID: 185.90.0.0
#> Country: NO
#> 43 sub-units
```
