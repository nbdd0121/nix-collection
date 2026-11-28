#!/usr/bin/env bash
set -euo pipefail

ver=$(
  git ls-remote --tags https://tangled.org/janantos.tngl.sh/brow6el.git \
    | awk -F'refs/tags/v' '$2 ~ /^[0-9]+\.[0-9]+\.[0-9]+$/ { print $2 }' \
    | sort -V \
    | tail -n1
)

exec nix-update --flake "${UPDATE_NIX_ATTR_PATH:-brow6el}" --version "$ver"
