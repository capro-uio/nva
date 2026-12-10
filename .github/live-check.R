# Live smoke test against the real NVA API. Fails loudly so CI goes red when
# Sikt changes the API or the credentials stop working.
library(nva)

cat(
  "Instance:",
  Sys.getenv("NVA_API_ENV", "production"),
  "- base url:",
  nva_base_url(),
  "\n"
)

stopifnot("credentials are not set" = nva_has_auth())

nva_sitrep()

check <- function(label, expr, ok) {
  res <- tryCatch(
    expr,
    error = function(e) {
      stop(
        "live check errored: ",
        label,
        ": ",
        conditionMessage(e),
        call. = FALSE
      )
    }
  )
  if (!isTRUE(ok(res))) {
    stop("live check failed: ", label, call. = FALSE)
  }
  cat("ok:", label, "\n")
  res
}

searched <- check(
  "search publications",
  nva_search(query = "brain", results = 5),
  function(x) nrow(x) == 5 && !anyNA(x$identifier)
)

check(
  "publication by identifier",
  nva_publication(searched$identifier[1]),
  function(x) inherits(x, "nva_publication") && !is.null(x$identifier)
)

persons <- check(
  "person search",
  nva_persons(name = "Hansen", results = 5),
  function(x) nrow(x) > 0 && !anyNA(x$cristin_id)
)

check(
  "person by identifier",
  nva_person(persons$cristin_id[1]),
  function(x) inherits(x, "nva_person") && length(x$names) > 0
)

check(
  "person preferences",
  nva_person_preferences(
    file.path(nva_base_url(), "cristin", "person", persons$cristin_id[1])
  ),
  function(x) !is.null(x$personId)
)

check(
  "organization search",
  nva_organizations(query = "Oslo"),
  function(x) nrow(x) > 0 && !anyNA(x$cristin_id)
)

check(
  "organization by identifier",
  nva_organization("185.90.0.0"),
  function(x) inherits(x, "nva_organization") && identical(x$acronym, "UIO")
)

check(
  "organization persons",
  nva_organization_persons("185.90.0.0", results = 2),
  function(x) nrow(x) == 2 && !anyNA(x$cristin_id)
)

# The test instance reports a total for the channel registry but serves no
# records, so only production can be asked for rows. Both are still checked
# for a well-formed, parseable response.
expect_rows <- Sys.getenv("NVA_API_ENV", "production") != "test"

channels <- check(
  "channel search",
  nva_channels("Nature", year = 2025, size = 5),
  function(x) {
    ok <- identical(
      names(x),
      c(
        "identifier",
        "name",
        "type",
        "scientific_value",
        "print_issn",
        "online_issn",
        "year"
      )
    )
    if (expect_rows) ok && nrow(x) == 5 && !anyNA(x$identifier) else ok
  }
)

if (expect_rows) {
  check(
    "channel by identifier found through search",
    nva_channel("serial-publication", channels$identifier[1], 2025),
    function(x) !is.null(x$name) && !is.null(x$scientificValue)
  )
} else {
  cat("skip: channel by identifier (test instance serves no channel records)\n")
}

check(
  "publication channel",
  nva_channel(
    "serial-publication",
    "D5C4192C-D093-40B6-8B49-4A0668707D6B",
    2025
  ),
  function(x) !is.null(x$scientificValue)
)

# The nva-custom-queries vignette documents reaching unwrapped endpoints with
# nva_req(). Its chunks are eval: false, so this is what stops that pattern
# rotting: a stale example previously documented an endpoint no bearer token
# can reach.
page <- check(
  "custom query via nva_req",
  nva_req() |>
    httr2::req_url_path_append("cristin", "project") |>
    httr2::req_url_query(title = "brain", results = 2) |>
    httr2::req_perform() |>
    httr2::resp_body_json(),
  function(x) length(x$hits) == 2 && x$size > 0 && !is.null(x$nextResults)
)

check(
  "following nextResults with req_url keeps auth",
  nva_req() |>
    httr2::req_url(page$nextResults) |>
    httr2::req_perform() |>
    httr2::resp_body_json(),
  function(x) {
    length(x$hits) == 2 &&
      length(intersect(
        vapply(x$hits, function(h) h$id, character(1)),
        vapply(page$hits, function(h) h$id, character(1))
      )) ==
        0
  }
)

projects <- check(
  "project search",
  nva_projects(query = "brain", results = 5),
  function(x) nrow(x) == 5 && !anyNA(x$cristin_id) && !anyNA(x$title)
)

check(
  "project by identifier found through search",
  nva_project(projects$cristin_id[1]),
  function(x) inherits(x, "nva_project") && !is.null(x$title)
)

check(
  "organization projects",
  nva_organization_projects("185.90.0.0", results = 3),
  function(x) nrow(x) == 3 && !anyNA(x$cristin_id)
)

check(
  "customer list",
  nva_customers(),
  function(x) nrow(x) > 100 && !anyNA(x$cristin_id) && is.logical(x$active)
)

check(
  "csv export",
  nva_search_export(query = "hippocampus"),
  function(x) {
    nrow(x) > 0 &&
      identical(
        names(x),
        c("url", "title", "publicationDate", "type", "contributors")
      )
  }
)

cat("Live check passed for", Sys.getenv("NVA_API_ENV", "production"), "\n")
