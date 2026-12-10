
<!-- README.md is generated from README.Rmd. Please edit that file -->

# nva <img src="man/figures/logo.png" align="right" alt="" width="138.5" />

<!-- badges: start -->

<!-- Add the CRAN status badge once the package is accepted; until then the
     CRAN URL is a dead link and fails the urlchecker gate:
     [![CRAN status](https://www.r-pkg.org/badges/version/nva)](https://CRAN.R-project.org/package=nva) -->

[![R-CMD-check](https://github.com/capro-uio/nva/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/capro-uio/nva/actions/workflows/R-CMD-check.yaml)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html)
[![Coverage](https://raw.githubusercontent.com/capro-uio/nva/coverage/badges/coverage.svg)](https://github.com/capro-uio/nva/actions/workflows/test-coverage.yaml)
<!-- badges: end -->

An R interface to the [Nasjonalt Vitenarkiv (NVA)](https://nva.sikt.no)
API — Norway’s national research archive, maintained by
[Sikt](https://sikt.no). Search publications, look up persons and
organizations, and interact with publication channels — all from R.

## Installation

Install the released version from CRAN:

``` r
install.packages("nva")
```

Or the development version from GitHub:

``` r
# install.packages("pak")
pak::pak("capro-uio/nva")
```

## Quick start

No credentials needed to read: searching and record lookups work on a
bare install. Results come back as data frames:

``` r
library(nva)

nva_search(query = "neuroscience", results = 5)
#> 4162 total hits, showing 5
#>                                          identifier
#> 1 0198cc4a1cb3-62cd9b58-5e5f-48ca-87a7-aad47164250e
#> 2 0198cc84d348-74251e76-6db3-442f-95e2-ec9492f1bd4b
#> 3 0198cc836740-1bca0fa1-9af0-45df-ad7a-c8323af5d4b9
#> 4 0198cc6225a7-14c4ae5c-1f77-45fc-9a40-49d1ee02780e
#> 5 0198cc8f68c9-d01ac78b-26bc-4dc2-b10a-db3e697f367f
#>                                                   title year
#> 1            Society for Neuroscience.Abstracts. (2009) 2009
#> 2             Enhancing precision in human neuroscience 2023
#> 3        International data governance for neuroscience 2021
#> 4               The Neuroscience Peer Review Consortium 2009
#> 5 openMINDS - flexible metadata models for neuroscience 2021
#>                       type    status
#> 1           ReportResearch PUBLISHED
#> 2 AcademicLiteratureReview PUBLISHED
#> 3          AcademicArticle PUBLISHED
#> 4            JournalLeader PUBLISHED
#> 5         ConferencePoster PUBLISHED

nva_person("1234")
#> 
#> ── Kjetil Elias Telle ──────────────────────────────────────────────────────────
#> Cristin ID: 1234
#> 
#> ── Active affiliations ──
#> 
#> • Director at 7502.9.0.0

nva_organization("185.90.0.0")
#> 
#> ── University of Oslo ──────────────────────────────────────────────────────────
#> Acronym: UIO
#> Cristin ID: 185.90.0.0
#> Country: NO
#> 43 sub-units
```

Credentials are only needed for creating publications, uploading files
and the institution-scoped endpoints — and to avoid throttling on heavy
use. See `vignette("nva-auth")` for setup details.

Any endpoint this package does not wrap is still reachable: `nva_req()`
returns a pre-configured [httr2](https://httr2.r-lib.org/) request with
the base URL, authentication and error handling already wired up. See
`vignette("nva-custom-queries")`.

## What the data looks like

The [package website](https://capro.dev/nva/) has an *Exploring the
archive* article working through publication trends, the API’s
server-side facets, and a co-authorship network built from the records a
search returns.

## Diagnostics

Something not working? `nva_sitrep()` checks your credentials, API
connectivity, and package configuration in one call.

``` r
nva_sitrep()
```
