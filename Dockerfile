# syntax=docker/dockerfile:1
# Builds one package's .deb files for Ubuntu 26.04. Pick the package with
# --build-arg PACKAGE=<directory>, and export the result with the export
# stage, as the justfile's build recipe does:
#   docker build --build-arg PACKAGE=openconnect --target export \
#     --output type=local,dest=out/openconnect .

# ubuntu:26.04, pinned to its multi-platform index.
FROM ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd AS build

# deb-src lines for apt-get source; the build tools that every package needs.
RUN sed -i 's/^Types: deb$/Types: deb deb-src/' /etc/apt/sources.list.d/ubuntu.sources \
    && apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install --yes --no-install-recommends \
        ca-certificates devscripts dpkg-dev equivs git patch xz-utils

COPY build.sh /usr/local/bin/build.sh
ARG PACKAGE
COPY ${PACKAGE}/ /package/
RUN DEBIAN_FRONTEND=noninteractive build.sh /package /out

FROM scratch AS export
COPY --from=build /out/ /
