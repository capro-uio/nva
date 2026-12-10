# Search publication channels

Finds journals, series and publishers in the NVA publication channels
registry.
[`nva_channel()`](https://capro.dev/nva/reference/nva_channel.md) needs
a channel identifier, and this is how you find one.

## Usage

``` r
nva_channels(
  query,
  type = c("serial-publication", "journal", "series", "publisher"),
  year = NULL,
  ...
)
```

## Arguments

- query:

  Character. Search term, matched against the channel name. Required.

- type:

  Character. Channel type to search: one of `"serial-publication"`
  (journals and series), `"journal"`, `"series"` or `"publisher"`.

- year:

  Character or integer. Restrict to a reporting year. The scientific
  level of a channel can change from year to year.

- ...:

  Additional query parameters passed to the API. This endpoint pages
  with `size` and `offset` rather than `results` and `from`.

## Value

An `nva_search_result` data frame with columns `identifier` (character),
`name` (character), `type` (character), `scientific_value` (character),
`print_issn` (character), `online_issn` (character) and `year`
(character). Series and publishers have no ISSNs, so those columns are
`NA` for them. The total number of matches and the URL of the next page
are attached as the `total_hits` and `next_results` attributes.

## See also

[`nva_channel()`](https://capro.dev/nva/reference/nva_channel.md) to
retrieve one channel once you have its identifier.

## Examples

``` r
nva_channels("Nature", year = 2025)
#> 149 total hits, showing 10
#> # A tibble: 10 × 7
#>    identifier          name  type  scientific_value print_issn online_issn year 
#>    <chr>               <chr> <chr> <chr>            <chr>      <chr>       <chr>
#>  1 C3C22B36-26AC-4503… Anna… Jour… LevelOne         0003-4339  1879-1840   2025 
#>  2 8CEB4287-2A31-4351… Ante… Jour… LevelZero        NA         1756-9575   2025 
#>  3 0B1DB50C-261D-40E3… Arch… Jour… LevelZero        0003-9306  1477-2825   2025 
#>  4 518F6802-FB39-48DB… Arch… Jour… Unassigned       0373-4897  NA          2025 
#>  5 7AB7075B-B90C-4B5F… Asia… Jour… Unassigned       NA         NA          2025 
#>  6 4428D16E-99DD-4296… Beli… Jour… LevelZero        1942-0617  1942-0625   2025 
#>  7 76D0B529-1BC6-49FB… Biod… Jour… LevelZero        2255-9728  NA          2025 
#>  8 17E4BC72-941F-467D… Bull… Jour… Unassigned       0240-8937  NA          2025 
#>  9 800CB9BE-CE0C-4AE4… Bull… Jour… Unassigned       NA         NA          2025 
#> 10 1D3A7363-5819-4F4F… Bull… Jour… Unassigned       0374-6429  NA          2025 
```
