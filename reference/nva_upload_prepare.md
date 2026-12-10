# Prepare a file upload part

Gets a presigned URL for uploading one part of a multi-part upload.

## Usage

``` r
nva_upload_prepare(publication_id, upload_id, key, body, part_number)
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

- body:

  Character. The file content for this part.

- part_number:

  Integer. The part number (1-indexed).

## Value

A list with the presigned upload URL.

## Details

Uploading the bytes is the caller's step: this function returns a
presigned S3 URL, and you `PUT` the part to it yourself. The `ETag` that
[`nva_upload_complete()`](https://capro.dev/nva/reference/nva_upload_complete.md)
needs is returned by that `PUT`, not by this function:

    prepared <- nva_upload_prepare(pub_id, upload_id, key, part, 1)
    resp <- httr2::request(prepared$url) |>
      httr2::req_method("PUT") |>
      httr2::req_body_file(path) |>
      httr2::req_perform()
    etag <- httr2::resp_header(resp, "etag")

## Note

Requires a customer/write-scoped API token. Standard external
credentials (web client) are not sufficient.

## See also

[`nva_upload_create()`](https://capro.dev/nva/reference/nva_upload_create.md),
[`nva_upload_complete()`](https://capro.dev/nva/reference/nva_upload_complete.md)

## Examples

``` r
if (FALSE) { # \dontrun{
nva_upload_prepare("pub-id", "upload-id", "key", "file-content", 1)
} # }
```
