# CAP Dev Stack (cap-dev-stack)

Installs SAP CAP development tools as global npm packages. **Requires Node.js / npm** to be installed first
(use `ghcr.io/devcontainers/features/node` before this one).

Each package has its own version option that accepts:

- `latest` &mdash; install the latest version (default),
- `none` &mdash; skip the package,
- a specific version typed by hand (e.g. `10.2.2`).

`latest` is resolved when the container image is built, so rebuilding the same configuration can install newer versions. Pin the last working exact version if an update causes a problem or the toolchain must remain stable.

## Example Usage

```jsonc
"features": {
    "ghcr.io/devcontainers/features/node:2": {},
    "ghcr.io/cbs-consulting/container-features/cap-dev-stack:1": {
        "cds-dk": "latest",
        "mbt": "none"
    }
}
```

## Options

| Options Id | Package | Type | Default Value |
|-----|-----|-----|-----|
| cds-dk | `@sap/cds-dk` | string | latest |
| mbt | `mbt` | string | latest |
| mta | `mta` | string | latest |

## OS Support

Debian and Ubuntu based images with `npm` on `PATH`. The install script needs `bash`, which Alpine images don't include.

The build runs as `root`. The packages then get the same owner and group as the global `node_modules` folder, so where the container user manages that folder, as with the Node Feature, `npm install -g` can update them. The build fails if an installed tool doesn't start.

The latest `@sap/cds-dk` needs Node.js 22.12 or newer. On an older Node.js version, pin a version that supports it, for example `"cds-dk": "9.9.8"` on Node.js 20.

## Recommended extensions

> **1.1.0:** This Feature no longer installs VS Code extensions or settings, because they slowed down
> containers that combined several Features. Pin `cap-dev-stack:1.0.3` to keep them, or add the ones
> you want to your own `devcontainer.json`:

```jsonc
"customizations": {
    "vscode": {
        "extensions": ["SAPSE.vscode-cds", "qwtel.sqlite-viewer", "humao.rest-client"],
        "settings": { "[cds]": { "editor.defaultFormatter": "SAPSE.vscode-cds" } }
    }
}
```
