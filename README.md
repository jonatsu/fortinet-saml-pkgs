# fortinet-saml-pkgs

Patched Ubuntu packages of [OpenConnect](https://www.infradead.org/openconnect/) that connect to a FortiGate SSL VPN
with SAML single sign-on, from GNOME's network settings, through your default browser.

Ubuntu's own OpenConnect 9.12 speaks Fortinet's protocol but cannot sign in with SAML, and Ubuntu 26.04 dropped
NetworkManager's Fortinet plugin. This repository applies the unmerged SAML support from
[OpenConnect merge request !632](https://gitlab.com/openconnect/openconnect/-/merge_requests/632), plus two small
changes of its own, to an upstream snapshot, and builds it with Ubuntu's packaging.

## Is It for You

It fits if your FortiGate VPN signs in through a SAML identity provider and you want to connect from GNOME rather than
with FortiClient or the command line.

- **Status:** I use it for one gateway, on Ubuntu 26.04 amd64. Nothing else is tested, and only that release is built.
- **Password logins** don't need it: Ubuntu's own packages already do those. These packages leave the password login
  in place for a connection that doesn't ask for SAML, as the next section shows, but I haven't tested one.
- **When the merge request lands** upstream and reaches Ubuntu, use Ubuntu's packages again and retire these.

## How a Connection Chooses SAML

GNOME's VPN dialog cannot pass OpenConnect's `--saml-login` option, so the gateway address chooses it. Point the
connection at the gateway's SAML start page, with your realm if the gateway uses one:

```text
https://vpn.example.com/remote/saml/start?realm=NAME
```

Connecting then opens the sign-in page in your default browser, which usually already holds your single sign-on
session. After the identity provider redirects to `http://127.0.0.1:8020/`, the tunnel comes up. A plain gateway
address, such as `https://vpn.example.com/`, keeps the username and password login.

## Install

Each release of this repository carries the `.deb` files and a `SHA256SUMS` file. Download the `libopenconnect5` and
`openconnect` packages of the newest `openconnect/…` release, check them, and install them:

```sh
sha256sum --check --ignore-missing SHA256SUMS
sudo apt-get install ./libopenconnect5_*.deb ./openconnect_*.deb
sudo apt-mark hold libopenconnect5 openconnect
```

The hold keeps a newer upstream release from Ubuntu from replacing them. Their versions already sort above every
Ubuntu revision of the same upstream release, such as `9.12-3.4`. The GNOME plugin comes from Ubuntu:

```sh
sudo apt-get install network-manager-openconnect-gnome
```

Then add the connection in Settings → Network → VPN → **Multi-protocol VPN client (openconnect)**: set **VPN Protocol**
to **Fortinet SSL VPN** and **Gateway** to the SAML start address above.

## Build It Yourself

You need [Docker](https://docs.docker.com/engine/install/) with BuildKit and [just](https://just.systems/). The build
runs in an `ubuntu:26.04` container and writes the packages, with their build log, to `out/openconnect/`:

```sh
just build openconnect
```

The container fetches the pinned upstream commit and Ubuntu's source package, applies the patches, and runs
`dpkg-buildpackage`. [build.sh](build.sh) is the whole procedure.

## What Is in the Repository

[openconnect/package.conf](openconnect/package.conf) pins the upstream commit, Ubuntu's source package, the Ubuntu
patches the build leaves out because upstream already has them, and the package version. The patches in
[openconnect/patches/](openconnect/patches/) apply in file name order:

| Patches | From | What they do |
| -- | -- | -- |
| 0001 to 0004 | Merge request !632 | Add Fortinet SAML login, with an external browser or the GNOME dialog's web view |
| 0005 | This repository | Prefer the external browser when the dialog offers both |
| 0006 | This repository | Take the SAML path when the gateway address points at `/remote/saml/start` |

[CHANGELOG.md](CHANGELOG.md) explains the version numbers and lists each release's changes. Pushing the tag
`openconnect/<version>` builds and publishes that release.

## License

My own files, the build script, Dockerfile, justfile, and workflow, are under the MIT license; see [LICENSE](LICENSE).
The patches modify OpenConnect and stay under its license, the GNU LGPL 2.1 or later.
