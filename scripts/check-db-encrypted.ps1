<#
.SYNOPSIS
  Test day (#19): checks the farm database on a phone is encrypted.

.DESCRIPTION
  Part A works on any build. It asks Android for the app's private files the
  way a curious person with a USB cable would. On the CI (release) APK this
  must be refused: "package not debuggable".

  Part B needs a DEBUG build (flutter run, or flutter build apk --debug and
  adb install). It copies twoinone.db off the phone and checks the file does
  not start with "SQLite format 3". A plain SQLite file always does; an
  SQLCipher file looks like random bytes.

  The pulled copy is deleted at the end. It holds test data only, but treat
  it like farm records anyway.

.EXAMPLE
  .\scripts\check-db-encrypted.ps1
  .\scripts\check-db-encrypted.ps1 -Serial emulator-5554
#>
param(
  [string]$Serial = "",
  [string]$Package = "ke.twoinone.twoinone",
  [string]$Adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $Adb)) { throw "adb not found at $Adb. Pass -Adb <path>." }
$target = @()
if ($Serial) { $target = @("-s", $Serial) }

function Invoke-Adb { & $Adb @target @args 2>&1 | Out-String }

Write-Host "Devices:"
& $Adb devices

$installed = Invoke-Adb shell pm list packages $Package
if ($installed -notmatch [regex]::Escape($Package)) { throw "$Package is not installed on the phone." }

# ---- Part A: can a USB cable reach the app's private files? ----
$probe = Invoke-Adb shell run-as $Package ls
if ($probe -match "not debuggable") {
  Write-Host "PASS A: release build. Android refuses to hand over the app's files." -ForegroundColor Green
  Write-Host "Part B needs a debug build (emulator is fine). Stopping here."
  exit 0
}
Write-Host "Debug build: Android lets run-as in. Checking the file itself (Part B)."

# ---- Part B: is the file itself unreadable? ----
$path = (Invoke-Adb shell run-as $Package find . -name twoinone.db).Trim() -split "`r?`n" | Select-Object -First 1
if (-not $path) { throw "twoinone.db not found. Open the app once and finish farm setup first." }
Write-Host "Found $path"

$out = Join-Path $env:TEMP "twoinone-pulled.db"
# cmd does the redirect because PowerShell 5 can mangle binary output.
$adbArgs = ($target + @("exec-out", "run-as", $Package, "cat", $path)) -join " "
cmd /c "`"$Adb`" $adbArgs > `"$out`""

try {
  $size = (Get-Item $out).Length
  if ($size -lt 1024) { throw "Pulled file is only $size bytes. Copy failed?" }
  $bytes = [System.IO.File]::ReadAllBytes($out)
  $header = [System.Text.Encoding]::ASCII.GetString($bytes, 0, 15)
  if ($header -eq "SQLite format 3") {
    Write-Host "FAIL B: twoinone.db is a PLAIN SQLite file. Do not use real data. Tell Claude." -ForegroundColor Red
    exit 1
  }
  Write-Host "PASS B: twoinone.db ($size bytes) is not readable as SQLite without the key." -ForegroundColor Green
}
finally {
  Remove-Item $out -ErrorAction SilentlyContinue
}
