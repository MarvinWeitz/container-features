#!/bin/bash
# Scenario test for 'typescript' (pinned typescript, tsx skipped).
set -e

source dev-container-features-test-lib

check "tsc has the pinned version" bash -c "tsc --version | grep -Fx 'Version 5.9.3'"
check "tsx is not installed" bash -c "! command -v tsx"

reportResults
