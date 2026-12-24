# Dev Container Tools (devcontainer-tools)

Installs the [Dev Container CLI](https://github.com/devcontainers/cli) (`@devcontainers/cli`) as a global npm package. **Requires Node.js / npm** to be installed first (use `ghcr.io/devcontainers/features/node` before this one).

## Example Usage

```jsonc
"features": {
    "ghcr.io/devcontainers/features/node:2": {},
    "ghcr.io/cbs-consulting/container-features/devcontainer-tools:1": {}
}
```

## Options

| Options Id | Package | Type | Default Value |
|-----|-----|-----|-----|
| cli | `@devcontainers/cli` | string | latest |

The `cli` option accepts `latest` (default), `none` to skip installation, or a specific version (e.g. `0.75.0`).

`latest` is resolved when the container image is built, so rebuilding the same configuration can install a newer CLI. Pin the last working exact version if an update causes a problem or the toolchain must remain stable.

## OS Support

Debian and Ubuntu based images with `npm` on `PATH`. The install script needs `bash`, which Alpine images don't include.

The build runs as `root`. The packages then get the same owner and group as the global `node_modules` folder, so where the container user manages that folder, as with the Node Feature, `npm install -g` can update them. The build fails if an installed tool doesn't start.

