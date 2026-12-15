#!/bin/sh
# Fabroq command line, beta. Downloads one release, checks it, installs it for this user.
set -eu
VERSION="0.9.11"
SHA256="b91f1fcdd2be1c9bf94d380180fbc85f0d790257a3488e0b40c1216f5427a243"
NAME="fabroq-cli-$VERSION-macos-arm64"
URL="${FABROQ_CLI_URL:-https://github.com/loaitayem/fabroq-downloads/releases/download/cli-v$VERSION/$NAME.tar.gz}"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
curl -fsSL --retry 2 -o "$TMP/$NAME.tar.gz" "$URL"
echo "$SHA256  $TMP/$NAME.tar.gz" | shasum -a 256 -c - >/dev/null 2>&1 || { echo "fabroq: the download does not match its checksum. Nothing was installed." >&2; exit 1; }
tar -xzf "$TMP/$NAME.tar.gz" -C "$TMP"
sh "$TMP/$NAME/install.sh"
