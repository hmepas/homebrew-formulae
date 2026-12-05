#!/usr/bin/env bash
# Update Formula/<name>.rb to a new release: swaps the version in its url and refreshes sha256.
# Works for source tarballs (archive/refs/tags/vX.Y.Z.tar.gz) and release assets
# (releases/download/vX.Y.Z/<name>-X.Y.Z-arm64.zip) alike: the url keeps its shape.
# Usage: scripts/update-formula.sh <name> <version>   (e.g. obi 0.2.2 — the tag or release must exist)
set -euo pipefail

NAME="${1:?usage: update-formula.sh <name> <version>}"
VERSION="${2:?usage: update-formula.sh <name> <version>}"
FORMULA="$(cd "$(dirname "$0")/.." && pwd)/Formula/${NAME}.rb"

OLD_URL=$(sed -nE 's|^  url "([^"]+)"|\1|p' "$FORMULA" | head -1)
OLD_VERSION=$(sed -nE 's,.*/v([0-9][^/]*)(/|\.tar\.gz).*,\1,p' <<<"$OLD_URL")
[[ -n "$OLD_VERSION" ]] || { echo "cannot find vX.Y.Z in ${OLD_URL}" >&2; exit 1; }
URL="${OLD_URL//$OLD_VERSION/$VERSION}"

echo "Fetching ${URL} ..."
SHA=$(curl -fsSL "$URL" | shasum -a 256 | awk '{print $1}')

sed -i '' "s|^  url \"${OLD_URL}\"|  url \"${URL}\"|" "$FORMULA"
sed -i '' -E "s|^  sha256 \"[0-9a-f]+\"|  sha256 \"${SHA}\"|" "$FORMULA"

echo "Updated ${NAME}.rb: ${OLD_VERSION} -> ${VERSION}, sha256 ${SHA}"
