
<!-- README.md is generated from README.Rmd. Please edit that file -->

# nva <img src="man/figures/logo.png" align="right" alt="" width="138.5" />

<!-- badges: start -->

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

Or install the development version from GitHub:

``` r
# install.packages("pak")
pak::pak("capro-uio/nva")
```

## Quick start

Most endpoints work without authentication. Search, look things up, get
results back as lists:

``` r
library(nva)

nva_search(query = "neuroscience", results = 5)

nva_person("1234")

nva_organization("185.90.0.0")
```

For write operations or to avoid throttling, you’ll need API
credentials. See `vignette("nva-auth")` for setup details.

## Diagnostics

Something not working? `nva_sitrep()` checks your credentials, API
connectivity, and package configuration in one call.

``` r
nva_sitrep()
```
