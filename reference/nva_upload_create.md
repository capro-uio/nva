# Initiate a multi-part file upload

Starts a multi-part file upload for a publication. Returns an `uploadId`
and `key` needed for subsequent upload steps.

## Usage

``` r
nva_upload_create(publication_id, filename, size, mime_type)
```

## Arguments

- publication_id:

  Character. The publication identifier.

- filename:

  Character. Name of the file being uploaded.

- size:

  Integer. File size in bytes.

- mime_type:

  Character. MIME type of the file (e.g., `"application/pdf"`).

## Value

A list with `uploadId` and `key`.

## Note

Requires a customer/write-scoped API token. Standard external
credentials (web client) are not sufficient.

## Examples

``` r
if (FALSE) { # \dontrun{
nva_upload_create("pub-id-123", "paper.pdf", 1024, "application/pdf")
} # }
```
