# Searching and retrieving data

``` r

library(nva)
```

The NVA API covers publications, persons, organizations, and publication
channels. Each area has both search and single-record lookup functions.
The search functions return data frames, one row per hit; the
single-record lookups return the API’s nested list unchanged.

## Publications

### Searching

[`nva_search()`](https://capro.dev/nva/reference/nva_search.md) queries
the full publication index. The most common parameters are available as
named arguments; anything the API supports can be passed through `...`.

``` r

results <- nva_search(query = "neuroscience", results = 2)
results
#> 8023 total hits, showing 2
#>                                          identifier
#> 1 0198cc4a1cb3-62cd9b58-5e5f-48ca-87a7-aad47164250e
#> 2 0198cc84d348-74251e76-6db3-442f-95e2-ec9492f1bd4b
#>                                        title year                     type
#> 1 Society for Neuroscience.Abstracts. (2009) 2009           ReportResearch
#> 2  Enhancing precision in human neuroscience 2023 AcademicLiteratureReview
#>      status
#> 1 PUBLISHED
#> 2 PUBLISHED
```

The total number of matches across all pages is attached as an
attribute, and the columns are ordinary vectors:

``` r

attr(results, "total_hits")
#> [1] 8023
results$title
#> [1] "Society for Neuroscience.Abstracts. (2009)"
#> [2] "Enhancing precision in human neuroscience"
results$year
#> [1] 2009 2023
results$identifier
#> [1] "0198cc4a1cb3-62cd9b58-5e5f-48ca-87a7-aad47164250e"
#> [2] "0198cc84d348-74251e76-6db3-442f-95e2-ec9492f1bd4b"
```

### Filtering

Named arguments cover common filters. Combine them to narrow your
search:

``` r

nva_search(
  title = "brain imaging",
  institution = "185.90.0.0",
  published_since = "2020",
  results = 10
)
```

The `...` argument passes anything else the API accepts — `funding`,
`isbn`, `issn`, `journal`, `sort`, `sortOrder`, and so on.

### Pagination

Use `from` to page through results:

``` r

page1 <- nva_search(query = "neuroscience", results = 10, from = 0)
page2 <- nva_search(query = "neuroscience", results = 10, from = 10)
```

### Single publication

When you have an identifier, go straight to it:

``` r

pub <- nva_publication("0198cc4a1cb3-62cd9b58-5e5f-48ca-87a7-aad47164250e")
pub
#> 
#> ── Society for Neuroscience.Abstracts. (2009) ──────────────────────────────────
#> ID: 0198cc4a1cb3-62cd9b58-5e5f-48ca-87a7-aad47164250e
#> Year: 2009
#> Type: ReportResearch
#> Status: PUBLISHED

pub$entityDescription$mainTitle
#> [1] "Society for Neuroscience.Abstracts. (2009)"
pub$status
#> [1] "PUBLISHED"
```

## Persons

### Searching

Search by name, organization, or both:

``` r

persons <- nva_persons(name = "Mowinckel")
persons
#> 20 total hits, showing 5
#>   cristin_id                first_name last_name verified
#> 1    1314868 Christine Marie Mowinckel      Fagg     TRUE
#> 2      51381         Joachim Mowinckel    Keyser     TRUE
#> 3     757779                 Ann Storm Mowinckel     TRUE
#> 4     420242          Athanasia Monika Mowinckel     TRUE
#> 5      16578           Caroline Christ Mowinckel     TRUE

attr(persons, "total_hits")
#> [1] 20
persons$cristin_id
#> [1] "1314868" "51381"   "757779"  "420242"  "16578"
```

### Single person

Look up a specific person by their Cristin identifier:

``` r

person <- nva_person("1234")
person
#> 
#> ── Kjetil Elias Telle ──────────────────────────────────────────────────────────
#> Cristin ID: 1234
#> 
#> ── Active affiliations ──
#> 
#> • Director at 7502.9.0.0
```

Single records print a formatted summary. The underlying object is the
API’s own nested list, so anything the API returns is still reachable:

``` r

person$names
#> [[1]]
#> [[1]]$type
#> [1] "LastName"
#> 
#> [[1]]$value
#> [1] "Telle"
#> 
#> 
#> [[2]]
#> [[2]]$type
#> [1] "FirstName"
#> 
#> [[2]]$value
#> [1] "Kjetil Elias"
length(person$affiliations)
#> [1] 4
```

### Person preferences

Researchers can promote selected publications on their NVA profile.
[`nva_person_preferences()`](https://capro.dev/nva/reference/nva_person_preferences.md)
returns those choices, and takes the full person URI rather than the
bare identifier:

``` r

nva_person_preferences(
  file.path(nva_base_url(), "cristin", "person", person$identifiers[[1]]$value)
)
#> $personId
#> [1] "https://api.nva.unit.no/cristin/person/1234"
#> 
#> $promotedPublications
#> list()
```

## Organizations

### Searching

Search by name, with control over how deep into the organizational tree
you go. Note that the API matches a single term:
`query = "Psykologisk institutt"` returns nothing, while
`query = "Psykologisk"` finds the units.

``` r

orgs <- nva_organizations(query = "Oslo")
orgs
#> 59 total hits, showing 5
#>       cristin_id                          name_nb name_en    acronym
#> 1 11220011.0.0.0      Oslo Region European Office    <NA> OSLOREGION
#> 2     1126.0.0.0          Folkeuniversitetet Oslo    <NA>     FUOSLO
#> 3 11905701.0.0.0        Embassy of Greece in Oslo    <NA>  EMBGREECE
#> 4     1502.0.0.0 Betanien sykepleierhøgskole Oslo    <NA>   BETANIEN
#> 5     1552.0.0.0               Oslo lærerhøgskole    <NA>        OLH

orgs$name_nb
#> [1] "Oslo Region European Office"      "Folkeuniversitetet Oslo"         
#> [3] "Embassy of Greece in Oslo"        "Betanien sykepleierhøgskole Oslo"
#> [5] "Oslo lærerhøgskole"
orgs$acronym
#> [1] "OSLOREGION" "FUOSLO"     "EMBGREECE"  "BETANIEN"   "OLH"
```

The `depth` argument controls what you get back — `"top"` (default)
returns top-level organizations only, `"full"` includes the complete
sub-unit hierarchy.

### Single organization

Fetch a specific organization by its Cristin identifier:

``` r

uio <- nva_organization("185.90.0.0")
uio
#> 
#> ── University of Oslo ──────────────────────────────────────────────────────────
#> Acronym: UIO
#> Cristin ID: 185.90.0.0
#> Country: NO
#> 43 sub-units

uio$labels
#> $en
#> [1] "University of Oslo"
#> 
#> $nb
#> [1] "Universitetet i Oslo"
length(uio$hasPart)
#> [1] 43
```

The `185.90.0.0` identifier corresponds to the University of Oslo — with
16 faculties and sub-units in its `hasPart` list.

## Publication channels

Look up journals, series, or publishers from the Norwegian publication
channel registry:

``` r

journal <- nva_channel(
  "serial-publication",
  "D5C4192C-D093-40B6-8B49-4A0668707D6B",
  2025
)
journal$name
#> [1] "Mathematical proceedings of the Cambridge Philosophical Society (Print)"
journal$printIssn
#> [1] "0305-0041"
journal$scientificValue
#> [1] "LevelOne"
```

The `scientificValue` field reflects the Norwegian scientific
publication level — `"LevelOne"` or `"LevelTwo"`.

## Working with results

The search functions
([`nva_search()`](https://capro.dev/nva/reference/nva_search.md),
[`nva_persons()`](https://capro.dev/nva/reference/nva_persons.md),
[`nva_organizations()`](https://capro.dev/nva/reference/nva_organizations.md),
[`nva_organization_persons()`](https://capro.dev/nva/reference/nva_organization_persons.md))
return a data frame of the fields most people need, with `total_hits`
and `next_results` attached as attributes for pagination. If tibble is
loaded they print as tibbles; otherwise they print as plain data frames.

``` r

results <- nva_search(query = "climate", results = 50)

results$title
attr(results, "total_hits")
attr(results, "next_results")
```

The single-record lookups
([`nva_publication()`](https://capro.dev/nva/reference/nva_publication.md),
[`nva_person()`](https://capro.dev/nva/reference/nva_person.md),
[`nva_organization()`](https://capro.dev/nva/reference/nva_organization.md),
[`nva_channel()`](https://capro.dev/nva/reference/nva_channel.md))
return the API’s nested list unchanged, so anything the API exposes is
reachable even when it has no column in the search result. For reshaping
those, consider [`purrr::map()`](https://purrr.tidyverse.org/) or
[`tidyr::unnest()`](https://tidyr.tidyverse.org/).
