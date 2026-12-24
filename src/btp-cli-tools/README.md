# BTP CLI Tools (btp-cli-tools)

Installs BTP CLI tools. Currently includes the Cloud Foundry CLI from the official Cloud Foundry apt repository (`cf<version>-cli`).

> **`cf` is currently not installed on Debian 13 (trixie).** The signing key of the Cloud Foundry apt repository has expired and Debian 13 rejects it ([cloudfoundry/cli#3863](https://github.com/cloudfoundry/cli/issues/3863)). This includes the `mcr.microsoft.com/devcontainers/base:debian` image. With the default options the container still builds, without `cf` and without plugins.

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

- If the signing key download or the APT installation fails, the container builds without `cf` and without the requested plugins. The failing CF repository is removed. The [invalid repository signature reported in cloudfoundry/cli#3863](https://github.com/cloudfoundry/cli/issues/3863) is one example.
- If the plugin repository or a plugin download fails, the container builds with `cf` but without the affected plugins.

Set the option to `false` to fail the build instead. A mistyped `version` or a plugin name that the repository does not list fails the build with either setting.

Plugins selected through the feature option are installed into a shared, root-owned directory. Container users can run them but cannot add, update, or remove plugins there. Change the `plugins` option and rebuild the container to manage the shared plugin set.

## Plugin trust

CF Community plugins are third-party binaries and are not reviewed by the Cloud Foundry Foundation. Configuring the `plugins` option explicitly accepts that risk. Review each plugin and its publisher before adding it.

The CF CLI repository installation command does not support version or checksum selection. Each plugin name therefore resolves to the latest version available when the container image is built, so rebuilding can install different code without a configuration change.

## OS Support

Debian / Ubuntu based images with `apt`. Other images, such as Alpine, fail the build with an error. Runs as `root` during the build.
