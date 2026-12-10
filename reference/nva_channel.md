# Look up a publication channel

Retrieve information about a journal, series, or publisher from the NVA
publication channels registry.

## Usage

``` r
nva_channel(
  type = c("serial-publication", "journal", "series", "publisher"),
  id,
  year
)
```

## Arguments

- type:

  Character. Channel type: one of `"serial-publication"` (journals and
  series), `"journal"`, `"series"` or `"publisher"`.

- id:

  Character. The channel UUID.

- year:

  Character or integer. The reporting year.

## Value

A list with channel data (name, scientificValue, ISSN, etc.).

## See also

[`nva_channels()`](https://capro.dev/nva/reference/nva_channels.md) to
find a channel's identifier by name.

## Examples

``` r
nva_channel(
  "serial-publication",
  "D5C4192C-D093-40B6-8B49-4A0668707D6B",
  2025
)
#> $id
#> [1] "https://api.nva.unit.no/publication-channels-v2/serial-publication/D5C4192C-D093-40B6-8B49-4A0668707D6B/2025"
#> 
#> $identifier
#> [1] "D5C4192C-D093-40B6-8B49-4A0668707D6B"
#> 
#> $name
#> [1] "Mathematical proceedings of the Cambridge Philosophical Society (Print)"
#> 
#> $onlineIssn
#> [1] "1469-8064"
#> 
#> $printIssn
#> [1] "0305-0041"
#> 
#> $scientificValue
#> [1] "LevelOne"
#> 
#> $sameAs
#> [1] "https://kanalregister.hkdir.no/publiseringskanaler/info/tidsskrift?pid=D5C4192C-D093-40B6-8B49-4A0668707D6B"
#> 
#> $type
#> [1] "Journal"
#> 
#> $year
#> [1] "2025"
#> 
#> $`@context`
#> [1] "https://bibsysdev.github.io/src/publication-channel/channel-context.json"
#> 
```
