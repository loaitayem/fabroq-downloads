#!/bin/sh
# Fabroq installer — run-it-yourself gateway host.
#   curl -fsSL https://get.fabroq.com | sh
#
# Installs the thin `fabroq` CLI launcher (a small, open downloader — no engine inside).
# You then sign in and `fabroq up`, which AUTHED-downloads your engine runtime from
# api.fabroq.com (your account only) and starts the gateway + engine locally.
#
# Why a thin launcher instead of cloning an engine repo (FABROQ-765): the Fabroq engine
# belongs to the paid Engine Pro plan and is not published (source or runtime). The
# packaged runtime is delivered ONLY to a signed-in account over an authenticated endpoint, so
# `curl|sh` works without ever exposing the engine. Safe to re-run. POSIX sh; macOS + Linux.
# Windows: irm https://get.fabroq.com/install.ps1 | iex
set -eu

FABROQ_PREFIX="${FABROQ_PREFIX:-$HOME/.fabroq}"
BIN_DIR="$FABROQ_PREFIX/bin"
# The launcher this installer drops onto your PATH. Overridable for testing against a local copy
# (FABROQ_LAUNCHER_URL=file:///path/to/fabroq.sh or a staging URL). Default = the PUBLIC raw source:
# the get.fabroq.com edge only maps / and /install.ps1, so the launcher is fetched from raw directly.
LAUNCHER_URL="${FABROQ_LAUNCHER_URL:-https://raw.githubusercontent.com/loaitayem/fabroq-downloads/main/install/fabroq.sh}"

say()  { printf '%s\n' "$*"; }
ok()   { printf '  \033[32m✓\033[0m %s\n' "$*"; }
warn() { printf '  \033[33m!\033[0m %s\n' "$*"; }
die()  { printf '  \033[31m✗ %s\033[0m\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

say ""
say "Fabroq — installing the run-it-yourself launcher"
say ""

# ---- platform -------------------------------------------------------------
case "$(uname -s 2>/dev/null || echo unknown)" in
  Darwin) PLATFORM="macOS" ;;
  Linux)  PLATFORM="Linux" ;;
  *)      die "Unsupported OS. On Windows run: irm https://get.fabroq.com/install.ps1 | iex" ;;
esac
ok "platform: $PLATFORM"

# ---- prerequisites --------------------------------------------------------
# The engine runtime ships its OWN Python + Node (self-contained bundle), so the launcher needs
# only curl (to download) + unzip (to extract). No system Python/Node/git required, and we NEVER
# clone an engine repo.
have curl  || die "curl is required. Install it and re-run."
ok "curl: $(curl --version 2>/dev/null | head -n1 | cut -d' ' -f1-2)"
have unzip || warn "unzip not found — needed by 'fabroq up' to extract the runtime. Install it (macOS has it; Linux: apt/dnf install unzip)."

# ---- fetch + install the thin launcher ------------------------------------
launcher="$BIN_DIR/fabroq"
# The command line app is also called "fabroq". Look for it before anything is written.
other=""
found="$(command -v fabroq 2>/dev/null || true)"
for candidate in "$found" "${HOME:-}/.local/bin/fabroq"; do
  case "$candidate" in /*) : ;; *) continue ;; esac
  if [ -z "$other" ] && [ "$candidate" != "$launcher" ] && [ -x "$candidate" ]; then other="$candidate"; fi
done
mkdir -p "$BIN_DIR"
say "Installing the fabroq launcher…"
case "$LAUNCHER_URL" in
  file://*) cp "${LAUNCHER_URL#file://}" "$launcher.new" ;;
  /*)       cp "$LAUNCHER_URL" "$launcher.new" ;;
  *)        curl -fsSL "$LAUNCHER_URL" -o "$launcher.new" || { rm -f "$launcher.new"; die "could not download the launcher from $LAUNCHER_URL"; } ;;
esac
chmod +x "$launcher.new"; mv -f "$launcher.new" "$launcher"   # a cut download never replaces a working launcher
ok "fabroq launcher -> $launcher"

# ---- PATH hint ------------------------------------------------------------
if [ -n "$other" ]; then
  warn "another program named fabroq is installed: $other"
  say  "    It stays as it is. Start this launcher by its full address:"
  say  "    $launcher"
  say  "    Putting $BIN_DIR first on your PATH would hide the other program."
  run="$launcher"; case "$run" in *" "*) run="\"$run\"" ;; esac
else
  run="fabroq"
  case ":$PATH:" in
  *":$BIN_DIR:"*) : ;;
  *)
    # The file that a new terminal really reads: zsh is the usual shell of a Mac, and it never reads ~/.profile.
    shell="${SHELL:-}"; [ -n "$shell" ] || { [ "$PLATFORM" = macOS ] && shell=/bin/zsh; } || true
    case "$shell" in
      */zsh)  start="~/.zshrc" ;;
      */bash) if [ "$PLATFORM" = Linux ]; then start="~/.bashrc"; elif [ -f "${HOME:-}/.bash_profile" ]; then start="~/.bash_profile"; else start="~/.profile"; fi ;;
      *)      start="~/.profile" ;;
    esac
    warn "add Fabroq to your PATH, then open a new terminal:"
    case "$shell" in
      */fish) say "    fish_add_path \"$BIN_DIR\"" ;;
      *)      say "    echo 'export PATH=\"$BIN_DIR:\$PATH\"' >> $start" ;;
    esac
    ;;
  esac
fi

say ""
say "Done. Next:"
say "  1. $run login      # sign in to your Fabroq account"
say "  2. $run up         # downloads your engine runtime (once) + starts it"
say ""
say "We haven't turned on sign-in for this launcher yet, so the login command will fail and"
say "show a message. Nothing is wrong with your computer. For now, if you have a Fabroq"
say "account, you can use Fabroq in your browser at https://fabroq.com."
say ""
say "Your engine runs on YOUR machine. The runtime is downloaded only to your signed-in"
say "account over an authenticated channel — your AI, your off switch."
