#!/bin/sh
# Fabroq command line. Downloads one release, checks it, installs it for this user.
set -eu
fail() { echo "fabroq: $1" >&2; exit 1; }
VERSION="0.13.19"
case "$(uname -s):$(uname -m)" in
  Darwin:arm64) TARGET=macos-arm64; SHA256="2f3eab74ea10c706c8a4680949069bb55dfe25320976e3adbdec436a23802098" ;;
  Linux:x86_64|Linux:amd64) TARGET=linux-x86_64; SHA256="1c502d7a694d8710b42f78fa9aa648612da4697ce82b6e995e7118390f8437de" ;;
  Linux:aarch64|Linux:arm64) TARGET=linux-aarch64; SHA256="190d8d8b6c53e178c2d7c7fa4ec9d1297952f463f81fc223cf1ecd46a0928700" ;;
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
