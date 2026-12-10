# Create a new publication

Creates a new publication record in NVA.

## Usage

``` r
nva_publication_create(body)
```

## Arguments

- body:

  A list representing the publication data to create. See the NVA API
  documentation for required fields.

## Value

A list with the created publication data.

## Note

Requires a customer/write-scoped API token. Standard external
credentials (web client) are not sufficient.

## Examples

``` r
if (FALSE) { # \dontrun{
nva_publication_create(list(type = "AcademicArticle"))
} # }
```
