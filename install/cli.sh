#!/bin/sh
# Fabroq command line. Downloads one release, checks it, installs it for this user.
set -eu
VERSION="0.12.1"
SHA256="b0ed94aaacaa5e9ee93476fe82dec2dbf12bb4eeaaa77ccc8745ef49e89d5f9a"
NAME="fabroq-cli-$VERSION-macos-arm64"
URL="${FABROQ_CLI_URL:-https://github.com/loaitayem/fabroq-downloads/releases/download/cli-v$VERSION/$NAME.tar.gz}"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
curl -fsSL --retry 2 -o "$TMP/$NAME.tar.gz" "$URL"
echo "$SHA256  $TMP/$NAME.tar.gz" | shasum -a 256 -c - >/dev/null 2>&1 || { echo "fabroq: the download does not match its checksum. Nothing was installed." >&2; exit 1; }
tar -xzf "$TMP/$NAME.tar.gz" -C "$TMP"
sh "$TMP/$NAME/install.sh"
