# fabroq - the thin run-it-yourself launcher for Windows (PUBLIC shim; FABROQ-765).
#
# This is the ENTIRE public surface of the CLI on Windows. It contains NO engine: no planner,
# no verifier, no checker, no prompts, no secrets. It only: (1) `fabroq login` signs you
# in on the website, (2) ensures the engine RUNTIME is present by AUTHED-downloading
# host-runtime-win32-<arch>.zip from the api using your token (verify SHA-256, extract once,
# cache), and (3) delegates every other command to the REAL `fabroqctl` inside that runtime.
# The engine (part of the paid Engine Pro plan) is not public - an anonymous download gets 401.
# No param block on purpose: with one, PowerShell itself takes short options such as -V and -d away.
$ErrorActionPreference = 'Stop'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }

$Api        = if ($env:FABROQ_API) { $env:FABROQ_API } else { 'https://api.fabroq.com' }
$Site       = if ($env:FABROQ_SITE) { $env:FABROQ_SITE } else { 'https://fabroq.com' }
$Prefix     = if ($env:FABROQ_PREFIX) { $env:FABROQ_PREFIX } else { Join-Path $HOME '.fabroq' }
$RuntimeDir = if ($env:FABROQ_HOST_RUNTIME_DIR) { $env:FABROQ_HOST_RUNTIME_DIR }
              else { Join-Path (Join-Path $env:LOCALAPPDATA 'Fabroq') 'engine-runtime' }  # shared with the desktop app
$TokenFile  = if ($env:FABROQ_TOKEN_FILE) { $env:FABROQ_TOKEN_FILE } else { Join-Path $Prefix 'token' }

function Die($m) { Write-Host "fabroq: $m" -ForegroundColor Red; exit 1 }

function Get-Arch {
  switch ($env:PROCESSOR_ARCHITECTURE) { 'ARM64' { 'arm64' } default { 'x64' } }
}
function Read-Token {
  if ($env:FABROQ_TOKEN) { return $env:FABROQ_TOKEN }
  if (Test-Path $TokenFile) { return (Get-Content -Raw $TokenFile).Trim() }
  return $null
}

function Protect-TokenFile($path) {
  try {
    $acct = if ($env:USERDOMAIN) { "$($env:USERDOMAIN)\$($env:USERNAME)" } else { $env:USERNAME }
    & icacls $path /inheritance:r /grant:r "${acct}:(F)" 'SYSTEM:(F)' 'Administrators:(F)' | Out-Null
  } catch { }
}

function Expand-ZipSafely($zipPath, $destDir) {
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  $fullDest = [IO.Path]::GetFullPath($destDir)
  if (-not $fullDest.EndsWith([IO.Path]::DirectorySeparatorChar)) { $fullDest += [IO.Path]::DirectorySeparatorChar }
  $archive = [IO.Compression.ZipFile]::OpenRead($zipPath)
  try {
    foreach ($entry in $archive.Entries) {
      $target = [IO.Path]::GetFullPath((Join-Path $destDir $entry.FullName))
      if (-not $target.StartsWith($fullDest, [StringComparison]::OrdinalIgnoreCase)) {
        Die "runtime archive contains unsafe path entry: $($entry.FullName)"
      }
      if ([string]::IsNullOrEmpty($entry.Name)) {
        New-Item -ItemType Directory -Force -Path $target | Out-Null
      } else {
        $parent = Split-Path -Parent $target
        if ($parent) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }
        [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $target, $true)
      }
    }
  } finally {
    $archive.Dispose()
  }
}

function Send-Json($path, $body) {   # answers @{ Code; Data }; a refused request gives its code, no exception
  $code = 0; $data = $null
  try {
    $r = Invoke-WebRequest -Uri "$Api$path" -Method Post -Body (ConvertTo-Json $body -Compress) -ContentType 'application/json' -UserAgent 'fabroq-cli/1.0' -TimeoutSec 20 -UseBasicParsing
    $code = [int]$r.StatusCode
    $data = "$($r.Content)" | ConvertFrom-Json
  } catch {
    if ($_.Exception.Response) { try { $code = [int]$_.Exception.Response.StatusCode } catch { $code = 0 } }
    if ($_.ErrorDetails) { try { $data = "$($_.ErrorDetails.Message)" | ConvertFrom-Json } catch { $data = $null } }
  }
  return @{ Code = $code; Data = $data }
}

function Get-DeviceSignIn {
  # Sign in on the website: this program shows a code, you approve it there. No password is asked for here.
  # The sign-in is needed for one download only, so the longer-lived refresh token is not kept.
  $a = Send-Json '/api/auth/device/start' @{ client = 'fabroq-launcher' }
  if ($a.Code -in 403, 404, 405, 501, 503) { Die 'signing in for this launcher is not open yet, so the engine cannot be downloaded today. Nothing was saved. You can use Fabroq in the browser: https://fabroq.com' }
  if ($a.Code -notin 200, 201 -or -not $a.Data) { Die "the sign-in could not start (HTTP $($a.Code)). Nothing was saved. Try again later." }
  $d = $a.Data
  if ("$($d.user_code)" -cnotmatch '^[A-Z0-9-]+\z' -or "$($d.verification_uri)" -cnotmatch '^[A-Za-z0-9._~:/?#@!$&''()*+,;=%-]+\z' -or -not $d.device_code -or -not "$($d.verification_uri)".StartsWith("$Site/")) { Die 'the service sent a sign-in this launcher does not accept. Nothing was saved.' }
  $every = 5; if ($d.interval -ge 1 -and $d.interval -le 99) { $every = [int]$d.interval }
  $left = 600; if ($d.expires_in -ge 1 -and $d.expires_in -le 9999) { $left = [int]$d.expires_in }
  Write-Host "Sign in on the website: $($d.verification_uri)"
  Write-Host "Enter this code there: $($d.user_code)"
  Write-Host 'Waiting for your approval. Ctrl+C cancels.'
  while ($left -gt 0) {
    Start-Sleep -Seconds $every; $left -= $every
    $a = Send-Json '/api/auth/device/token' @{ device_code = "$($d.device_code)" }
    if ($a.Code -in 200, 201) {
      if (-not $a.Data.accessToken) { Die 'the service sent no sign-in. Nothing was saved.' }
      return "$($a.Data.accessToken)"
    }
    if ($a.Code -eq 400 -and $a.Data) {   # the usual form of this sign-in (RFC 8628) says everything with 400 and a word
      switch ("$($a.Data.error)") { 'authorization_pending' { $a.Code = 428 } 'slow_down' { $a.Code = 429 } 'access_denied' { $a.Code = 403 } 'expired_token' { $a.Code = 410 } }
    }
    if ($a.Code -eq 429) { $every += 5; continue }
    if ($a.Code -eq 403) { Die 'the sign-in was refused on the website. Nothing was saved.' }
    if ($a.Code -eq 410) { break }
    if ($a.Code -ne 428 -and $a.Code -ne 0 -and $a.Code -lt 500) { Die "the sign-in could not be finished (HTTP $($a.Code)). Nothing was saved." }
  }
  Die 'the code ended without an approval. Run: fabroq login'
}

function Invoke-Login($rest) {
  # `fabroq login`: sign in on the website with a code. `--token <token>` or FABROQ_TOKEN: no questions, for scripts.
  $tok = $env:FABROQ_TOKEN
  if ($rest.Count -gt 0 -and $rest[0] -eq '--token') {
    if ($rest.Count -lt 2 -or -not $rest[1]) { Die 'no token given. Run: fabroq login' }
    $tok = $rest[1]
  }
  if (-not $tok) { $tok = Get-DeviceSignIn }
  if ($tok -notmatch '^[A-Za-z0-9._~+/=-]+$') { Die 'that sign-in has signs a sign-in cannot have. Nothing was saved. Run: fabroq login' }
  New-Item -ItemType Directory -Force -Path $Prefix | Out-Null
  Set-Content -Path $TokenFile -Value $tok -NoNewline
  Protect-TokenFile $TokenFile
  # Verify the token before claiming success. Works on Windows PowerShell 5.1 (Invoke-WebRequest
  # throws on non-2xx) AND PowerShell 7 - we read the status from the thrown response either way.
  $code = 0
  try {
    $r = Invoke-WebRequest -Uri "$Api/me" -Headers @{ Authorization = "Bearer $tok" } -UserAgent 'fabroq-cli/1.0' -UseBasicParsing
    $code = [int]$r.StatusCode
  } catch {
    if ($_.Exception.Response) { try { $code = [int]$_.Exception.Response.StatusCode } catch { $code = 0 } }
  }
  if ($code -eq 200) { Write-Host "Signed in. Your sign-in is saved to $TokenFile." }
  elseif ($code -eq 401 -or $code -eq 403) { Remove-Item -Force $TokenFile; Die "the service did not accept that sign-in (HTTP $code). Nothing was saved. Run: fabroq login" }
  else { Write-Host "Saved token to $TokenFile (could not verify; HTTP $code)." }
}

function Ensure-Runtime {
  if (Test-Path (Join-Path $RuntimeDir 'manifest.json')) { return }   # cached; downloaded once
  $tok = Read-Token; if (-not $tok) { Die 'not signed in. Run: fabroq login' }
  $arch = Get-Arch
  $url    = if ($env:FABROQ_HOST_RUNTIME_URL) { $env:FABROQ_HOST_RUNTIME_URL } else { "$Api/engine/runtime?platform=win32&arch=$arch" }
  $shaUrl = if ($env:FABROQ_HOST_RUNTIME_SHA_URL) { $env:FABROQ_HOST_RUNTIME_SHA_URL } else { "$Api/engine/runtime/sha256?platform=win32&arch=$arch" }
  New-Item -ItemType Directory -Force -Path $Prefix | Out-Null
  $zip = Join-Path $Prefix "host-runtime.download.$PID.zip"
  $tmp = Join-Path $Prefix "host-runtime.tmp.$PID"
  Remove-Item -Recurse -Force $zip, $tmp -ErrorAction SilentlyContinue

  Write-Host 'Downloading the Fabroq engine runtime (signed in)...'
  $code = 0
  try {
    Invoke-WebRequest -Uri $url -Headers @{ Authorization = "Bearer $tok" } -UserAgent 'fabroq-cli/1.0' -OutFile $zip -UseBasicParsing
    $code = 200
  } catch {
    if ($_.Exception.Response) { try { $code = [int]$_.Exception.Response.StatusCode } catch { $code = 0 } }
  }
  if ($code -ne 200) { Remove-Item -Force $zip -ErrorAction SilentlyContinue }
  switch ($code) {
    200 { }
    401 { Die 'the runtime download was refused - you are not signed in (HTTP 401). Run: fabroq login' }
    403 { Die "this account isn't entitled to the engine runtime yet (HTTP 403). It comes with Engine Pro. To ask about Engine Pro, email contact@fabroq.com" }
    { $_ -in 404, 503 } { Die "no engine download is available for win32-$arch yet (HTTP $code). Nothing was changed." }
    default { Die "runtime download failed (HTTP $code)." }
  }
  # Verify the SHA-256 (the api serves the digest to the same signed-in account). No checksum, no install.
  $expected = ''
  try {
    $sum = (Invoke-WebRequest -Uri $shaUrl -Headers @{ Authorization = "Bearer $tok" } -UserAgent 'fabroq-cli/1.0' -UseBasicParsing).Content
    if ($sum -is [byte[]]) { $sum = [Text.Encoding]::ASCII.GetString($sum) }
    if ("$sum" -match '(?<![a-fA-F0-9])[a-fA-F0-9]{64}(?![a-fA-F0-9])') { $expected = $Matches[0].ToLower() }
  } catch { $expected = '' }
  if (-not $expected) { Remove-Item -Force $zip; Die 'the checksum of the engine download could not be read, so nothing was installed. Try again later.' }
  $actual = (Get-FileHash -Algorithm SHA256 $zip).Hash.ToLower()
  if ($actual -ne $expected) { Remove-Item -Force $zip; Die "runtime checksum mismatch (expected $($expected.Substring(0,8))..., got $($actual.Substring(0,8))...)." }
  Write-Host 'Checksum OK.'

  Write-Host 'Installing the engine runtime...'
  New-Item -ItemType Directory -Force -Path $tmp | Out-Null
  Expand-ZipSafely $zip $tmp
  $root = $tmp
  if (-not (Test-Path (Join-Path $root 'manifest.json'))) {
    $m = Get-ChildItem -Path $tmp -Recurse -Depth 2 -Filter manifest.json | Select-Object -First 1
    if ($m) { $root = $m.Directory.FullName }
  }
  if (-not (Test-Path (Join-Path $root 'manifest.json'))) { Die 'runtime archive is missing manifest.json.' }
  # Two starts at once: one puts its engine in place, the other uses that one. A finished engine is never replaced.
  New-Item -ItemType Directory -Force -Path (Split-Path $RuntimeDir) | Out-Null
  $lock = $null; $tries = 0
  while (-not $lock) {   # the system frees this file by itself when a start is closed or dies
    try { $lock = New-Object System.IO.FileStream("$RuntimeDir.lock", 'OpenOrCreate', 'ReadWrite', 'None', 1, 'DeleteOnClose') }
    catch {
      $tries++
      if ($tries -gt 60) { Remove-Item -Recurse -Force $zip, $tmp -ErrorAction SilentlyContinue; Die 'another start is still installing the engine. Try again in a minute.' }
      Start-Sleep -Seconds 1
    }
  }
  try {
    if (-not (Test-Path (Join-Path $RuntimeDir 'manifest.json'))) {
      Remove-Item -Recurse -Force $RuntimeDir -ErrorAction SilentlyContinue
      Move-Item $root $RuntimeDir
    }
  } finally { $lock.Dispose() }
  Remove-Item -Recurse -Force $zip, $tmp -ErrorAction SilentlyContinue
  if (-not (Test-Path (Join-Path $RuntimeDir 'manifest.json'))) { Die 'runtime failed validation after extract.' }
  Write-Host "Engine runtime ready at $RuntimeDir"
}

function Invoke-Fabroqctl($rest) {
  $py = Join-Path $RuntimeDir 'python\python.exe'
  if (-not (Test-Path $py)) { Die "the bundled Python was not found in $RuntimeDir." }
  $env:PYTHONPATH = (Join-Path $RuntimeDir 'engine') + $(if ($env:PYTHONPATH) { ";$env:PYTHONPATH" } else { '' })
  $env:PYTHONIOENCODING = 'utf-8'
  $ocdir = Join-Path $RuntimeDir 'openclaw\node_modules\openclaw'
  if (Test-Path $ocdir) { $env:FABROQ_OPENCLAW_DIR = $ocdir }
  $nodedir = Join-Path $RuntimeDir 'node'
  if (Test-Path $nodedir) { $env:PATH = "$nodedir;$env:PATH" }
  & $py -m fabroqctl @rest
  exit $LASTEXITCODE
}

$cmd = if ($Args.Count -gt 0) { $Args[0] } else { '' }
$rest = if ($Args.Count -gt 1) { $Args[1..($Args.Count - 1)] } else { @() }
switch ($cmd) {
  'login' { Invoke-Login $rest }
  { $_ -in '', '-h', '--help', 'help' } {
    Write-Host "fabroq - run your own AI."
    Write-Host ""
    Write-Host "  fabroq login      Sign in on the website."
    Write-Host "  fabroq up         Download (once) + start the gateway + engine."
    Write-Host "  fabroq down       Stop the local gateway + engine."
    Write-Host "  fabroq status     Show gateway/engine health."
    Write-Host "  fabroq <cmd> ...  Any other command runs in the downloaded engine runtime."
  }
  { $_ -in '--version', '-V' } { Write-Host 'Fabroq run-it-yourself launcher 1.1. The engine has its own version, shown by: fabroq status' }
  default { Ensure-Runtime; Invoke-Fabroqctl $Args }
}
