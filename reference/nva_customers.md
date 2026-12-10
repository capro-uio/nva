# List institutions registered in NVA

Returns the institutions ("customers") that use NVA. The Cristin
identifier in the result is what
[`nva_search()`](https://capro.dev/nva/reference/nva_search.md)'s
`institution` filter and the organization functions expect, so this is
one way to find it.

## Usage

``` r
nva_customers()
```

## Value

An `nva_search_result` data frame with columns `identifier` (character,
the NVA customer UUID), `cristin_id` (character), `display_name`
(character), `sector` (character), `active` (logical) and
`nvi_institution` (logical).

## See also

[`nva_organizations()`](https://capro.dev/nva/reference/nva_organizations.md)
to search the organization register.

## Examples

``` r
nva_customers()
#> 170 total hits, showing 170
#> # A tibble: 170 × 6
#>    identifier              cristin_id display_name sector active nvi_institution
#>    <chr>                   <chr>      <chr>        <chr>  <lgl>  <lgl>          
#>  1 0ed57af7-b526-4bc6-946… 20606.0.0… Stiftelsen … ABM    TRUE   FALSE          
#>  2 05329411-0aa7-4c68-8cc… 1615.0.0.0 Høyskolen K… UHI    TRUE   TRUE           
#>  3 538e2016-bfc2-4110-803… 7520.0.0.0 NIOM - Nord… INSTI… TRUE   TRUE           
#>  4 b9bbbdc4-380b-4c12-9b7… 7463.0.0.0 NIFU Nordis… INSTI… TRUE   TRUE           
#>  5 a89b3a6f-ae9d-4298-841… 21339.0.0… Vigør rehab… HEALTH TRUE   TRUE           
#>  6 a5e89571-591c-40d7-85e… 2060.0.0.0 Tannhelsetj… HEALTH FALSE  FALSE          
#>  7 ca44c049-b141-47e3-989… 1959.0.0.0 Sykehuset T… HEALTH TRUE   TRUE           
#>  8 7c4c0aa0-dd35-4bee-9f0… 5818.0.0.0 Norsk barne… OTHER  TRUE   FALSE          
#>  9 de3c6727-8a17-4efa-b2d… 5923.0.0.0 Norges Bank  OTHER  TRUE   FALSE          
#> 10 9d0ab613-7ddc-4a2d-8d9… 1991.0.0.0 Sykehuset I… HEALTH TRUE   TRUE           
#> # ℹ 160 more rows
```
