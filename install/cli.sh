#!/bin/sh
fabroq_prepare()
{ # Fabroq command line. Downloads one release, checks it, installs it for this user.
# The braces make the shell read all of it before it starts: half a download of this script is an error and does nothing.
set -eu
fail() { echo "fabroq: $1" >&2; exit 1; }
VERSION="0.13.34"
case "$(uname -s):$(uname -m)" in
  Darwin:arm64) TARGET=macos-arm64; SHA256="61769c4d44c7daabdfa732d4e2627f77433b9ce3b22f5b41ee75868d62c129cc" ;;
  Linux:x86_64|Linux:amd64) TARGET=linux-x86_64; SHA256="5eac6a2f7d8514ecae2662eec1c9513ea2c9708b65989215ff46070c1ed0daee" ;;
  Linux:aarch64|Linux:arm64) TARGET=linux-aarch64; SHA256="a522f33f7b30822cf139c0ccf109c07b90a74f4e647d594696de211feb96667e" ;;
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
