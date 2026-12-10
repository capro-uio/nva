# Complete a multi-part file upload

Finalizes the multi-part upload by providing part ETags, license, and
file metadata.

## Usage

``` r
nva_upload_complete(publication_id, upload_id, key, parts, license, file_type)
```

## Arguments

- publication_id:

  Character. The publication identifier.

- upload_id:

  Character. The upload ID from
  [`nva_upload_create()`](https://capro.dev/nva/reference/nva_upload_create.md).

- key:

  Character. The key from
  [`nva_upload_create()`](https://capro.dev/nva/reference/nva_upload_create.md).

- parts:

  A list of lists, each with `partNumber` and `eTag`. The `eTag` values
  come from the `ETag` response header of each part `PUT` you performed
  against the URLs from
  [`nva_upload_prepare()`](https://capro.dev/nva/reference/nva_upload_prepare.md).

- license:

  Character. License URI (e.g.,
  `"https://creativecommons.org/licenses/by/4.0"`).

- file_type:

  Character. One of `"PublishedFile"`, `"AcceptedFile"`, `"DraftFile"`.

## Value

A list with the completed upload response.

## Note

Requires a customer/write-scoped API token. Standard external
credentials (web client) are not sufficient.

## See also

[`nva_upload_prepare()`](https://capro.dev/nva/reference/nva_upload_prepare.md)

## Examples

``` r
if (FALSE) { # \dontrun{
parts <- list(list(partNumber = 1, eTag = "abc123"))
nva_upload_complete(
  "pub-id", "upload-id", "key", parts,
  "https://creativecommons.org/licenses/by/4.0", "PublishedFile"
)
} # }
```
