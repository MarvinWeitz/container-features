#!/usr/bin/env bash
# Checks that install.sh fails on a malformed feed. `devcontainer features test` can't express
# a build that has to fail, so the lint job in CI runs this script directly. A rejected feed
# writes nothing, but use a throwaway machine or container: a regression would.
#
# Usage: ./test/npm-feeds/reject_malformed_feeds.sh
set -e

cd "$(dirname "$0")/../.."
failed=false

# expect_rejected <feeds> <text in the error> [<token-env-var>]
expect_rejected() {
	local output
	if output="$(FEEDS="$1" TOKEN_ENV_VAR="${3:-NPM_TOKEN}" bash src/npm-feeds/install.sh 2>&1)"; then
		echo "❌ accepted: $1"
		failed=true
	elif [[ "$output" != *"ERROR: Malformed npm-feeds entry"*"$2"* ]]; then
		echo "❌ wrong error for: $1"
		echo "$output"
		failed=true
	else
		echo "✅ rejected: $1"
	fi
}

good="@good|https://npm.example.com/"

expect_rejected "myorg|https://npm.example.com/" "'myorg' is not a scope"
expect_rejected "@|https://npm.example.com/" "'@' is not a scope"
expect_rejected "@myorg/pkg|https://npm.example.com/" "'@myorg/pkg' is not a scope"
expect_rejected "@myorg" "'' is not a registry URL"
expect_rejected "@myorg|npm.example.com/registry/" "'npm.example.com/registry/' is not a registry URL"
expect_rejected "@myorg|https://user:pw@npm.example.com/" "is not a registry URL"
expect_rejected "@myorg|https://npm.example.com/|MY-TOKEN" "'MY-TOKEN' is not a valid environment variable name"
expect_rejected "@myorg|https://npm.example.com/" "'MY-TOKEN' is not a valid environment variable name" "MY-TOKEN"
expect_rejected "${good};myorg|https://npm.example.com/" "'myorg' is not a scope"

[ "$failed" = false ]
