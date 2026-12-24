#!/bin/bash
# Scenario test for 'fiori-dev-stack' (pinned generator-fiori, yo skipped).
set -e

source dev-container-features-test-lib

check "generator-fiori has the pinned version" bash -c "npm ls -g @sap/generator-fiori | grep -F '@sap/generator-fiori@1.34.0'"
check "yo is not installed" bash -c "! command -v yo"

reportResults
