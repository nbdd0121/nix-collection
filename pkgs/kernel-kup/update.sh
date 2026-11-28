#!/usr/bin/env bash
set -euo pipefail

ver=$(
  git ls-remote --tags git://git.kernel.org/pub/scm/utils/kup/kup.git \
    | awk -F'refs/tags/kup-' '$2 ~ /^[0-9]+\.[0-9]+(\.[0-9]+)?$/ { print $2 }' \
    | sort -V \
    | tail -n1
)

exec nix-update --flake "${UPDATE_NIX_ATTR_PATH:-kernel-kup}" --version "$ver"
