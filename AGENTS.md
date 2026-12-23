# Contributing to dev-workstation

- Start work on a branch from `main` and deliver it through a pull request.
- Write Conventional Commits and use the same format in squash-merge titles.
  Use `feat(scope): description` for features, `fix(scope): description` for
  fixes, and `docs`, `ci`, `test`, `refactor` or `chore` as appropriate.
  Use `!` for breaking changes. Label feature and fix PRs so GitHub groups them
  in release notes.
- Run `make check` and confirm CI passes before merging.
- Follow [RELEASING.md](RELEASING.md) for version bumps, tags and GitHub releases.
  Regenerate `CHANGELOG.md` with `make changelog`. The release workflow updates
  it on `main` when a version tag is pushed.
