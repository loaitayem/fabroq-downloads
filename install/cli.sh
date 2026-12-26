#!/bin/sh
# Fabroq command line. Downloads one release, checks it, installs it for this user.
set -eu
fail() { echo "fabroq: $1" >&2; exit 1; }
VERSION="0.13.24"
case "$(uname -s):$(uname -m)" in
  Darwin:arm64) TARGET=macos-arm64; SHA256="e691ad234e3f5168ccbd5ddf61fe4e0f8f45b03a35f58d176fcd2ce6780250a7" ;;
  Linux:x86_64|Linux:amd64) TARGET=linux-x86_64; SHA256="ffc4b9f36bcfc14381f3c877546f764097c334931a73ae26b2369e5ae55ffe96" ;;
  Linux:aarch64|Linux:arm64) TARGET=linux-aarch64; SHA256="b8f6f22f33437c102c231dcd89c052cbf7bbc415a974b358ee38fc4ebb309972" ;;
  # Windows will use a separate installer.
  *) fail "Fabroq CLI supports Linux on x86_64 or ARM64 and macOS on Apple silicon." ;;
esac
case "${HOME:-}" in /?*) ;; *) fail "HOME must be your own home folder." ;; esac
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
sh "$TMP/$NAME/install.sh"
