# Agent instructions

Instructions for AI coding agents (Claude Code, Codex, OpenCode, Copilot and others) working in
this repository. People are welcome to read them too. What the Features do is in the
[README](README.md); [CONTRIBUTING.md](CONTRIBUTING.md) goes through a change step by step.

## What this repository is

The cbs Dev Container Features for SAP BTP, CAP and Fiori development. Each Feature is a folder
with a manifest and an install script. A push to `main` publishes every new version to
`ghcr.io/cbs-consulting/container-features`.

| Path | What it is |
| --- | --- |
| `src/<feature>/` | One Feature: `devcontainer-feature.json`, `install.sh` and its `README.md`. |
| `lib/npm-utils.sh` | npm helpers shared by the npm-based Features, which each ship a copy. |
| `scripts/sync-lib.sh` | Copies `lib/npm-utils.sh` into those Features; `--check` compares the copies. |
| `scripts/check-versions.sh` | Fails when a Feature changed without a higher version. |
| `test/<feature>/` | Scenario tests: `scenarios.json` and one script per scenario. |
| `test/npm-utils/`, `test/npm-feeds/reject_malformed_feeds.sh` | Tests for builds that must fail, which a scenario can't express. |
| `.github/devcontainer-cli/` | The pinned Dev Container CLI that CI tests and publishes with. |
| `skills/container-features/SKILL.md` | Agent skill for users, published as a plugin in the cbs Agentic Marketplace. |
| `plugin.json`, `.claude-plugin/plugin.json` | The plugin manifests. Raise `version` in both when the skill changes. |

## Commands

| What | Command |
| --- | --- |
| Lint | `shellcheck lib/*.sh scripts/*.sh src/*/*.sh test/test.sh test/*/*.sh` |
| Shared library copies | `./scripts/sync-lib.sh --check` |
| Versions of changed Features | `./scripts/check-versions.sh` (compares commits with `origin/main`) |
| Scenario tests of one Feature | `./test/test.sh typescript` |
| All scenario tests | `./test/test.sh` |

The scenario tests need Docker and the Dev Container CLI; the repository's own dev container has
both. If you can't run them, say so when you report results.

## Rules

- **A changed Feature needs a higher version** in its `devcontainer-feature.json`: a patch for a
  fix, a minor version for a new option, a major version for a change that can break an existing
  `devcontainer.json`. Without it the change is never published. A change to its `README.md` alone
  needs none.
- **Edit `lib/npm-utils.sh`, never the copies** in `src/<feature>/`, then run
  `./scripts/sync-lib.sh`. Every Feature that gets a new copy needs a higher version too.
- **A Feature uses only files from its own folder.** Nothing else is published with it.
- **Every scenario needs a test script of the same name.** A new `btp-cli-tools` scenario also
  needs an entry in the matrix in `.github/workflows/publish.yml`.
- **Features install no VS Code extensions.** They slow down containers; the Feature's README lists
  recommended ones.
- **Tokens never end up in the image.** `npm-feeds` writes them when the container is created, not
  at build time.
- **Every pull request adds a line under `## Unreleased` in `CHANGELOG.md`** that starts with the
  Feature and its new version, or gets the label `no changelog`. That label also skips the version
  check, so don't use it when a Feature changed.
- **GitHub Actions are pinned by commit SHA,** with the version in a comment.
- **The required checks are called "Test" and "Changelog entry",** as in every cbs-consulting
  repository. Renaming one blocks every merge until the branch rule is changed too.

## Conventions

- **Shell style.** Bash with `set -e` and tabs. A comment at the top of a script says what it does.
- **Docs move with behavior.** Update the Feature's README when an option changes, the top-level
  README for a new Feature, and the skill when the choice or setup of a Feature changes.
- **Writing style.** Docs, comments, messages and changelog use short, plain sentences and say what
  happens for the user.
- **Commits.** [Conventional Commits](https://www.conventionalcommits.org/) with the Feature as the
  scope, for example `fix(npm-feeds): keep existing .npmrc`. The PR fills in
  `.github/pull_request_template.md`.

## Don'ts

- Don't skip, disable or loosen a test to make CI pass.
- Don't publish Features by hand. The workflow does it after the merge.
- Don't commit tokens, `.npmrc` files or `.env*`.
