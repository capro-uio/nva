# Get a publication by identifier

Retrieves a single publication from NVA by its identifier.

## Usage

``` r
nva_publication(id)
```

## Arguments

- id:

  Character. The publication identifier.

## Value

An `nva_publication` object (S3-classed list).

## Examples

``` r
nva_publication("0198cc4a1cb3-62cd9b58-5e5f-48ca-87a7-aad47164250e")
#> 
#> ── Society for Neuroscience.Abstracts. (2009) ──────────────────────────────────
#> ID: 0198cc4a1cb3-62cd9b58-5e5f-48ca-87a7-aad47164250e
#> Year: 2009
#> Type: ReportResearch
#> Status: PUBLISHED
```
