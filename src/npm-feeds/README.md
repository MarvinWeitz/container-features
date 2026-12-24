# npm Private Feeds (npm-feeds)

Configures private npm registry feeds for a Dev Container.

- **Build time**: checks the feeds and writes `@scope:registry=url` mappings to the global `.npmrc`, no token needed.
- **When the container is created**: writes the same mappings and an `_authToken` entry for each feed to the container user's `~/.npmrc`. npm (with every installed Node version), pnpm and yarn 1 read this file. The token comes from the env var you specify, see [Providing the token](#providing-the-token).

Requires Node.js / npm. Add `ghcr.io/devcontainers/features/node` before this feature.

## Example Usage

### Single feed with a dedicated PAT

```jsonc
"features": {
    "ghcr.io/devcontainers/features/node:2": { "version": "lts" },
    "ghcr.io/cbs-consulting/container-features/npm-feeds:1": {
        "feeds": "@myorg|https://pkgs.dev.azure.com/org/_packaging/feed/npm/registry/|AZURE_DEVOPS_PAT"
    }
},
"remoteEnv": {
    "AZURE_DEVOPS_PAT": "${localEnv:AZURE_DEVOPS_PAT}"
}
```

### Multiple feeds with separate PATs

```jsonc
"feeds": "@myorg|https://pkgs.dev.azure.com/org/_packaging/feed/npm/registry/|AZURE_PAT;@other|https://npm.example.com/|OTHER_PAT"
```

### Multiple feeds sharing one fallback PAT

Omit the token var from entries that should use the fallback:

```jsonc
"feeds": "@feed1|https://pkgs.dev.azure.com/org/_packaging/feed1/npm/registry/;@feed2|https://pkgs.dev.azure.com/org/_packaging/feed2/npm/registry/",
"token-env-var": "AZURE_DEVOPS_PAT"
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| feeds | Semicolon-separated feed entries. Format: `@scope\|registryUrl` or `@scope\|registryUrl\|TOKEN_VAR`. The scope starts with `@`, the URL with `https://` or `http://`, and `TOKEN_VAR` is a valid environment variable name (letters, digits, `_`). A malformed entry stops the build with an error. | string | |
| token-env-var | Fallback env var for feeds that do not specify their own `TOKEN_VAR`. | string | NPM_TOKEN |

## Providing the token

In order of preference:

1. **From your machine.** Pass the variable through with `remoteEnv`, as in the first example. Set `AZURE_DEVOPS_PAT` on the host before you start VS Code. The token is in neither the repository nor the container's configuration.
2. **GitHub Codespaces.** Add a Codespaces secret with the name of the variable. Codespaces sets it in the container.
3. **The prompt.** If the variable is empty, the Feature asks for the token in the VS Code terminal when the container is created.

Don't use `containerEnv`: it stores the token in the container's configuration, where `docker inspect` shows it. Setting the variable in your own `postCreateCommand` doesn't work, because the Feature's command runs before yours and in a separate process.

## How auth works

When the container is created, the Feature runs `/usr/local/share/npm-feeds/post-create.sh`. It first writes the registry mappings to `~/.npmrc`, before any of your own lifecycle commands run. At post-create time it then adds the tokens:

1. For each feed, it checks if the designated token env var is set.
2. If set, it uses it silently.
3. If **not** set, it **prompts interactively** in the VS Code terminal.
4. If the same env var covers multiple feeds, you are only prompted once.
5. If you skip a prompt, run the script again at any time: `bash /usr/local/share/npm-feeds/post-create.sh`

Private packages can only be installed once the token is there, so run `npm ci` in `postCreateCommand` or later, not in `onCreateCommand` or `updateContentCommand`.

Re-running the script is safe — it updates existing entries rather than duplicating them, and keeps the rest of the file.

If `~/.npmrc` is a symlink or mounted from the host, the Feature edits the file behind it. The mappings and the token then end up in that file, and its mode becomes `0600`. Mount it writable, or leave the mount out and let the Feature create the file.

## Credential storage

npm stores registry tokens as plaintext in its user configuration. This feature restricts `~/.npmrc` to the container user with mode `0600`, but processes running as that user or as root can still read it.

Use scoped, short-lived tokens with only the package permissions required. Revoke the token when the container is no longer trusted, and never commit or copy `~/.npmrc` into a project or container image.
