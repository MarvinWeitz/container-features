#!/usr/bin/env bash
# Shared helpers for the npm-based features.
#
# This is the canonical copy. Features are packaged and published independently, so each one
# ships its own copy as src/<feature>/npm-utils.sh. After editing this file, run
# scripts/sync-lib.sh; CI fails if a copy differs.

# require_npm <feature-id>
#   Exits with an error if npm is not on PATH.
require_npm() {
	if ! command -v npm >/dev/null 2>&1; then
		echo "ERROR: npm was not found on PATH." >&2
		echo "       Add a Node.js feature (e.g. ghcr.io/devcontainers/features/node) before '$1'." >&2
		exit 1
	fi
}

# install_pkg <package-name> <version> [<command> [<allowed-scripts>]]
#   version == "none" or "" -> skip
#   version == "latest"     -> npm install -g <package-name>
#   anything else           -> npm install -g <package-name>@<version>
#   command                 -> executable of the package; the build fails if it doesn't start
#   allowed-scripts         -> comma-separated packages whose install scripts the tool needs
install_pkg() {
	local name="$1" ver="$2" command="${3:-}" allowed_scripts="${4:-}"
	local spec="$name" cache
	if [ "$ver" = "none" ] || [ -z "$ver" ]; then
		echo "Skipping ${name}"
		return 0
	fi
	if [ "$ver" != "latest" ]; then
		spec="${name}@${ver}"
	fi
	echo "Installing ${name} (${ver})"

	# A temporary cache keeps the downloads out of the image layer.
	cache="$(mktemp -d)"
	local args=(--cache "$cache")
	# npm 12 blocks install scripts unless they are allowed. npm versions that don't have the
	# option yet run them anyway, and print "undefined" here.
	if [ -n "$allowed_scripts" ] && [ "$(npm config get allow-scripts --cache "$cache")" != "undefined" ]; then
		args+=("--allow-scripts=${allowed_scripts}")
	fi
	npm install -g "${args[@]}" "$spec"
	share_pkg "$name" "$(npm root -g --cache "$cache")"
	if [ -n "$command" ]; then
		# Keep files the tool writes to /tmp out of the image too.
		TMPDIR="$cache" check_command "$name" "$(npm prefix -g --cache "$cache")/bin/${command}"
	fi
	rm -rf "$cache"
}

# share_pkg <package-name> <global-node_modules>
#   Features run as root, but the Node Feature lets the container user manage global packages.
#   Gives the package the owner and group of node_modules, so that user can update it.
share_pkg() {
	local name="$1" root="$2" owner
	owner="$(stat -c '%u:%g' "$root")"
	case "$name" in
		@*/*)
			# npm also needs to write to the scope folder. Other packages in it are left alone.
			chown "$owner" "${root}/${name%%/*}"
			chmod g+rwx "${root}/${name%%/*}"
			;;
	esac
	chown -Rh "$owner" "${root}/${name}"
	chmod -R g+rwX "${root}/${name}"
}

# check_command <package-name> <path>
#   Exits with an error if '<path> --version' fails or prints nothing. npm can report success
#   for a tool that doesn't start on this Node.js version or whose download failed.
check_command() {
	local name="$1" path="$2" output status=0
	output="$("$path" --version 2>&1 </dev/null)" || status=$?
	if [ "$status" -ne 0 ] || [ -z "$output" ]; then
		echo "ERROR: ${name} was installed, but '${path##*/} --version' failed (exit code ${status}):" >&2
		echo "${output:-(no output)}" >&2
		echo "       This version may not support Node.js $(node --version), or a download failed." >&2
		echo "       Use another Node.js version, pin another version of ${name}, or set it to 'none'." >&2
		exit 1
	fi
}
