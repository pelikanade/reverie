#!/usr/bin/env bash
set -euo pipefail

# https://gitlab.com/scratch-er/fcitx5-breeze recommends Arch's prebuilt
# assets. Extract only theme data, without installing a foreign package.
archive=$(mktemp)
trap 'rm -f "$archive"' EXIT
curl -fsSL --retry 3 \
  https://archive.archlinux.org/packages/f/fcitx5-breeze/fcitx5-breeze-3.1.0-1-any.pkg.tar.zst \
  -o "$archive"
echo "a042d3f563d1f5f4d4bf69f7b0e7556c09f5072bef0e1f6b3f32c2f57bf8adb4  $archive" | sha256sum -c -
tar --no-same-owner -xf "$archive" -C / \
  usr/share/fcitx5/themes/breeze-opaque-{light,dark}-blue/
