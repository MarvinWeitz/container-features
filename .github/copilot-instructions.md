# Copilot instructions

Follow [AGENTS.md](../AGENTS.md) at the repository root. It holds the layout, the test commands
and the rules CI enforces.

The short version:

- A changed Feature needs a higher `version` in its `devcontainer-feature.json`, or it is not published.
- Edit `lib/npm-utils.sh`, never its copies in `src/`, then run `./scripts/sync-lib.sh`.
- Features install no VS Code extensions.
- Every scenario has a test script of the same name.
- Every pull request adds a line under `## Unreleased` in `CHANGELOG.md`, or gets the label `no changelog`.
- GitHub Actions are pinned by commit SHA.
