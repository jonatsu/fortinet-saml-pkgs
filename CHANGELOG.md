# Changelog

Each release here is one package at one version, so a heading names both. The format follows
[Keep a Changelog 1.1.0](https://keepachangelog.com/en/1.1.0/), adapted to that.

A version such as `9.12+git263.2592caa8-3.3+fortisaml3` reads as the upstream release and the commit the build starts
from, Ubuntu's packaging revision, and this repository's build number after `+fortisaml`. The build number starts at 1
for each new upstream base and grows with every change to the patches or the build. Semantic Versioning doesn't apply,
because the upstream version is OpenConnect's, not this repository's.

## [Unreleased]

### Added

- openconnect `9.12+git263.2592caa8-3.3+fortisaml3`, compared with Ubuntu 26.04's `9.12-3.3`:
  - Sign in to a FortiGate gateway with SAML, from GNOME's network settings or with `openconnect --saml-login`, through
    the unmerged [merge request !632](https://gitlab.com/openconnect/openconnect/-/merge_requests/632).
  - When GNOME's dialog offers both, the sign-in opens in your default browser rather than the dialog's own web view,
    so an existing single sign-on session carries over.
  - A gateway address that points at `/remote/saml/start?realm=NAME` chooses SAML; any other address keeps the normal
    login and its SAML detection.
  - The build starts from upstream commit `2592caa8`, 263 commits after the 9.12 release, which already contains
    Ubuntu's three patches.
