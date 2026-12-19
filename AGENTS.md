# Agent Instructions

This repository builds patched Ubuntu `.deb` packages of OpenConnect for FortiGate SAML login. It holds patch series and
build files, never upstream source. `README.md` says what the packages do and who they are for.

## Gotchas

- Never edit a file under `*/patches/` by hand. Change the commit in an upstream clone with the patches applied, then
  re-export the whole series with `git format-patch --no-signature -o <package>/patches <base>..HEAD`.
- Write patch code in the upstream project's own style (tabs, C comments, its naming), not this repository's.
- Every change to a package's patches or build bumps the `+fortisaml` number in its `package.conf` and adds a
  `CHANGELOG.md` entry; the release workflow fails a tag that differs from `package_version`.
- `build.sh` fails when a `skip_ubuntu_patches` entry is missing from Ubuntu's series. Re-check the list when the
  Ubuntu version changes; never silence the check.
- A pushed `openconnect/*` tag publishes a release. The GitHub ruleset "Release tags" lets only repository admins
  create, move, or delete those tags.
- `*.patch` files are exempt from EditorConfig, whitespace fixers, and Git's whitespace handling on purpose.

## Orientation

- Bash (`build.sh`) runs inside the `Dockerfile`'s `ubuntu:26.04` stage, pinned by digest. GitHub Actions pins actions
  by commit.
- `just build openconnect` builds into `out/openconnect/`, the same way `.github/workflows/release.yml` does on a tag.
- `pre-commit run --all-files` runs every hook; run it, and the build when a patch or build file changed, before
  calling work done.
- After a workflow change, run `actionlint` and `uvx zizmor --offline --persona=auditor .github/workflows/`.
- `openconnect/`: `package.conf` (pins and version) and `patches/`.
- `CHANGELOG.md` follows Keep a Changelog, with headings that name the package and version.
