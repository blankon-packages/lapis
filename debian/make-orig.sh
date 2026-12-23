#!/bin/sh
# Builds the upstream tarballs for this package into the parent directory:
#   lapis_<ver>+ds.orig.tar.xz         upstream tag minus Files-Excluded
#   lapis_<ver>+ds.orig-vendor.tar.xz  Go modules from `go mod vendor`
# Usage: debian/make-orig.sh [UPSTREAM_VERSION]   (default: from debian/changelog)
set -eu
cd "$(dirname "$0")/.."
pkgdir=$PWD
ver=${1:-$(dpkg-parsechangelog -SVersion | sed -e 's/^[0-9]*://' -e 's/-[^-]*$//' -e 's/+ds.*$//')}
out=$(dirname "$pkgdir")
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

git clone -q --depth 1 --branch "v$ver" https://github.com/igos-nusantara/lapis "$tmp/src"
cd "$tmp/src"
# Prebuilt Android libraries; debian/rules rebuilds them from csrc/hook.c.
rm -f internal/hwchook/liblapis_hwc-*.so
# Development-only files that are not part of the build.
rm -rf .claude

GOTOOLCHAIN=${GOTOOLCHAIN:-auto} GOFLAGS=-mod=mod go mod vendor
date=$(git log -1 --format=%cI)
common="--sort=name --owner=0 --group=0 --numeric-owner --mtime=$date"
# shellcheck disable=SC2086
tar $common -C "$tmp/src" -cJf "$out/lapis_$ver+ds.orig-vendor.tar.xz" vendor
rm -rf vendor .git
mv "$tmp/src" "$tmp/lapis-$ver"
# shellcheck disable=SC2086
tar $common -C "$tmp" -cJf "$out/lapis_$ver+ds.orig.tar.xz" "lapis-$ver"
ls -l "$out"/lapis_"$ver"+ds.orig*.tar.xz
