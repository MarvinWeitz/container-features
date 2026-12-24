#!/bin/bash
# Scenario test for 'cap-dev-stack' (pinned versions on Node.js 20, mta skipped).
set -e

source dev-container-features-test-lib

check "cds-dk has the pinned version" bash -c "cds --version | grep -F 9.9.8"
check "mbt has the pinned version" bash -c "mbt --version | grep -F 1.2.75"
check "mta is not installed" bash -c "! command -v mta"

reportResults
