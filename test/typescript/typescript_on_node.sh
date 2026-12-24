#!/bin/bash
# Scenario test for 'typescript' (typescript + tsx).
set -e

source dev-container-features-test-lib

check "tsc is installed" tsc --version
check "tsx runs a TypeScript file" bash -c "echo 'const n: number = 42; console.log(n)' > /tmp/check.ts && tsx /tmp/check.ts | grep -Fx 42"

reportResults
