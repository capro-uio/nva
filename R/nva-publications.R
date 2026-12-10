#' Get a publication by identifier
#'
#' Retrieves a single publication from NVA by its identifier.
#'
#' @param id Character. The publication identifier.
#' @return An `nva_publication` object (S3-classed list).
#' @export
#' @examplesIf requireNamespace("vcr", quietly = TRUE)
#' \dontshow{vcr::insert_example_cassette("nva-publication", package = "nva")}
#' nva_publication("0198cc4a1cb3-62cd9b58-5e5f-48ca-87a7-aad47164250e")
#' \dontshow{vcr::eject_cassette()}
nva_publication <- function(id) {
  res <- nva_req() |>
    httr2::req_url_path_append("publication", path_segment(id)) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
  new_nva_publication(res)
}

#' Create a new publication
#'
#' Creates a new publication record in NVA.
#'
#' @note Requires a customer/write-scoped API token.
#' Standard external credentials (web client) are not sufficient.
#'
#' @param body A list representing the publication data to create.
#'   See the NVA API documentation for required fields.
#' @return A list with the created publication data.
#' @export
#' @examples
#' \dontrun{
#' nva_publication_create(list(type = "AcademicArticle"))
#' }
nva_publication_create <- function(body) {
  nva_req_write() |>
    httr2::req_url_path_append("publication") |>
    httr2::req_method("POST") |>
    httr2::req_body_json(body) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
}

#' Get a presigned download link for a publication file
#'
#' @note Requires a customer/write-scoped API token.
#' Standard external credentials (web client) are not sufficient.
#'
#' @param publication_id Character. The publication identifier.
#' @param file_id Character. The file identifier.
#' @return A list with `id` (S3 presigned URL) and `alias`
#'   (friendly download URL).
#' @export
#' @examples
#' \dontrun{
#' nva_publication_filelink("pub-id-123", "file-id-456")
#' }
nva_publication_filelink <- function(publication_id, file_id) {
  nva_req() |>
    httr2::req_url_path_append(
      "publication",
      path_segment(publication_id),
      "filelink",
      path_segment(file_id)
    ) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
}

#' Initiate a multi-part file upload
#'
#' Starts a multi-part file upload for a publication.
#' Returns an `uploadId` and `key` needed for subsequent upload steps.
#'
#' @note Requires a customer/write-scoped API token.
#' Standard external credentials (web client) are not sufficient.
#'
#' @param publication_id Character. The publication identifier.
#' @param filename Character. Name of the file being uploaded.
#' @param size Integer. File size in bytes.
#' @param mime_type Character. MIME type of the file
#'   (e.g., `"application/pdf"`).
#' @return A list with `uploadId` and `key`.
#' @export
#' @examples
#' \dontrun{
#' nva_upload_create("pub-id-123", "paper.pdf", 1024, "application/pdf")
#' }
nva_upload_create <- function(publication_id, filename, size, mime_type) {
  body <- list(
    filename = filename,
    size = size,
    mimeType = mime_type
  )
  nva_req_write() |>
    httr2::req_url_path_append(
      "publication",
      path_segment(publication_id),
      "file-upload",
      "create"
    ) |>
    httr2::req_method("POST") |>
    httr2::req_body_json(body) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
}

#' Prepare a file upload part
#'
#' Gets a presigned URL for uploading one part of a multi-part upload.
#'
#' @note Requires a customer/write-scoped API token.
#' Standard external credentials (web client) are not sufficient.
#'
#' @param publication_id Character. The publication identifier.
#' @param upload_id Character. The upload ID from [nva_upload_create()].
#' @param key Character. The key from [nva_upload_create()].
#' @param body Character. The file content for this part.
#' @param part_number Integer. The part number (1-indexed).
#' @return A list with the presigned upload URL.
#' @details
#' Uploading the bytes is the caller's step: this function returns a presigned
#' S3 URL, and you `PUT` the part to it yourself. The `ETag` that
#' [nva_upload_complete()] needs is returned by that `PUT`, not by this
#' function:
#'
#' ```r
#' prepared <- nva_upload_prepare(pub_id, upload_id, key, part, 1)
#' resp <- httr2::request(prepared$url) |>
#'   httr2::req_method("PUT") |>
#'   httr2::req_body_file(path) |>
#'   httr2::req_perform()
#' etag <- httr2::resp_header(resp, "etag")
#' ```
#' @seealso [nva_upload_create()], [nva_upload_complete()]
#' @export
#' @examples
#' \dontrun{
#' nva_upload_prepare("pub-id", "upload-id", "key", "file-content", 1)
#' }
nva_upload_prepare <- function(
  publication_id,
  upload_id,
  key,
  body,
  part_number
) {
  req_body <- list(
    uploadId = upload_id,
    key = key,
    body = body,
    number = part_number
  )
  nva_req_write() |>
    httr2::req_url_path_append(
      "publication",
      path_segment(publication_id),
      "file-upload",
      "prepare"
    ) |>
    httr2::req_method("POST") |>
    httr2::req_body_json(req_body) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
}

#' Complete a multi-part file upload
#'
#' Finalizes the multi-part upload by providing part ETags,
#' license, and file metadata.
#'
#' @note Requires a customer/write-scoped API token.
#' Standard external credentials (web client) are not sufficient.
#'
#' @param publication_id Character. The publication identifier.
#' @param upload_id Character. The upload ID from [nva_upload_create()].
#' @param key Character. The key from [nva_upload_create()].
#' @param parts A list of lists, each with `partNumber` and `eTag`. The
#'   `eTag` values come from the `ETag` response header of each part `PUT`
#'   you performed against the URLs from [nva_upload_prepare()].
#' @param license Character. License URI (e.g.,
#'   `"https://creativecommons.org/licenses/by/4.0"`).
#' @param file_type Character. One of `"PublishedFile"`,
#'   `"AcceptedFile"`, `"DraftFile"`.
#' @return A list with the completed upload response.
#' @seealso [nva_upload_prepare()]
#' @export
#' @examples
#' \dontrun{
#' parts <- list(list(partNumber = 1, eTag = "abc123"))
#' nva_upload_complete(
#'   "pub-id", "upload-id", "key", parts,
#'   "https://creativecommons.org/licenses/by/4.0", "PublishedFile"
#' )
#' }
nva_upload_complete <- function(
  publication_id,
  upload_id,
  key,
  parts,
  license,
  file_type
) {
  body <- list(
    uploadId = upload_id,
    key = key,
    parts = parts,
    license = license,
    fileType = file_type
  )
  nva_req_write() |>
    httr2::req_url_path_append(
      "publication",
      path_segment(publication_id),
      "file-upload",
      "complete"
    ) |>
    httr2::req_method("POST") |>
    httr2::req_body_json(body) |>
    httr2::req_perform() |>
    httr2::resp_body_json()
}

#' @noRd
new_nva_publication <- function(x) {
  structure(x, class = c("nva_publication", "list"))
}

#' @export
print.nva_publication <- function(x, ...) {
  title <- x$entityDescription$mainTitle %||% "Untitled"
  cli::cli_h1("{title}")
  cli::cli_text("ID: {x$identifier}")
  year <- x$entityDescription$publicationDate$year
  pub_type <- x$entityDescription$reference$publicationInstance$type
  if (!is.null(year)) {
    cli::cli_text("Year: {year}")
  }
  if (!is.null(pub_type)) {
    cli::cli_text("Type: {pub_type}")
  }
  if (!is.null(x$status)) {
    cli::cli_text("Status: {x$status}")
  }
  contribs <- x$entityDescription$contributors
  if (length(contribs) > 0) {
    contributors <- vapply(
      contribs,
      function(contrib) contrib$identity$name %||% "Unknown",
      character(1)
    )
    if (length(contributors) > 5) {
      contributors <- c(
        contributors[1:5],
        paste0("... and ", length(contributors) - 5, " more")
      )
    }
    cli::cli_text("Contributors: {paste(contributors, collapse = ', ')}")
  }
  invisible(x)
}

#' @noRd
publications_to_df <- function(hits) {
  ret <- data.frame(
    identifier = vapply(
      hits,
      function(h) h$identifier %||% NA_character_,
      character(1)
    ),
    title = vapply(
      hits,
      function(h) h$entityDescription$mainTitle %||% NA_character_,
      character(1)
    ),
    year = vapply(
      hits,
      function(h) {
        suppressWarnings(
          as.integer(as_scalar_chr(h$entityDescription$publicationDate$year))
        )
      },
      integer(1)
    ),
    type = vapply(
      hits,
      function(h) {
        h$entityDescription$reference$publicationInstance$type %||%
          NA_character_
      },
      character(1)
    ),
    status = vapply(
      hits,
      function(h) h$status %||% NA_character_,
      character(1)
    ),
    stringsAsFactors = FALSE
  )
  ret
}
