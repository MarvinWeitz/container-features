#!/bin/bash
# Scenario test for 'cap-dev-stack' (npm 12, which blocks install scripts unless they are allowed).
set -e

source dev-container-features-test-lib

check "npm is version 12" bash -c "npm --version | grep '^12[.]'"
check "cds-dk can use SQLite" node -e "new (require('$(npm root -g)/@sap/cds-dk/node_modules/better-sqlite3'))(':memory:')"
check "mbt downloaded its program" bash -c "mbt --version | grep -F 1.2.30"
check "mta downloaded its program" bash -c "mta --version | grep -F 'MTA version'"

reportResults
