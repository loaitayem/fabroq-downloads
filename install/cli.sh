#!/bin/sh
# Fabroq command line. Downloads one release, checks it, installs it for this user.
set -eu
fail() { echo "fabroq: $1" >&2; exit 1; }
VERSION="0.13.13"
case "$(uname -s):$(uname -m)" in
  Darwin:arm64) TARGET=macos-arm64; SHA256="396b53c2c3689cedf6332b7500fc97f3486135110990b5aa19302fa427bd19c3" ;;
  Linux:x86_64|Linux:amd64) TARGET=linux-x86_64; SHA256="bcffc53bf4a4c67387b5fa4079bf1b71ad06e55b3fd0699c33d819d91b5c78b8" ;;
  Linux:aarch64|Linux:arm64) TARGET=linux-aarch64; SHA256="f4c14d20f3c5127d86fbeeb85cb244e02b03f8e4ae436fe7bc0ed5d14b6e4e9c" ;;
  # Windows will use a separate installer.
  *) fail "Fabroq CLI supports Linux on x86_64 or ARM64 and macOS on Apple silicon." ;;
esac
case "${HOME:-}" in /?*) ;; *) fail "HOME must be your own home folder." ;; esac
NAME="fabroq-cli-$VERSION-$TARGET"
URL="${FABROQ_CLI_URL:-https://github.com/loaitayem/fabroq-downloads/releases/download/cli-v$VERSION/$NAME.tar.gz}"
TMP=$(mktemp -d "$HOME/.fabroq-download.XXXXXXXX")
trap 'rm -rf "$TMP"' EXIT
trap 'exit 1' HUP INT TERM
echo "Fabroq CLI installer, temporary files" > "$TMP/.fabroq-stage"
FILE="$TMP/$NAME.tar.gz"
if command -v curl >/dev/null 2>&1; then
  curl -qfsSL --retry 2 -o "$FILE" "$URL"
elif [ "${URL#file:///}" != "$URL" ]; then
  cp "${URL#file://}" "$FILE"
elif command -v wget >/dev/null 2>&1; then
  wget -q -O "$FILE" "$URL"
else
  fail "Install curl or wget to download Fabroq."
fi
if command -v sha256sum >/dev/null 2>&1; then
  ACTUAL=$(sha256sum < "$FILE")
elif command -v shasum >/dev/null 2>&1; then
  ACTUAL=$(shasum -a 256 < "$FILE")
else
  fail "Install sha256sum or shasum to verify Fabroq."
fi
[ "${ACTUAL%% *}" = "$SHA256" ] || fail "The download does not match its checksum. Nothing was installed."
tar -xzf "$FILE" -C "$TMP"
sh "$TMP/$NAME/install.sh"
