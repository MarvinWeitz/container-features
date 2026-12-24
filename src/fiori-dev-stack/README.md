# Fiori Dev Stack (fiori-dev-stack)

Installs SAP Fiori development tools as global npm packages. **Requires Node.js / npm** to be installed first
(use `ghcr.io/devcontainers/features/node` before this one).

Each package has its own version option that accepts:

- `latest` &mdash; install the latest version (default),
- `none` &mdash; skip the package,
- a specific version typed by hand (e.g. `1.14.0`).

`latest` is resolved when the container image is built, so rebuilding the same configuration can install newer versions. Pin the last working exact version if an update causes a problem or the toolchain must remain stable.

## Example Usage

```jsonc
"features": {
    "ghcr.io/devcontainers/features/node:2": {},
    "ghcr.io/cbs-consulting/container-features/fiori-dev-stack:1": {}
}
```

## Options

| Options Id | Package | Type | Default Value |
|-----|-----|-----|-----|
| yo | `yo` | string | latest |
| generator-fiori | `@sap/generator-fiori` | string | latest |

## OS Support

Debian and Ubuntu based images with `npm` on `PATH`. The install script needs `bash`, which Alpine images don't include.

The build runs as `root`. The packages then get the same owner and group as the global `node_modules` folder, so where the container user manages that folder, as with the Node Feature, `npm install -g` can update them. The build fails if an installed tool doesn't start.

## Recommended extensions

> **1.1.0:** This Feature no longer installs VS Code extensions or settings, because they slowed down
> containers that combined several Features. Pin `fiori-dev-stack:1.0.2` to keep them, or add the ones
> you want to your own `devcontainer.json`. Set project-specific paths like `i18n-ally.localesPaths`
> there too:

```jsonc
"customizations": {
    "vscode": {
        "extensions": [
            "SAPSE.sap-ux-fiori-tools-extension-pack",
            "lokalise.i18n-ally",
            "formulahendry.auto-rename-tag"
        ],
        "settings": {
            "i18n-ally.displayLanguage": "de",
            "i18n-ally.enabledFrameworks": ["ui5"],
            "i18n-ally.keystyle": "flat",
            "i18n-ally.sourceLanguage": "de",
            "i18n-ally.regex.usageMatchAppend": ["\\bt\\(['\"`]({key})['\"`]\\)"]
        }
    }
}
```

**MCP servers** (add to your `devcontainer.json` `customizations`):
```jsonc
"customizations": {
    "vscode": {
        "mcp": {
            "servers": {
                "ui5-mcp": { "command": "npx", "args": ["-y", "@ui5/mcp-server"], "type": "stdio" },
                "fiori-mcp": { "command": "npx", "args": ["-y", "@sap-ux/fiori-mcp-server@latest", "fiori-mcp"], "type": "stdio" }
            }
        }
    }
}
```
