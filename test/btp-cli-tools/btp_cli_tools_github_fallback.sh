#!/bin/bash
set -e
source dev-container-features-test-lib

check "cf is installed" cf version
check "cf comes from the GitHub release" bash -c "test \"\$(command -v cf)\" = /usr/local/bin/cf"
check "failing CF repository is removed" bash -c "test ! -e /etc/apt/sources.list.d/cloudfoundry-cli.list"
check "APT remains usable" sudo apt-get update

reportResults
