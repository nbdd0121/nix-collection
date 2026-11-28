#!/usr/bin/env bash
set -euo pipefail

ver=$(
  git ls-remote --tags https://github.com/herd/herdtools7.git \
    | awk -F'refs/tags/' '$2 ~ /^[0-9]+\.[0-9]+(\.[0-9]+)?$/ { print $2 }' \
    | sort -V \
    | tail -n1
)

exec nix-update --flake "${UPDATE_NIX_ATTR_PATH:-herdtools7}" --version "$ver"
