# Changelog

What changed in the cbs Dev Container Features, newest first. Each Feature has
its own version in `src/<feature>/devcontainer-feature.json`, and CI publishes
it to GHCR as soon as the change is merged into `main`. Add your change under
"Unreleased" in the same pull request and start the line with the Feature and
its new version, for example `npm-feeds 1.0.6:`. A check fails otherwise,
unless the pull request has the label "no changelog". From time to time,
"Unreleased" is renamed to the date and a new, empty "Unreleased" is started.

## Unreleased

- btp-cli-tools 1.2.0: if the Cloud Foundry apt repository fails, `cf` is
  installed from its official GitHub release, so it works on Debian 13 again.
- Agent skill 0.2.1: updates the troubleshooting hint for a missing `cf`.
- Agent skill 0.2.0: no longer offers `dev-defaults` and adds VS Code
  extensions to the project's `devcontainer.json` only when the user asks.
- dev-defaults: removed. It only installed VS Code extensions and editor settings,
  which slowed down containers. The published `dev-defaults:1` stays available; add
  the extensions you want to your own `devcontainer.json` instead.
- cap-dev-stack 1.1.0: no longer installs VS Code extensions (SAP CDS, SQLite
  Viewer, REST Client) or the CDS formatter setting, because Feature extensions
  slowed down containers. The README lists them to add yourself.
- fiori-dev-stack 1.1.0: no longer installs VS Code extensions (Fiori tools
  extension pack, i18n Ally, Auto Rename Tag) or the i18n Ally settings. The
  README lists them to add yourself.
- typescript 2.1.0: no longer installs VS Code extensions (ESLint, Prettier,
  Pretty TS Errors, Template String Converter) or the ESLint and Prettier
  settings. It still sets `updateImportsOnFileMove` for TypeScript and JavaScript, now
  also under the newer name `js/ts.updateImportsOnFileMove.enabled`.
- cap-dev-stack 1.1.0, fiori-dev-stack 1.1.0, typescript 2.1.0 and
  devcontainer-tools 1.1.0: the container user can update the installed packages
  with `npm install -g`. The npm cache no longer stays in the image. The build
  now fails if an installed tool doesn't start, for example `@sap/cds-dk` 10 on
  Node.js 20, instead of leaving a broken tool behind.
- cap-dev-stack 1.1.0: `mta`, older `mbt` versions and SQLite in `@sap/cds-dk` 8
  and 9 work with npm 12, which blocks install scripts by default.
- Agent skill 0.2.0: explains the new build error and how to use ts-node without
  `typescript:1`, whose ts-node crashes with TypeScript 7.
- npm-feeds 1.1.0: private packages are no longer looked up in the public npm
  registry by pnpm 11 and later or after a switch to another Node version. The
  scope mappings are now also written to `~/.npmrc`.
- npm-feeds 1.1.0: a malformed entry in `feeds` (a scope without `@`, a URL
  without `https://`, an invalid variable name) now stops the build. Before, it
  was skipped or reported as configured, but never worked.
- npm-feeds 1.1.0: a mounted or symlinked `~/.npmrc` is edited in place, and
  tokens that contain `;`, `#` or a backslash are no longer cut off or changed.
- npm-feeds 1.1.0: the README recommends `remoteEnv` for the token instead of
  `containerEnv`, which exposes it in the container's configuration.
- btp-cli-tools 1.1.2: a `version` other than `8`, `7` or `6` now fails the build
  instead of building without `cf`. `skip-cf-on-failure` also covers failed
  plugin downloads, while an unknown plugin name still fails. Images without
  `apt` fail with a clear error.
- Agent skill 0.2.0: sets up the Node.js Feature as `:2` instead of `:1`, which
  no longer gets fixes.
- Agent skill 0.1.0: new agent skill in `skills/container-features/SKILL.md`
  that picks and sets up the Features in a `devcontainer.json`. The repository
  is an agent plugin (`plugin.json` and `.claude-plugin/plugin.json`), so the
  skill installs from the cbs Agentic Marketplace.

## Before 2026-11-19

This changelog starts here. The Features had these versions when it started:
`btp-cli-tools` 1.1.1, `cap-dev-stack` 1.0.3, `dev-defaults` 1.0.0,
`devcontainer-tools` 1.0.3, `fiori-dev-stack` 1.0.2, `npm-feeds` 1.0.5 and
`typescript` 2.0.0. See the
[commit history](https://github.com/cbs-consulting/container-features/commits/main)
for the changes before then.
