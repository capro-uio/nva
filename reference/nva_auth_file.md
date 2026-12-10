# Load NVA credentials from a SIKT JSON file

Reads a credentials JSON file (as provided by SIKT) and sets the
`NVA_CLIENT_ID`, `NVA_CLIENT_SECRET`, `NVA_API_ENV`, and `NVA_TOKEN_URL`
environment variables for the current R session.

## Usage

``` r
nva_auth_file(path)
```

## Arguments

- path:

  Path to the JSON credentials file. The file should contain `clientId`,
  `clientSecret`, and `tokenUrl` fields.

## Value

Invisible `TRUE`, called for its side effect of setting environment
variables.

## Examples

``` r
if (FALSE) { # \dontrun{
nva_auth_file("path/to/sikt-credentials.json")
} # }
```
