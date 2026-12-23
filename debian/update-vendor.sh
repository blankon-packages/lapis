#!/bin/sh
# Regenerates debian/vendor (the Go modules lapis needs) from the upstream
# tag matching debian/changelog. The build runs offline (pbuilder has no
# network), and irgsh only ships the plain upstream tree as the orig
# tarball, so the modules live in the packaging repository.
# Usage: debian/update-vendor.sh [UPSTREAM_VERSION]
set -eu
cd "$(dirname "$0")/.."
ver=${1:-$(dpkg-parsechangelog -SVersion | sed -e 's/^[0-9]*://' -e 's/-[^-]*$//')}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git clone -q --depth 1 --branch "v$ver" https://github.com/igos-nusantara/lapis "$tmp/src"
(cd "$tmp/src" && GOFLAGS=-mod=mod go mod vendor)
rm -rf debian/vendor
mv "$tmp/src/vendor" debian/vendor
echo "debian/vendor updated for lapis $ver"
