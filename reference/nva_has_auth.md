# Check if NVA authentication is configured

Checks whether the environment variables `NVA_CLIENT_ID` and
`NVA_CLIENT_SECRET` are set.

## Usage

``` r
nva_has_auth()
```

## Value

Logical, `TRUE` if both credentials are available.

## Examples

``` r
nva_has_auth()
#> [1] FALSE
```
