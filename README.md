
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

nva_person("1234")

nva_organization("185.90.0.0")
```

Credentials are only needed for creating publications, uploading files
and the institution-scoped endpoints — and to avoid throttling on heavy
use. See `vignette("nva-auth")` for setup details.

Any endpoint this package does not wrap is still reachable: `nva_req()`
returns a pre-configured [httr2](https://httr2.r-lib.org/) request with
the base URL, authentication and error handling already wired up. See
`vignette("nva-custom-queries")`.

## Diagnostics

Something not working? `nva_sitrep()` checks your credentials, API
connectivity, and package configuration in one call.

``` r
nva_sitrep()
```
