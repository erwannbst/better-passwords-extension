#!/bin/sh
# Self-built fork: builds the Chrome extension and the companion app from this checkout only, with
# pinned dependencies, and nothing that updates itself. See BUILD-SELF.md.
#
# Usage: scripts/build-self.sh [--sign "Apple Development: Name (ID)"]
#   Without --sign, the first codesigning identity in the keychain is used.

set -eu
cd "$(dirname "$0")/.."

# Pinned toolchain and versions. Change these only after reviewing the upstream diff.
BUN_VERSION="1.3.1"
SPARKLE_REVISION="eef1a539a373c1f1a320624b1130fc5de7b2e100" # Sparkle 2.10.0
COMPANION_VERSION="2.6.0"

identity=""
while [ $# -gt 0 ]; do
    case "$1" in
        --sign) identity="$2"; shift ;;
        *) echo "unknown option: $1" >&2; exit 2 ;;
    esac
    shift
done
if [ -z "$identity" ]; then
    identity="$(security find-identity -v -p codesigning | sed -n 's/^ *1) [0-9A-F]* "\(.*\)"$/\1/p')"
    [ -n "$identity" ] || { echo "no codesigning identity found" >&2; exit 1; }
fi

if [ -n "$(git status --porcelain)" ]; then
    echo "uncommitted changes: commit or stash them so the build matches a reviewed commit" >&2
    exit 1
fi
[ "$(bun --version)" = "$BUN_VERSION" ] || { echo "bun $BUN_VERSION expected, found $(bun --version)" >&2; exit 1; }
grep -q "\"revision\" : \"$SPARKLE_REVISION\"" apps/companion/Package.resolved \
    || { echo "apps/companion/Package.resolved doesn't pin Sparkle at $SPARKLE_REVISION" >&2; exit 1; }
echo "building $(git rev-parse HEAD)"

# JavaScript: exactly what bun.lock records (with its integrity hashes). Bun runs no dependency's
# install scripts unless package.json trusts it, and this one trusts none.
bun install --frozen-lockfile
(cd apps/extension && bun run build:chrome)

# Swift: only the versions Package.resolved records; fails instead of resolving anew.
(cd apps/companion \
    && swift package resolve --only-use-versions-from-resolved-file \
    && scripts/bundle.sh --version "$COMPANION_VERSION" --sign "$identity")

echo
echo "extension: apps/extension/.output/chrome-mv3 (load unpacked)"
echo "companion: apps/companion/dist/Better Passwords.app (copy to /Applications)"
