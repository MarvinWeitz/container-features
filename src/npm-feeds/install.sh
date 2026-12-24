#!/usr/bin/env bash
# Configures private npm registry feeds.
# Build time: checks the feeds and writes scope→registry URL mappings to the global npm config.
# Container creation: post-create.sh writes the mappings and auth tokens to ~/.npmrc.
set -e

echo "Activating feature 'npm-feeds'"

# shellcheck source=npm-utils.sh
source "$(dirname "$0")/npm-utils.sh"
require_npm "npm-feeds"

# Feature options (feeds -> FEEDS, token-env-var -> TOKEN_ENV_VAR).
FEEDS="${FEEDS:-}"
FEEDS="${FEEDS//[[:space:]]/}"
FALLBACK_TOKEN_ENV_VAR="${TOKEN_ENV_VAR:-NPM_TOKEN}"

CONF_DIR=/usr/local/share/npm-feeds

# Parse and check all feeds before writing anything.
# Feed format: '@scope|registryUrl' or '@scope|registryUrl|TOKEN_VAR'
# Falls back to FALLBACK_TOKEN_ENV_VAR when TOKEN_VAR is omitted.
feeds_conf=""
malformed=false

reject_feed() {
	echo "ERROR: Malformed npm-feeds entry '$1': $2" >&2
	malformed=true
}

IFS=';' read -ra FEED_LIST <<< "$FEEDS"
for feed in "${FEED_LIST[@]}"; do
	[ -z "$feed" ] && continue
	IFS='|' read -r scope url token_var <<< "$feed"
	# Use per-feed TOKEN_VAR if provided, otherwise fall back to global default.
	token_var="${token_var:-$FALLBACK_TOKEN_ENV_VAR}"
	# npm ignores a mapping whose scope has no '@' or whose URL has no protocol, and would then
	# look the private packages up in the public registry.
	if ! [[ "$scope" =~ ^@[A-Za-z0-9._~-]+$ ]]; then
		reject_feed "$feed" "'${scope}' is not a scope (expected for example @myorg)."
	elif ! [[ "$url" =~ ^https?://[^/@]+(/.*)?$ ]]; then
		reject_feed "$feed" "'${url}' is not a registry URL (expected for example https://npm.example.com/)."
	# post-create.sh reads the token via ${!token_var}, which only accepts valid shell variable names.
	elif ! [[ "$token_var" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
		reject_feed "$feed" "'${token_var}' is not a valid environment variable name (use letters, digits and underscores)."
	else
		# Store scope, url, token_var for post-create.sh (tab-separated).
		feeds_conf+="${scope}"$'\t'"${url}"$'\t'"${token_var}"$'\n'
	fi
done

if [ "$malformed" = true ]; then
	echo "       Expected format: '@scope|registryUrl' or '@scope|registryUrl|TOKEN_VAR', separated by ';'." >&2
	exit 1
fi

mkdir -p "$CONF_DIR"
printf '%s' "$feeds_conf" > "$CONF_DIR/feeds.conf"
install -m 0755 "$(dirname "$0")/post-create.sh" "$CONF_DIR/post-create.sh"

while IFS=$'\t' read -r scope url token_var; do
	echo "Configuring registry for ${scope}: ${url} (token from \$${token_var})"
	npm config set --global "${scope}:registry" "${url}"
done < "$CONF_DIR/feeds.conf"

echo "Done."
