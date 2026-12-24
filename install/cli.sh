#!/bin/sh
# Fabroq command line. Downloads one release, checks it, installs it for this user.
set -eu
fail() { echo "fabroq: $1" >&2; exit 1; }
VERSION="0.13.21"
case "$(uname -s):$(uname -m)" in
  Darwin:arm64) TARGET=macos-arm64; SHA256="7cc9e4a8b1d4a4bfc1a99a27b1cae694db4345fd2aa04b3e5bd541ce85647c5c" ;;
  Linux:x86_64|Linux:amd64) TARGET=linux-x86_64; SHA256="49049caa949c93cc99b7b706ed1f8e6bbe6c69894fa6a34bcfa88e3aed82fd06" ;;
  Linux:aarch64|Linux:arm64) TARGET=linux-aarch64; SHA256="7c45b4f3af2ec6623800b725c54e6b6f10f8961037f318ce0ae3997ce024c33c" ;;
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
