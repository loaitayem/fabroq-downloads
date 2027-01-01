#!/bin/sh
fabroq_prepare()
{ # Fabroq command line. Downloads one release, checks it, installs it for this user.
# The braces make the shell read all of it before it starts: half a download of this script is an error and does nothing.
set -eu
fail() { echo "fabroq: $1" >&2; exit 1; }
VERSION="0.14.1"
case "$(uname -s):$(uname -m)" in
  Darwin:arm64) TARGET=macos-arm64; SHA256="955dc208a92150c7f0472365efe98806c9179fbaa177c1afbec09676ec4ef618" ;;
  Linux:x86_64|Linux:amd64) TARGET=linux-x86_64; SHA256="635dd714f5e9ab6488fad05d1f56c0ae6a7b7302da62749b1c299f08585a8cb7" ;;
  Linux:aarch64|Linux:arm64) TARGET=linux-aarch64; SHA256="6376e6526dd96dee0bad71f70e26257384c6a85d9a3e560e0bb4adf2090b90f0" ;;
  # Windows will use a separate installer.
  *) fail "Fabroq CLI supports Linux on x86_64 or ARM64 and macOS on Apple silicon." ;;
esac
[ -n "${HOME:-}" ] || fail "HOME is not set. Set it to the full path of your home folder and try again. Nothing was installed."
if [ "$HOME" = / ]; then fail "HOME is set to the root directory (/). Set it to the full path of your home folder and try again. Nothing was installed."; fi
case "$HOME" in
  /?*) ;;
  /*) fail "HOME cannot be read as a full path. Set it to the full path of your home folder and try again. Nothing was installed." ;;
  *) fail "HOME is not a full path. Set it to the full path of your home folder and try again. Nothing was installed." ;;
esac
if [ "$HOME" -ef / ]; then fail "HOME is set to the root directory (/). Set it to the full path of your home folder and try again. Nothing was installed."; fi
NAME="fabroq-cli-$VERSION-$TARGET"
URL="${FABROQ_CLI_URL:-https://github.com/loaitayem/fabroq-downloads/releases/download/cli-v$VERSION/$NAME.tar.gz}"
no_room() { fail "cannot write in your home folder $HOME. It may be missing, the disk may be full, or you may not be allowed to write there. Nothing was installed."; }
TMP=$(mktemp -d "$HOME/.fabroq-download.XXXXXXXX" 2>/dev/null) || no_room
trap 'rm -rf "$TMP"' EXIT
trap 'exit 1' HUP INT TERM
{ echo "Fabroq CLI installer, temporary files" > "$TMP/.fabroq-stage"; } 2>/dev/null || no_room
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
}
fabroq_prepare
sh "$TMP/$NAME/install.sh"
