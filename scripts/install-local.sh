#!/usr/bin/env bash
# Symlink local sci-propos Typst packages into Typst's local preview package folder.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="0.2.0"

case "$(uname -s)" in
  Darwin) PKG_DIR="$HOME/Library/Application Support/typst/packages/preview" ;;
  *)      PKG_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/typst/packages/preview" ;;
esac

for pkg in core presentation writing poster; do
  name="sci-propos-$pkg"
  mkdir -p "$PKG_DIR/$name"
  rm -rf "$PKG_DIR/$name/$VERSION"
  ln -s "$ROOT/$pkg" "$PKG_DIR/$name/$VERSION"
  printf 'linked %s:%s -> %s/%s\n' "$name" "$VERSION" "$ROOT" "$pkg"
done
