# Get a presigned download link for a publication file

Get a presigned download link for a publication file

## Usage

``` r
nva_publication_filelink(publication_id, file_id)
```

## Arguments

- publication_id:

  Character. The publication identifier.

- file_id:

  Character. The file identifier.

## Value

A list with `id` (S3 presigned URL) and `alias` (friendly download URL).

## Note

Requires a customer/write-scoped API token. Standard external
credentials (web client) are not sufficient.

## Examples

``` r
if (FALSE) { # \dontrun{
nva_publication_filelink("pub-id-123", "file-id-456")
} # }
```
