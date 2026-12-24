# TypeScript (typescript)

Installs TypeScript and [tsx](https://tsx.is) as global npm packages, and tells VS Code to update imports when TypeScript/JavaScript files are moved.

Requires Node.js / npm. Add `ghcr.io/devcontainers/features/node` before this feature.

## Options

| Option | Description | Type | Default |
|---|---|---|---|
| `typescript` | TypeScript version. `'latest'`, `'none'` to skip, or a specific version (e.g. `5.4.5`). | string | `latest` |
| `tsx` | tsx version (runs `.ts` files directly, e.g. `tsx script.ts`). `'latest'`, `'none'` to skip, or a specific version. | string | `latest` |

> **2.0.0:** `ts-node` was replaced by `tsx`, and the `ts-node` option no longer exists. Stay on `typescript:1` if you need ts-node, or install it yourself.
>
> **3.0.0:** VS Code extensions (ESLint, Prettier, Pretty TS Errors, Template String Converter) and the settings that depend on them are no longer installed, because they slowed down containers that combined several Features. Add the ones you want to your own `devcontainer.json` (see below), or stay on `typescript:2`.

`latest` is resolved when the container image is built, so rebuilding the same configuration can install newer versions. Pin the last working exact version if an update causes a problem or the toolchain must remain stable.

## Settings applied

- `js/ts.updateImportsOnFileMove.enabled: "always"`
- `typescript.updateImportsOnFileMove.enabled` and `javascript.updateImportsOnFileMove.enabled`, set to
  `"always"` as well, the older names of the same setting for VS Code versions before the rename

## Recommended extensions

Add these to your own `devcontainer.json` if you want them:

```jsonc
"customizations": {
    "vscode": {
        "extensions": [
            "dbaeumer.vscode-eslint",
            "esbenp.prettier-vscode",
            "YoavBls.pretty-ts-errors",
            "meganrogge.template-string-converter"
        ],
        "settings": {
            "editor.codeActionsOnSave": { "source.fixAll.eslint": "always" },
            "[javascript][typescript][typescriptreact]": {
                "editor.defaultFormatter": "esbenp.prettier-vscode"
            }
        }
    }
}
```

## Example Usage

```jsonc
"features": {
    "ghcr.io/devcontainers/features/node:1": { "version": "lts" },
    "ghcr.io/cbs-consulting/container-features/typescript:3": {}
}
```

Pin a specific TypeScript version:

```jsonc
"ghcr.io/cbs-consulting/container-features/typescript:3": {
    "typescript": "5.4.5",
    "tsx": "none"
}
```
