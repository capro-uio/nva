# Get person preferences

Retrieve promoted publications and other preferences for a person.

## Usage

``` r
nva_person_preferences(person_uri)
```

## Arguments

- person_uri:

  Character. The full person URI (e.g.,
  `"https://api.nva.unit.no/cristin/person/12345"`). Will be URL-encoded
  automatically.

## Value

A list with person preferences.

## Examples

``` r
nva_person_preferences("https://api.nva.unit.no/cristin/person/12345")
#> $personId
#> [1] "https://api.nva.unit.no/cristin/person/12345"
#> 
#> $promotedPublications
#> list()
#> 
```
