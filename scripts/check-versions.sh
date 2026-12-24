#!/usr/bin/env bash
# Fails if a Feature changed since <base> without a higher "version", because CI only
# publishes new versions. A change to the Feature's README.md alone needs none.
#
# Usage: ./scripts/check-versions.sh [base]   (default: origin/main)
set -e

cd "$(dirname "$0")/.."

base="${1:-origin/main}"
since="$(git merge-base "$base" HEAD)"
changed="$(git diff --name-only --no-renames "$since" -- src ':(exclude)src/*/README.md')"

status=0
for feature in $(printf '%s\n' "$changed" | awk -F/ 'NF > 2 { print $2 }' | sort -u); do
	json="src/${feature}/devcontainer-feature.json"
	# A removed or new Feature has no two versions to compare.
	[ -f "$json" ] || continue
	old_json="$(git show "${base}:${json}" 2>/dev/null)" || continue
	old="$(jq -r .version <<< "$old_json")"
	new="$(jq -r .version "$json")"
	if [ "$old" = "$new" ] || [ "$(printf '%s\n' "$old" "$new" | sort -V | tail -n 1)" != "$new" ]; then
		echo "ERROR: src/${feature} changed, but its version did not go up (${old} -> ${new}). Raise \"version\" in ${json}." >&2
		status=1
	fi
done
exit "$status"
