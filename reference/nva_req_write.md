# Build a base NVA API request for a write endpoint

Like [`nva_req()`](https://capro.dev/nva/reference/nva_req.md), but only
rate limiting (HTTP 429) is retried. httr2 also treats HTTP 503 as
transient, which is safe for a read and not for a write: a gateway that
returns 503 after the record was already created would duplicate it on
retry. Use this instead of
[`nva_req()`](https://capro.dev/nva/reference/nva_req.md) for any
request that is not safe to repeat.

## Usage

``` r
nva_req_write()
```

## Value

An `httr2_request` object.

## See also

[`nva_req()`](https://capro.dev/nva/reference/nva_req.md) for read
requests.

## Examples

``` r
nva_req_write()
#> <httr2_request>
#> GET https://api.nva.unit.no
#> Headers:
#> * Accept: "application/json"
#> Body: empty
#> Options:
#> * useragent: "nva/0.1.0 (https://github.com/capro-uio/nva)"
#> Policies:
#> * error_body             : <function>
#> * retry_max_tries        : 3
#> * retry_on_failure       : FALSE
#> * retry_is_transient     : <function>
#> * retry_failure_threshold: Inf
#> * retry_failure_timeout  : 30
#> * retry_realm            : "api.nva.unit.no"
```
