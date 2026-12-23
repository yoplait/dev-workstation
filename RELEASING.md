# Releases

`CHANGELOG.md` lists GitHub releases from reachable `vX.Y.Z` tags, followed
by commits on `main` grouped by date and Conventional Commit type. Use
`feat` for features so they appear in **Features**. Label the corresponding PR
`feature` or `enhancement` so it also appears under **Features** in GitHub's
release notes. Use `bug` or `fix` for fix PRs.

## Publish a version

1. Set `VERSION` in a pull request and merge it after CI passes. Use a patch
   for fixes and documentation, a minor for compatible features, or a major
   for breaking changes. Bump it before cutting the next release.
2. On a clean checkout, run:

   ```bash
   git switch main
   git pull --ff-only
   make release
   git push origin "v$(cat VERSION)"
   ```

3. Check **Changelog and GitHub Release** in GitHub Actions. It verifies
   the tag belongs to `main` and matches the tagged `VERSION`, regenerates
   the changelog, and publishes the release with GitHub's generated notes.
   The workflow needs permission to push the changelog update to `main`.
   If a run fails, rerun it or dispatch it with the existing tag.

Use `make changelog` to regenerate the history locally. The generator ignores
its own update commits so rerunning it on the same history produces the same file.
