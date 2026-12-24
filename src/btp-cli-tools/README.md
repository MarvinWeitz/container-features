# BTP CLI Tools (btp-cli-tools)

Installs BTP CLI tools. Currently includes the Cloud Foundry CLI from the official Cloud Foundry apt repository (`cf<version>-cli`), or from its official GitHub release if the repository fails.

## Where `cf` comes from

The Feature installs `cf<version>-cli` from the Cloud Foundry apt repository. If that fails, it downloads the newest release of the same major version from [cloudfoundry/cli on GitHub](https://github.com/cloudfoundry/cli/releases) and installs it into `/usr/local/bin`. This applies to Debian 13 (trixie), including `mcr.microsoft.com/devcontainers/base:debian`, which rejects the expired signing key of the apt repository ([cloudfoundry/cli#3863](https://github.com/cloudfoundry/cli/issues/3863)).

- The GitHub download is protected by HTTPS only. No package signature or checksum is verified.
- A `cf` from GitHub is not updated by `apt upgrade`. Rebuild the container to get a newer release.
- The fallback covers versions `8` and `7` on `amd64` and `arm64`.

## Example Usage

```jsonc
"features": {
    "ghcr.io/cbs-consulting/container-features/btp-cli-tools:1": {
        "version": "8",
        "plugins": "multiapps,html5-plugin"
    }
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Cloud Foundry CLI major version (`8`, `7` or `6`), used as the apt package suffix: `8` -> `cf8-cli`, `7` -> `cf7-cli`. Any other value fails the build. | string | 8 |
| skip-cf-on-failure | Keep building the container when an upstream Cloud Foundry download fails. See below. | boolean | true |
| plugins | Comma-separated list of unreviewed third-party plugins to install from CF-Community. Names resolve to the latest published version. E.g. `multiapps,html5-plugin`. | string | |

`skip-cf-on-failure` is an availability fallback for upstream Cloud Foundry failures. It never disables APT signature verification.

- If both the APT installation and the GitHub download fail, the container builds without `cf` and without the requested plugins. The failing CF repository is removed.
- If the plugin repository or a plugin download fails, the container builds with `cf` but without the affected plugins.

Set the option to `false` to fail the build instead. A mistyped `version` or a plugin name that the repository does not list fails the build with either setting.

Plugins selected through the feature option are installed into a shared, root-owned directory. Container users can run them but cannot add, update, or remove plugins there. Change the `plugins` option and rebuild the container to manage the shared plugin set.

## Plugin trust

CF Community plugins are third-party binaries and are not reviewed by the Cloud Foundry Foundation. Configuring the `plugins` option explicitly accepts that risk. Review each plugin and its publisher before adding it.

The CF CLI repository installation command does not support version or checksum selection. Each plugin name therefore resolves to the latest version available when the container image is built, so rebuilding can install different code without a configuration change.

## OS Support

Debian / Ubuntu based images with `apt`. Other images, such as Alpine, fail the build with an error. Runs as `root` during the build.
