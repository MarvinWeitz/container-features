#!/usr/bin/env bash
# Checks that check_command in lib/npm-utils.sh rejects tools that don't start.
# `devcontainer features test` can't express a build that has to fail, so the lint job in CI
# runs this script directly.
#
# Usage: ./test/npm-utils/check_command.sh
set -e

cd "$(dirname "$0")/../.."
# shellcheck source=lib/npm-utils.sh
source lib/npm-utils.sh

dir="$(mktemp -d)"
trap 'rm -rf "$dir"' EXIT
failed=false

# expect <accepted|rejected> <case> <script body of the tool>
expect() {
	local actual=accepted
	printf '#!/bin/sh\n%s\n' "$3" > "$dir/tool"
	chmod +x "$dir/tool"
	# The subshell contains the exit in check_command.
	(check_command "some-package" "$dir/tool") 2>/dev/null || actual=rejected
	if [ "$actual" = "$1" ]; then
		echo "✅ ${actual}: $2"
	else
		echo "❌ ${actual}: $2"
		failed=true
	fi
}

expect accepted "prints its version" "echo 1.0.0"
expect rejected "fails" "echo 'needs a newer Node.js' >&2; exit 1"
expect rejected "succeeds without output" "exit 0"

[ "$failed" = false ]
