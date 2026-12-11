# Records the example cassettes in inst/_vcr. Run from the package root after
# deleting the cassettes to refresh; existing ones are replayed, not rewritten.
#
# vcr applies its filters only when writing a cassette, and running examples
# does not load any vcr configuration. Sourcing the test setup first applies
# the same credential and email filters the tests use, so neither ends up in
# the cassettes that ship with the package.
source("tests/testthat/setup.R")
devtools::run_examples(document = FALSE)
