# Get a person by Cristin identifier

Retrieves a single person record from NVA.

## Usage

``` r
nva_person(id)
```

## Arguments

- id:

  Character. The Cristin person identifier.

## Value

An `nva_person` object (S3-classed list).

## Examples

``` r
nva_person("1234")
#> 
#> ── Kjetil Elias Telle ──────────────────────────────────────────────────────────
#> Cristin ID: 1234
#> 
#> ── Active affiliations ──
#> 
#> • Director at 7502.9.0.0
```
