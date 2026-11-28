#!/usr/bin/env bash
set -euo pipefail

old="${UPDATE_NIX_OLD_VERSION:-}"
latest=$(
  curl -sSfL "https://api.github.com/repos/project-chip/connectedhomeip/releases?per_page=30" \
    | jq -r '.[] | select(.prerelease == false and .draft == false) | .tag_name | select(test("^v[0-9]+\\.[0-9]+\\.[0-9]+\\.[0-9]+$")) | ltrimstr("v")' \
    | sort -V \
    | tail -n1
)

[[ -z "$latest" || "$latest" == "$old" ]] && exit 0

nix-update --flake "${UPDATE_NIX_ATTR_PATH:-chip-tool}" --version "$latest"
echo "WARNING: chip-tool updated $old -> $latest; check openthreadSrc and fetchedSubmoduleSources in pkgs/chip-tool/default.nix" >&2
exit 1
