# Changelog

What changed in the cbs Dev Container Features, newest first. Each Feature has
its own version in `src/<feature>/devcontainer-feature.json`, and CI publishes
it to GHCR as soon as the change is merged into `main`. Add your change under
"Unreleased" in the same pull request and start the line with the Feature and
its new version, for example `npm-feeds 1.0.6:`. A check fails otherwise,
unless the pull request has the label "no changelog". From time to time,
"Unreleased" is renamed to the date and a new, empty "Unreleased" is started.

## Unreleased

- cap-dev-stack 1.1.0, fiori-dev-stack 1.1.0, typescript 2.1.0 and
  devcontainer-tools 1.1.0: the container user can update the installed packages
  with `npm install -g`. The npm cache no longer stays in the image. The build
  now fails if an installed tool doesn't start, for example `@sap/cds-dk` 10 on
  Node.js 20, instead of leaving a broken tool behind.
- cap-dev-stack 1.1.0: `mta`, older `mbt` versions and SQLite in `@sap/cds-dk` 8
  and 9 work with npm 12, which blocks install scripts by default.
- Agent skill 0.1.2: explains the new build error and how to use ts-node without
  `typescript:1`, whose ts-node crashes with TypeScript 7.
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
