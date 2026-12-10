# Build a base NVA API request

Creates an
[httr2::request](https://httr2.r-lib.org/reference/request.html)
pre-configured with the correct base URL, authentication, user agent,
retries and error handling. Use this as a starting point for API calls
not covered by another function in this package; see
[`vignette("nva-custom-queries")`](https://capro.dev/nva/articles/nva-custom-queries.md).

## Usage

``` r
nva_req()
```

## Value

An `httr2_request` object.

## Details

Identifiers interpolated into the path must be percent-encoded with
`utils::URLencode(id, reserved = TRUE)`, because
[`httr2::req_url_path_append()`](https://httr2.r-lib.org/reference/req_url.html)
does not escape its arguments: an identifier containing `#` would
otherwise silently truncate the path and fetch a different record.

## See also

[`nva_req_write()`](https://capro.dev/nva/reference/nva_req_write.md)
for requests that are not safe to retry.

## Examples

``` r
nva_req()
#> <httr2_request>
#> GET https://api.nva.unit.no
#> Headers:
#> * Accept: "application/json"
#> Body: empty
#> Options:
#> * useragent: "nva/0.1.0 (https://github.com/capro-uio/nva)"
#> Policies:
#> * retry_max_tries        : 3
#> * retry_on_failure       : FALSE
#> * retry_failure_threshold: Inf
#> * retry_failure_timeout  : 30
#> * retry_realm            : "api.nva.unit.no"
#> * error_body             : <function>
```
