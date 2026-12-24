#!/bin/sh
# shellcheck shell=bash
# Installs the Cloud Foundry CLI from the official Cloud Foundry apt repository.
# Mirrors the original Dockerfile: add the signing key + apt source, then apt install cf<version>-cli.
set -e

# This first part is plain sh, so images without apt or bash (for example Alpine) get a readable error.
if ! command -v apt-get >/dev/null 2>&1; then
	echo "ERROR: btp-cli-tools needs a Debian or Ubuntu based image; apt-get was not found." >&2
	exit 1
fi
if [ -z "${BASH_VERSION:-}" ]; then
	exec bash "$0" "$@"
fi

# Feature options are exposed as uppercased environment variables (version -> VERSION).
VERSION="${VERSION:-8}"
SKIP_CF_ON_FAILURE="${SKIP_CF_ON_FAILURE:-true}"

# A mistyped version must not look like a repository outage, so skip-cf-on-failure does not cover it.
case "${VERSION}" in
	6 | 7 | 8) ;;
	*)
		echo "ERROR: Unsupported version '${VERSION}'. Use a Cloud Foundry CLI major version: 8, 7 or 6." >&2
		exit 1
		;;
esac

echo "Activating feature 'btp-cli-tools' (cf${VERSION}-cli)"

export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y wget gnupg ca-certificates

CF_KEYRING=/usr/share/keyrings/cli.cloudfoundry.org.gpg
CF_SOURCE_LIST=/etc/apt/sources.list.d/cloudfoundry-cli.list

# Adds the signing key + apt source and installs cf<version>-cli.
# Every step can fail on an unavailable or invalid repository, so all of them are covered by skip-cf-on-failure.
install_cf() {
	local key_file
	key_file="$(mktemp)"
	# VERSION selects the apt package suffix: "8" -> cf8-cli, "7" -> cf7-cli.
	wget -q -O "${key_file}" https://packages.cloudfoundry.org/debian/cli.cloudfoundry.org.key \
		&& gpg --batch --yes --dearmor -o "${CF_KEYRING}" "${key_file}" \
		&& echo "deb [signed-by=${CF_KEYRING}] https://packages.cloudfoundry.org/debian stable main" | tee "${CF_SOURCE_LIST}" \
		&& apt-get update -y \
		&& apt-get install -y "cf${VERSION}-cli"
	local status=$?
	rm -f "${key_file}"
	return "${status}"
}

CF_INSTALLED=true
if ! install_cf; then
	if [ "${SKIP_CF_ON_FAILURE}" != "true" ]; then
		echo "ERROR: Cloud Foundry CLI installation failed." >&2
		exit 1
	fi
	echo "WARNING: Cloud Foundry CLI installation failed and will be skipped."
	echo "         One upstream example is https://github.com/cloudfoundry/cli/issues/3863."
	rm -f "${CF_SOURCE_LIST}" "${CF_KEYRING}"
	CF_INSTALLED=false
fi

# Clean up apt lists to keep the image layer small.
rm -rf /var/lib/apt/lists/*

if [ "${CF_INSTALLED}" = "true" ]; then
	echo "Done. Installed $(cf version)"
else
	echo "Done without installing the Cloud Foundry CLI."
fi

# A plugin download can fail for the same reasons as the apt repository, so skip-cf-on-failure covers it.
plugin_failure() {
	if [ "${SKIP_CF_ON_FAILURE}" != "true" ]; then
		echo "ERROR: Installing $1 failed." >&2
		exit 1
	fi
	echo "WARNING: Installing $1 failed and will be skipped."
}

# Install CF CLI plugins if requested.
# PLUGINS is a comma-separated list, e.g. "multiapps,html5-plugin".
export CF_PLUGIN_HOME=/usr/local/share/cf-plugins
mkdir -p "${CF_PLUGIN_HOME}"

# Plugins are installed to a shared directory so all container users can use them.
if [ -n "${PLUGINS:-}" ] && [ "${CF_INSTALLED}" = "true" ]; then
	echo "WARNING: CF Community plugins are unreviewed third-party binaries."
	echo "         Plugin names resolve to the latest version published by the community repository."
	printf '%s\n' \
		"CF Community plugins installed here are unreviewed third-party binaries." \
		"Plugin names resolved to the latest version available when this image was built." \
		> "${CF_PLUGIN_HOME}/SOURCE-NOTICE"

	echo "Adding CF Community plugin repository..."
	PLUGIN_REPO_ADDED=true
	if ! cf add-plugin-repo CF-Community https://plugins.cloudfoundry.org; then
		plugin_failure "the CF Community plugin repository"
		PLUGIN_REPO_ADDED=false
	fi

	if [ "${PLUGIN_REPO_ADDED}" = "true" ]; then
		echo "Installing CF CLI plugins: ${PLUGINS}"
		IFS=',' read -ra PLUGIN_LIST <<< "${PLUGINS}"
		for plugin in "${PLUGIN_LIST[@]}"; do
			plugin="$(echo "$plugin" | tr -d '[:space:]')"
			[ -z "$plugin" ] && continue
			echo "Installing plugin: $plugin"
			if output="$(cf install-plugin "$plugin" -r CF-Community -f 2>&1)"; then
				printf '%s\n' "${output}"
				continue
			fi
			printf '%s\n' "${output}" >&2
			# A name the repository doesn't list is a configuration mistake, not an outage.
			if [[ "${output}" == *"not found in repository"* ]]; then
				echo "ERROR: Unknown CF CLI plugin '${plugin}'." >&2
				exit 1
			fi
			plugin_failure "plugin '${plugin}'"
		done
	fi
elif [ -n "${PLUGINS:-}" ]; then
	echo "WARNING: Skipping CF CLI plugins because the Cloud Foundry CLI was not installed."
fi

# Build-installed plugins are shared but may only be changed by root.
chown -R root:root "${CF_PLUGIN_HOME}"
chmod -R u=rwX,go=rX "${CF_PLUGIN_HOME}"
