#!/usr/bin/env bash
# Writes the configured private feeds to the container user's ~/.npmrc: the scope→registry
# mapping and the auth token of each feed. Prompts for a token whose env var is not set.
#
# Usage:
#   post-create.sh                    # mappings and tokens (postCreateCommand)
#   post-create.sh --registries-only  # mappings only, never prompts (onCreateCommand)

set -e

CONF_DIR=/usr/local/share/npm-feeds
FEEDS_CONF="$CONF_DIR/feeds.conf"
NPMRC="$HOME/.npmrc"

[ -s "$FEEDS_CONF" ] || exit 0

# npm stores registry credentials in its user config, so keep the file private.
umask 077

# set_npmrc_entry <key> <value>
#   Adds the entry to ~/.npmrc or replaces it. The file is written in place, and only if it
#   changes: replacing it would fail for a bind mount and turn a symlink into a regular file.
set_npmrc_entry() {
	local key="$1" entry="$1=$2" old="" new="" line line_key written=false

	if [ -e "$NPMRC" ]; then
		old="$(cat "$NPMRC")"
	fi
	if [ -n "$old" ]; then
		while IFS= read -r line; do
			line_key="${line%%=*}"
			if [ "${line_key//[[:space:]]/}" = "$key" ]; then
				[ "$written" = false ] || continue
				line="$entry"
				written=true
			fi
			new+="${line}"$'\n'
		done <<< "$old"
	fi
	[ "$written" = true ] || new+="${entry}"$'\n'

	[ "$new" != "${old}"$'\n' ] || return 0
	if ! printf '%s' "$new" > "$NPMRC"; then
		echo "ERROR: npm-feeds cannot write to ${NPMRC}. If it is mounted, mount it writable." >&2
		exit 1
	fi
}

# npmrc_value <value>
#   Quotes a value that npm would otherwise cut off at ';' or '#', or unescape. A quoted value
#   is read the same by npm, yarn and every pnpm version; backslash escapes are not.
npmrc_value() {
	local value="$1"
	case "$value" in
		*[\;\#\\]* | [\"\']*)
			value="${value//\\/\\\\}"
			value="\"${value//\"/\\\"}\""
			;;
	esac
	printf '%s' "$value"
}

# npm reads the global config of the active Node version only, and pnpm 11 and later don't read
# it at all, so the mappings also go into the user config.
while IFS=$'\t' read -r scope url _; do
	set_npmrc_entry "${scope}:registry" "$url"
done < "$FEEDS_CONF"

if [ "$(stat -Lc '%a' "$NPMRC")" != 600 ] && ! chmod 600 "$NPMRC"; then
	echo "WARNING: npm-feeds could not restrict ${NPMRC} to mode 0600." >&2
fi

[ "$1" != "--registries-only" ] || exit 0

# Track which token vars we've already prompted for (one prompt per unique var).
declare -A prompted_tokens

while IFS=$'\t' read -r scope url token_var; do
	token="${!token_var}"

	# If not set in env and not already prompted, ask interactively.
	if [ -z "$token" ]; then
		if [ -n "${prompted_tokens[$token_var]+x}" ]; then
			token="${prompted_tokens[$token_var]}"
		else
			echo ""
			echo "┌─────────────────────────────────────────────────────┐"
			echo "│  npm-feeds: token required                          │"
			echo "└─────────────────────────────────────────────────────┘"
			echo "  Feed  : ${scope}"
			echo "  Var   : \$${token_var}"
			echo ""
			read -r -s -p "  Enter PAT: " token < /dev/tty
			echo ""
			if [ -z "$token" ]; then
				echo "  ⚠ Skipped (no value entered). Run this script again to retry:"
				echo "    bash /usr/local/share/npm-feeds/post-create.sh"
				prompted_tokens[$token_var]=""
				continue
			fi
			prompted_tokens[$token_var]="$token"
		fi
	fi

	[ -z "$token" ] && continue

	# Auth key is the registry URL stripped of its protocol (npm convention).
	auth_key="${url#https:}"
	auth_key="${auth_key#http:}"
	# Ensure trailing slash.
	auth_key="${auth_key%/}/"

	set_npmrc_entry "${auth_key}:_authToken" "$(npmrc_value "$token")"
	echo "  ✓ Auth configured for ${scope}"
done < "$FEEDS_CONF"

echo ""
echo "npm-feeds: done."
