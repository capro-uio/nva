# Exploring the archive

NVA holds the published output of Norwegian research, which makes it a
good source for questions about what gets published, by whom, and where.
This article works through a few of them.

Everything here runs against the live API with no credentials, so the
numbers change as the archive grows — they were current when this page
was last built.

> This article uses **ggplot2**, **dplyr** and **igraph** for the
> figures. They are not dependencies of nva: the package returns plain
> data frames and lists, so you can use whatever you already have.
> Install them yourself to follow along.

``` r

library(nva)
library(ggplot2)
library(dplyr)
library(igraph)

theme_set(theme_minimal(base_size = 12))
accent <- "#4F4A9B"

topic <- "hippocampus"
```

## How much is there, and when was it published?

A search result carries the total number of matches as an attribute, so
you can get a count without downloading anything. Asking for one result
per year is enough to build a time series.

Note the parameter: `publication_year` is the year the work came out.
`published_since` is a different thing — the date the record entered
NVA.

``` r

years <- 1995:2025

per_year <- data.frame(
  year = years,
  n = vapply(years, function(y) {
    hits <- nva_search(query = topic, results = 1, publication_year = y)
    as.integer(attr(hits, "total_hits"))
  }, integer(1))
)

ggplot(per_year, aes(year, n)) +
  geom_col(fill = accent) +
  labs(
    title = paste0("Publications mentioning '", topic, "'"),
    subtitle = "Records in NVA, by year of publication",
    x = NULL, y = "Publications"
  )
```

![](exploring-the-archive_files/figure-html/by-year-1.png)

## What kind of output is it?

The API will summarise a result set for you rather than making you
download and tally it. Pass `aggregation = "all"` and the response
carries facet counts alongside the hits.

[`nva_search()`](https://capro.dev/nva/reference/nva_search.md) returns
a data frame of hits, so to reach the facets go through
[`nva_req()`](https://capro.dev/nva/reference/nva_req.md) — the same
request builder the package uses internally.

``` r

library(httr2)

facets <- nva_req() |>
  req_url_path_append("search", "resources") |>
  req_url_query(query = topic, results = 1, aggregation = "all") |>
  req_perform() |>
  resp_body_json() |>
  _$aggregations

names(facets)
#>  [1] "license"              "contributor"          "journal"             
#>  [4] "series"               "publisher"            "files"               
#>  [7] "type"                 "fundingSource"        "scientificIndex"     
#> [10] "topLevelOrganization"
```

Each facet is a list of buckets with a label and a count, which flattens
into a data frame:

``` r

facet_df <- function(buckets, n = 10) {
  data.frame(
    label = vapply(buckets, function(b) b$labels$en %||% b$key, character(1)),
    n = vapply(buckets, function(b) as.integer(b$count), integer(1))
  ) |>
    arrange(desc(n)) |>
    head(n)
}

facet_df(facets$type) |>
  ggplot(aes(n, reorder(label, n))) +
  geom_col(fill = accent) +
  labs(
    title = "Types of output",
    subtitle = paste0("Records matching '", topic, "'"),
    x = "Publications", y = NULL
  )
```

![](exploring-the-archive_files/figure-html/facet-helper-1.png)

Journal articles dominate, but the archive also holds theses, conference
contributions and book chapters — which is the point of a national
archive rather than a bibliographic index.

## Who publishes it, and where do they work?

The same response gives the most frequent contributors and the
institutions they belong to. Two facets, no extra requests.

``` r

facet_df(facets$contributor, 12) |>
  ggplot(aes(n, reorder(label, n))) +
  geom_col(fill = accent) +
  labs(
    title = "Most frequent contributors",
    subtitle = paste0("Records matching '", topic, "'"),
    x = "Publications", y = NULL
  )
```

![](exploring-the-archive_files/figure-html/people-1.png)

``` r

facet_df(facets$topLevelOrganization, 10) |>
  ggplot(aes(n, reorder(label, n))) +
  geom_col(fill = accent) +
  labs(
    title = "Institutions",
    subtitle = "Top-level organisation on the record",
    x = "Publications", y = NULL
  )
```

![](exploring-the-archive_files/figure-html/institutions-1.png)

## Who writes with whom?

Facets count contributors one at a time, so they cannot tell you who
collaborates. That needs the full record for each publication, where the
contributor list lives.

The search data frame deliberately carries only a few columns, so fetch
the records it identified:

``` r

articles <- nva_search(
  query = topic,
  category = "AcademicArticle",
  results = 60
)

records <- lapply(articles$identifier, function(id) {
  nva_req() |>
    req_url_path_append("publication", id) |>
    req_perform() |>
    resp_body_json()
})

authors <- lapply(records, function(rec) {
  people <- vapply(
    rec$entityDescription$contributors,
    function(contributor) contributor$identity$name %||% NA_character_,
    character(1)
  )
  unique(people[!is.na(people)])
})

data.frame(
  publications = length(authors),
  authors = length(unique(unlist(authors))),
  median_per_paper = median(lengths(authors))
)
#>   publications authors median_per_paper
#> 1           60     336                6
```

Every pair of authors on the same paper is an edge. Counting how often
each pair appears gives a weighted co-authorship network.

``` r

pairs <- do.call(rbind, lapply(authors[lengths(authors) > 1], function(people) {
  as.data.frame(t(combn(sort(people), 2)), stringsAsFactors = FALSE)
}))
names(pairs) <- c("from", "to")

edges <- pairs |>
  count(from, to, name = "weight")

g <- graph_from_data_frame(edges, directed = FALSE)

# keep the largest connected component, so the plot shows a network
# rather than a scatter of isolated pairs
comp <- components(g)
g <- induced_subgraph(g, comp$membership == which.max(comp$csize))

set.seed(42)
layout <- as.data.frame(layout_with_fr(g))
names(layout) <- c("x", "y")
layout$author <- V(g)$name
layout$papers <- degree(g)

segments <- as.data.frame(as_edgelist(g), stringsAsFactors = FALSE)
names(segments) <- c("from", "to")
segments <- segments |>
  left_join(layout, by = c("from" = "author")) |>
  left_join(layout, by = c("to" = "author"), suffix = c("", "end"))

ggplot() +
  geom_segment(
    data = segments,
    aes(x = x, y = y, xend = xend, yend = yend),
    colour = "grey80", linewidth = 0.3
  ) +
  geom_point(
    data = layout,
    aes(x, y, size = papers),
    colour = accent, alpha = 0.8
  ) +
  geom_text(
    # only the best-connected few, and check_overlap drops any label that
    # would collide -- a dense cluster is otherwise an unreadable pile
    data = head(layout[order(-layout$papers), ], 8),
    aes(x, y, label = author),
    size = 3.2, vjust = -1.3, colour = "grey20", check_overlap = TRUE
  ) +
  scale_size_area(max_size = 9) +
  labs(
    title = "Co-authorship network",
    subtitle = paste0(
      "Largest connected component, from ", length(authors),
      " articles matching '", topic, "'"
    ),
    size = "Co-authors"
  ) +
  theme_void(base_size = 12) +
  theme(legend.position = "bottom")
```

![](exploring-the-archive_files/figure-html/network-1.png)

Clusters are research groups: people who repeatedly appear on each
other’s papers. The labelled nodes are the eight with the most
co-authors.

## Where the money comes from

Funding is a facet too, so this is one more request on the response you
already have.

``` r

facet_df(facets$fundingSource, 8) |>
  ggplot(aes(n, reorder(label, n))) +
  geom_col(fill = accent) +
  labs(
    title = "Funding sources",
    subtitle = paste0("Records matching '", topic, "'"),
    x = "Publications", y = NULL
  )
```

![](exploring-the-archive_files/figure-html/funding-1.png)

## Taking it further

Every figure here is the same two moves: a search for the records, and
either a facet on the response or a fetch of the full record for what
the facet cannot tell you.

Change `topic` at the top to ask about something else, swap `query` for
`contributor_name` or `institution` to scope it to a person or a
university, or filter by `journal`, `funding_source` or `instance_type`.
The search endpoint takes about 145 parameters; pass one it does not
know and it replies with the full list of the ones it does.

[`vignette("nva-custom-queries")`](https://capro.dev/nva/articles/nva-custom-queries.md)
covers the request builder used here in more detail, including
pagination and reaching endpoints the package does not wrap.
