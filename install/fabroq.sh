#!/bin/sh
# fabroq — the thin run-it-yourself launcher (PUBLIC shim; FABROQ-765).
#
# This script is the ENTIRE public surface of the CLI. It contains NO engine: no planner,
# no verifier, no checker, no prompts, no secrets. It only knows how to:
#   1. `fabroq login`  — sign in on the website (the key to the signed-in download),
#   2. ensure the engine RUNTIME is present — AUTHED-download host-runtime-<plat>-<arch>.zip
#      from the api (api.fabroq.com/engine/runtime) using your token, verify its SHA-256,
#      and extract it to a machine-local dir (downloaded ONCE; cached after),
#   3. delegate every other command (`up`, `down`, `status`, `chat`, `pair`, …) to the REAL
#      `fabroqctl` that lives INSIDE the downloaded runtime.
#
# The engine belongs to the paid Engine Pro plan and is not public: it is fetched only for a
# signed-in (and, when the server requires it, entitled) account. An anonymous download is
# rejected by the api with 401. POSIX sh; works on macOS and Linux.
set -eu

FABROQ_API="${FABROQ_API:-https://api.fabroq.com}"
FABROQ_SITE="${FABROQ_SITE:-https://fabroq.com}"
FABROQ_PREFIX="${FABROQ_PREFIX:-$HOME/.fabroq}"
RUNTIME_DIR="${FABROQ_HOST_RUNTIME_DIR:-$FABROQ_PREFIX/engine-runtime}"
TOKEN_FILE="${FABROQ_TOKEN_FILE:-$FABROQ_PREFIX/token}"
UA="fabroq-cli/1.0"   # a clean, identifiable UA (NOT curl/wget — the api bot filter blocks those)

say()  { printf '%s\n' "$*"; }
err()  { printf '%s\n' "$*" >&2; }
die()  { err "fabroq: $*"; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

# ---- platform / arch (the node process.platform/arch the artifact is named for) ----------
detect_platform() {
  case "$(uname -s 2>/dev/null || echo unknown)" in
    Darwin) echo macos ;; Linux) echo linux ;; *) echo unsupported ;;
  esac
}
# The host-runtime artifact uses node's process.platform: darwin|linux (win32 is the .ps1 path).
artifact_platform() {
  case "$(uname -s 2>/dev/null)" in Darwin) echo darwin ;; *) echo linux ;; esac
}
artifact_arch() {
  case "$(uname -m 2>/dev/null)" in
    arm64|aarch64) echo arm64 ;; x86_64|amd64) echo x64 ;; *) echo x64 ;;
  esac
}

# ---- token ---------------------------------------------------------------------------------
read_token() {
  if [ -n "${FABROQ_TOKEN:-}" ]; then printf '%s' "$FABROQ_TOKEN"; return 0; fi
  if [ -f "$TOKEN_FILE" ]; then cat "$TOKEN_FILE"; return 0; fi
  return 1
}

signed_curl() {  # curl with the sign-in in $tok. It goes in through standard input, so the list of running programs never shows it.
  case "$tok" in ''|*[!A-Za-z0-9._~+/=-]*) die "the saved or given sign-in is not usable. Run: fabroq login" ;; esac
  printf 'header = "Authorization: Bearer %s"\n' "$tok" | curl -K - -s -A "$UA" "$@"
}

json_field() {   # json_field <name>: one text or number field of the JSON on standard input
  tr -d '\n' | sed -n 's/.*"'"$1"'"[[:space:]]*:[[:space:]]*"\{0,1\}\([^",}]*\).*/\1/p' |
    sed 's/\\u002[Bb]/+/g; s/\\u003[Dd]/=/g; s/\\u0026/\&/g; s#\\/#/#g'   # the service may write + = & / this way
}

post_json() {    # post_json <path> <body>: the answer, then the HTTP code on a line of its own
  printf '%s' "$2" | curl -s -A "$UA" --max-time 20 -X POST -H 'Content-Type: application/json' \
    --data-binary @- -w '\n%{http_code}' "$FABROQ_API$1" || true
}

device_login() {
  # Sign in on the website: this program shows a code, you approve it there. No password is asked for here.
  # The sign-in is needed for one download only, so the longer-lived refresh token is not kept.
  have curl || die "curl is required."
  LC_ALL=C   # the checks below mean plain letters only
  answer="$(post_json /api/auth/device/start '{"client":"fabroq-launcher"}')"
  code="$(printf '%s' "$answer" | tail -n1)"; body="$(printf '%s\n' "$answer" | sed '$d')"
  case "$code" in
    200|201) : ;;
    403|404|405|501|503) die "signing in for this launcher is not open yet, so the engine cannot be downloaded today. Nothing was saved. You can use Fabroq in the browser: https://fabroq.com" ;;
    *) die "the sign-in could not start (HTTP $code). Nothing was saved. Try again later." ;;
  esac
  user_code="$(printf '%s' "$body" | json_field user_code)"
  secret="$(printf '%s' "$body" | json_field device_code)"
  page="$(printf '%s' "$body" | json_field verification_uri)"
  every="$(printf '%s' "$body" | json_field interval)"; left="$(printf '%s' "$body" | json_field expires_in)"
  case "$every" in ''|*[!0-9]*|0|0*|???*) every=5 ;; esac
  case "$left" in ''|*[!0-9]*|0*|?????*) left=600 ;; esac
  case "$user_code" in ''|*[!A-Z0-9-]*) page="" ;; esac
  case "$secret" in ''|*[!A-Za-z0-9._~+/=-]*) page="" ;; esac
  case "$page" in *[!A-Za-z0-9._~:/?#@!$\&\'\(\)*+,\;=%-]*) page="" ;; esac   # no control signs reach the terminal
  case "$page" in "$FABROQ_SITE"/*) : ;; *) die "the service sent a sign-in this launcher does not accept. Nothing was saved." ;; esac
  say "Sign in on the website: $page"
  say "Enter this code there: $user_code"
  say "Waiting for your approval. Ctrl+C cancels."
  while [ "$left" -gt 0 ]; do
    sleep "$every"; left=$((left - every))
    answer="$(post_json /api/auth/device/token "{\"device_code\":\"$secret\"}")"
    code="$(printf '%s' "$answer" | tail -n1)"; body="$(printf '%s\n' "$answer" | sed '$d')"
    if [ "$code" = 400 ]; then   # the usual form of this sign-in (RFC 8628) says everything with 400 and a word
      case "$(printf '%s' "$body" | json_field error)" in
        authorization_pending) code=428 ;; slow_down) code=429 ;; access_denied) code=403 ;; expired_token) code=410 ;;
      esac
    fi
    case "$code" in
      200|201) tok="$(printf '%s' "$body" | json_field accessToken)"; [ -n "$tok" ] || die "the service sent no sign-in. Nothing was saved."; return 0 ;;
      428|000|5??) : ;;
      429) every=$((every + 5)) ;;
      403) die "the sign-in was refused on the website. Nothing was saved." ;;
      410) break ;;
      *) die "the sign-in could not be finished (HTTP $code). Nothing was saved." ;;
    esac
  done
  die "the code ended without an approval. Run: fabroq login"
}

cmd_login() {
  # `fabroq login`: sign in on the website with a code.
  # `fabroq login --token <token>` or FABROQ_TOKEN=<token> fabroq login: no questions, for scripts.
  tok="${FABROQ_TOKEN:-}"
  if [ "${1:-}" = "--token" ]; then
    [ -n "${2:-}" ] || die "no token given. Run: fabroq login"
    tok="$2"
  fi
  [ -n "$tok" ] || device_login
  case "$tok" in *[!A-Za-z0-9._~+/=-]*) die "that sign-in has signs a sign-in cannot have. Nothing was saved. Run: fabroq login" ;; esac
  mkdir -p "$FABROQ_PREFIX"
  ( umask 077; rm -f "$TOKEN_FILE"; printf '%s' "$tok" > "$TOKEN_FILE" )
  # Verify the token is accepted by the api before claiming success.
  code="$(signed_curl -o /dev/null -w '%{http_code}' "$FABROQ_API/me" || true)"
  case "$code" in
    200) say "Signed in. Your sign-in is saved to $TOKEN_FILE." ;;
    401|403) rm -f "$TOKEN_FILE"; die "the service did not accept that sign-in (HTTP $code). Nothing was saved. Run: fabroq login" ;;
    *) say "Saved to $TOKEN_FILE, but $FABROQ_API could not be reached to check it (HTTP $code)." ;;
  esac
}

# ---- ensure the engine runtime (AUTHED download → verify → extract) ------------------------
ensure_runtime() {
  if [ -f "$RUNTIME_DIR/manifest.json" ]; then return 0; fi   # cached; downloaded once
  tok="$(read_token)" || die "not signed in. Run: fabroq login"
  plat="$(artifact_platform)"; arch="$(artifact_arch)"
  url="${FABROQ_HOST_RUNTIME_URL:-$FABROQ_API/engine/runtime?platform=$plat&arch=$arch}"
  shaurl="${FABROQ_HOST_RUNTIME_SHA_URL:-$FABROQ_API/engine/runtime/sha256?platform=$plat&arch=$arch}"
  have curl || die "curl is required."
  have unzip || die "unzip is required to install the engine runtime."

  mkdir -p "$FABROQ_PREFIX"
  zip="$FABROQ_PREFIX/host-runtime.download.$$.zip"
  tmp="$FABROQ_PREFIX/host-runtime.tmp.$$"
  rm -rf "$zip" "$tmp"
  lock="$RUNTIME_DIR.lock"; locked=""
  trap 'rm -rf "$zip" "$tmp"; [ -z "$locked" ] || rmdir "$lock" 2>/dev/null || true' EXIT
  trap 'exit 129' HUP; trap 'exit 130' INT; trap 'exit 143' TERM   # a cancelled download leaves nothing behind

  say "Downloading the Fabroq engine runtime (signed in)…"
  code="$(signed_curl -L -w '%{http_code}' -o "$zip" "$url")" || code=000
  case "$code" in
    200) : ;;
    401) die "the runtime download was refused — you're not signed in (HTTP 401). Run: fabroq login" ;;
    403) die "this account isn't entitled to the engine runtime yet (HTTP 403). It comes with Engine Pro. To ask about Engine Pro, email contact@fabroq.com" ;;
    404|503) die "no engine download is available for $plat-$arch yet (HTTP $code). Nothing was changed." ;;
    *)   die "runtime download failed (HTTP $code)." ;;
  esac

  # Verify the SHA-256 (the api serves the digest to the same signed-in account). No checksum, no install.
  expected="$(signed_curl -f "$shaurl" 2>/dev/null | tr 'A-F' 'a-f' | tr -c 'a-f0-9' '\n' | grep -E '^[a-f0-9]{64}$' | head -n1 || true)"
  [ -n "$expected" ] || die "the checksum of the engine download could not be read, so nothing was installed. Try again later."
  actual="$( { sha256sum "$zip" 2>/dev/null || shasum -a 256 "$zip"; } | cut -d' ' -f1 )"
  [ "$actual" = "$expected" ] || die "runtime checksum mismatch (expected ${expected%${expected#????????}}…, got ${actual%${actual#????????}}…)."
  say "Checksum OK."

  say "Installing the engine runtime…"
  mkdir -p "$tmp"; unzip -q -o "$zip" -d "$tmp"
  root="$tmp"; [ -f "$root/manifest.json" ] || root="$(dirname "$(find "$tmp" -maxdepth 2 -name manifest.json | head -n1)")"
  [ -f "$root/manifest.json" ] || die "runtime archive is missing manifest.json."
  # Two starts at once: one puts its engine in place, the other uses that one. A finished engine is never replaced.
  mkdir -p "$(dirname "$RUNTIME_DIR")"; tries=0
  until mkdir "$lock" 2>/dev/null; do
    [ ! -f "$RUNTIME_DIR/manifest.json" ] || break
    tries=$((tries + 1)); [ "$tries" -le 60 ] || die "another start is still installing the engine. If none is running, remove the folder $lock and try again."
    sleep 1
  done
  if [ ! -f "$RUNTIME_DIR/manifest.json" ]; then locked=1; rm -rf "$RUNTIME_DIR"; mv "$root" "$RUNTIME_DIR"; fi
  rmdir "$lock" 2>/dev/null || true; locked=""
  [ -f "$RUNTIME_DIR/manifest.json" ] || die "runtime failed validation after extract."
  rm -rf "$zip" "$tmp"; trap - EXIT HUP INT TERM
  say "Engine runtime ready at $RUNTIME_DIR"
}

# ---- resolve the bundled interpreter + delegate to fabroqctl -------------------------------
bundled_python() {
  for p in "$RUNTIME_DIR/python/bin/python3" "$RUNTIME_DIR/python/bin/python" "$RUNTIME_DIR/python/python.exe"; do
    [ -x "$p" ] && { echo "$p"; return 0; }
  done
  return 1
}

run_fabroqctl() {
  py="$(bundled_python)" || die "the bundled Python was not found in $RUNTIME_DIR."
  ocdir="$RUNTIME_DIR/openclaw/node_modules/openclaw"
  nodedir="$RUNTIME_DIR/node"
  export PYTHONPATH="$RUNTIME_DIR/engine${PYTHONPATH:+:$PYTHONPATH}"
  export PYTHONIOENCODING="utf-8"
  [ -d "$ocdir" ] && export FABROQ_OPENCLAW_DIR="$ocdir"
  [ -d "$nodedir" ] && export PATH="$nodedir:$PATH"
  exec "$py" -m fabroqctl "$@"
}

case "${1:-}" in
  login)  shift; cmd_login "$@" ;;
  ""|-h|--help|help)
    say "fabroq — run your own AI."
    say ""
    say "  fabroq login            Sign in on the website."
    say "  fabroq up               Download (once) + start the gateway + engine."
    say "  fabroq down             Stop the local gateway + engine."
    say "  fabroq status           Show gateway/engine health."
    say "  fabroq <cmd> …          Any other command runs in the downloaded engine runtime."
    ;;
  --version|-V)
    say "Fabroq run-it-yourself launcher 1.1. The engine has its own version, shown by: fabroq status" ;;
  *) ensure_runtime; run_fabroqctl "$@" ;;
esac
