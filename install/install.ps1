# Fabroq installer for Windows - run-it-yourself gateway host.
#   irm https://get.fabroq.com/install.ps1 | iex
#
# Installs the thin `fabroq` CLI launcher (a small, open downloader - no engine inside). You
# then sign in and `fabroq up`, which AUTHED-downloads your engine runtime from api.fabroq.com
# (your account only) and starts the gateway + engine locally.
#
# Why a thin launcher instead of cloning an engine repo (FABROQ-765): the Fabroq engine
# belongs to the paid Engine Pro plan and is not published (source or runtime). The packaged
# runtime is delivered ONLY to a signed-in account over an authenticated endpoint, so the
# one-liner works without ever exposing the engine. Idempotent: safe to re-run.
$ErrorActionPreference = 'Stop'

$Prefix      = if ($env:FABROQ_PREFIX) { $env:FABROQ_PREFIX } else { Join-Path $HOME '.fabroq' }
$BinDir      = Join-Path $Prefix 'bin'
# The launcher this installer drops onto your PATH. Overridable for testing against a local copy
# (e.g. $env:FABROQ_LAUNCHER_URL='C:\path\to\fabroq.ps1' or a staging URL). Default = the PUBLIC raw
# source: the get.fabroq.com edge only maps / and /install.ps1, so fetch the launcher from raw directly.
$LauncherUrl = if ($env:FABROQ_LAUNCHER_URL) { $env:FABROQ_LAUNCHER_URL } else { 'https://raw.githubusercontent.com/loaitayem/fabroq-downloads/main/install/fabroq.ps1' }

function Say  ($m) { Write-Host $m }
function OK   ($m) { Write-Host "  [ok]   $m" -ForegroundColor Green }
function Warn ($m) { Write-Host "  [warn] $m" -ForegroundColor Yellow }
function Die  ($m) { Write-Host "  [FAIL] $m" -ForegroundColor Red; exit 1 }

Say ''
Say 'Fabroq - installing the run-it-yourself launcher (Windows)'
Say ''

# The engine runtime ships its OWN Python + Node (self-contained bundle), so there are NO system
# Python/Node/git prerequisites here, and we NEVER clone an engine repo.
New-Item -ItemType Directory -Force -Path $BinDir | Out-Null

# ---- fetch + install the thin launcher ------------------------------------
# Not named fabroq.ps1: PowerShell would take that file before fabroq.cmd, and a home computer refuses script files.
$launcher = Join-Path $BinDir 'fabroq-launcher.ps1'
$part = "$launcher.new"
# The command line app is also called "fabroq". Look for it before anything is written.
$other = @(Get-Command fabroq -All -ErrorAction SilentlyContinue | Where-Object { $_.Source -and -not $_.Source.StartsWith($BinDir, [StringComparison]::OrdinalIgnoreCase) } | Select-Object -First 1 -ExpandProperty Source)
Say 'Installing the fabroq launcher...'
if (Test-Path $LauncherUrl) {
  Copy-Item -Force $LauncherUrl $part
} else {
  try { Invoke-WebRequest -Uri $LauncherUrl -OutFile $part -UseBasicParsing }
  catch { Remove-Item -Force $part -ErrorAction SilentlyContinue; Die "could not download the launcher from $LauncherUrl" }
}
Move-Item -Force $part $launcher   # a cut download never replaces a working launcher
Remove-Item -Force (Join-Path $BinDir 'fabroq.ps1') -ErrorAction SilentlyContinue   # the name an earlier installer used
OK "fabroq launcher -> $launcher"

# A tiny .cmd shim so `fabroq ...` works from cmd.exe / PowerShell / the Run box.
$shim = Join-Path $BinDir 'fabroq.cmd'
Set-Content -Path $shim -Encoding ASCII -Value @"
@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0fabroq-launcher.ps1" %*
"@
OK "fabroq command -> $shim"

# ---- PATH (user scope) ----------------------------------------------------
$userPath = "$([Environment]::GetEnvironmentVariable('Path', 'User'))"   # empty text when the user has none
if ($userPath -notlike "*$BinDir*") {
  [Environment]::SetEnvironmentVariable('Path', ($userPath.TrimEnd(';') + ';' + $BinDir), 'User')
  Warn 'Added Fabroq to your PATH. Open a new terminal for `fabroq` to be found.'
}

Say ''
OK 'Fabroq launcher is installed.'
$run = 'fabroq'
if ($other) {
  $run = "& '$shim'"
  Warn "another program named fabroq is installed: $($other[0])"
  Say  '         It stays as it is and comes first. Start this launcher by its full address:'
  Say  "         $run"
}
Say ''
Say 'Next:'
Say "  1. $run login      # sign in to your Fabroq account"
Say "  2. $run up         # downloads your engine runtime (once) + starts it"
Say ''
Say 'We haven''t turned on sign-in for this launcher yet, so the login command will fail and'
Say 'show a message. Nothing is wrong with your computer. For now, if you have a Fabroq'
Say 'account, you can use Fabroq in your browser at https://fabroq.com.'
Say ''
Say 'Your engine runs on YOUR machine. The runtime is downloaded only to your signed-in'
Say 'account over an authenticated channel - your AI, your off switch.'
Say ''
