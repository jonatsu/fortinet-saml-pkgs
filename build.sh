#!/usr/bin/env bash
# Builds one package's .deb files inside the Dockerfile's build stage: the
# pinned upstream commit, Ubuntu's debian/ directory for it, Ubuntu's patches
# minus the skipped ones, then this repository's patch series.
#
# Usage: build.sh PACKAGE_DIR OUTPUT_DIR
#   PACKAGE_DIR holds package.conf and patches/; OUTPUT_DIR receives the .deb
#   files and the build log.
set -euo pipefail

die() {
  printf 'build.sh: %s\n' "$*" >&2
  exit 1
}

(($# == 2)) || die 'usage: build.sh PACKAGE_DIR OUTPUT_DIR'
package_dir=$1
output_dir=$2
[[ -f ${package_dir}/package.conf ]] || die "no package.conf in ${package_dir}"

# package.conf may leave skip_ubuntu_patches unset when it skips none.
skip_ubuntu_patches=()
# shellcheck source=openconnect/package.conf
source "${package_dir}/package.conf"
for name in source_package upstream_url upstream_commit ubuntu_version package_version; do
  [[ -n ${!name:-} ]] || die "package.conf does not set ${name}"
done

work=$(mktemp -d)
cd "${work}"

# The exact commit; its hash verifies the tree.
git init -q src
git -C src fetch -q --depth 1 "${upstream_url}" "${upstream_commit}"
git -C src checkout -q FETCH_HEAD
rm -rf src/.git

# apt checks the files against the signed archive index, so dpkg-source's
# warning that it cannot verify the uploader's signature is expected.
apt-get source -qq --download-only "${source_package}=${ubuntu_version}"
dpkg-source -x "${source_package}_${ubuntu_version}.dsc" ubuntu > /dev/null
cp -a ubuntu/debian src/debian

cd src
# A skip entry that names no patch in the series is stale, so it fails the
# build rather than hiding a change in Ubuntu's package.
declare -A unused_skips=()
for skipped in "${skip_ubuntu_patches[@]}"; do
  unused_skips[${skipped}]=1
done
if [[ -f debian/patches/series ]]; then
  while read -r patch _; do
    [[ -z ${patch} || ${patch} == \#* ]] && continue
    if [[ -v unused_skips[${patch}] ]]; then
      unset "unused_skips[${patch}]"
      printf 'Skipping Ubuntu patch %s\n' "${patch}"
    else
      printf 'Applying Ubuntu patch %s\n' "${patch}"
      patch -p1 -s -f < "debian/patches/${patch}"
    fi
  done < debian/patches/series
  rm -r debian/patches
fi
((${#unused_skips[@]} == 0)) || die "skipped patches not in Ubuntu's series: ${!unused_skips[*]}"

for patch in "${package_dir}"/patches/*.patch; do
  printf 'Applying %s\n' "${patch##*/}"
  patch -p1 -s -f < "${patch}"
done

mk-build-deps --install --remove \
  --tool 'apt-get --yes --quiet --no-install-recommends' debian/control > /dev/null

export DEBFULLNAME='fortinet-saml-pkgs' DEBEMAIL='fortinet-saml-pkgs@localhost'
# shellcheck source=/dev/null disable=SC2154 # os-release sets VERSION_CODENAME.
codename=$(. /etc/os-release && printf '%s' "${VERSION_CODENAME}")
dch --newversion "${package_version}" --distribution "${codename}" \
  "Rebuilt with the fortinet-saml-pkgs patch series."

mkdir -p "${output_dir}"
if ! DEB_BUILD_OPTIONS="parallel=$(nproc)" dpkg-buildpackage -b -us -uc \
  > "${output_dir}/build.log" 2>&1; then
  tail -n 60 "${output_dir}/build.log" >&2
  die "dpkg-buildpackage failed; see build.log"
fi
cp ../*.deb "${output_dir}/"
