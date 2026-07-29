# ============================================================================
#  Cleanzy — permanently fix the emulator graphics path, then cold-boot.
#
#  Root problem: the AVD is using the software GLES ("emulation"/SwiftShader)
#  path, which renders a blank/black screen. This patches the AVD's config.ini
#  to hardware GPU (host) so EVERY launch — including Trae's and Android
#  Studio's — uses it, then kills any running instance and cold-boots.
# ============================================================================
$ErrorActionPreference = 'Continue'

# --- Locate the SDK / emulator ---
$sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { Join-Path $env:LOCALAPPDATA 'Android\Sdk' }
$emu = Join-Path $sdk 'emulator\emulator.exe'
if (-not (Test-Path $emu)) { $emu = 'emulator' }
Write-Host "Emulator: $emu"

# --- Pick the first AVD ---
$avd = (& $emu -list-avds | Where-Object { $_ -and $_.Trim() -ne '' } | Select-Object -First 1)
if (-not $avd) {
  Write-Host 'No AVD found. Create one in Android Studio -> Device Manager.'
  Read-Host 'Press Enter to exit'; exit 1
}
$avd = $avd.Trim()
Write-Host "AVD: $avd"

# --- Persist hardware GPU in the AVD config.ini (permanent fix) ---
$cfg = Join-Path $env:USERPROFILE ".android\avd\$avd.avd\config.ini"
if (Test-Path $cfg) {
  $c = Get-Content -Raw $cfg
  if ($c -match '(?m)^hw\.gpu\.mode=')    { $c = $c -replace '(?m)^hw\.gpu\.mode=.*$','hw.gpu.mode=host' }    else { $c += "`nhw.gpu.mode=host" }
  if ($c -match '(?m)^hw\.gpu\.enabled=') { $c = $c -replace '(?m)^hw\.gpu\.enabled=.*$','hw.gpu.enabled=yes' } else { $c += "`nhw.gpu.enabled=yes" }
  Set-Content -NoNewline -Path $cfg -Value $c
  Write-Host "Patched config.ini -> hw.gpu.mode=host, hw.gpu.enabled=yes"
} else {
  Write-Host "config.ini not found at $cfg (will still cold-boot with -gpu host)."
}

# --- Force a clean cold boot: stop any running emulator ---
Get-Process qemu-system-x86_64,emulator -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2

# --- Cold-boot with hardware GPU ---
Write-Host "Cold-booting '$avd' with -gpu host ..."
Start-Process -FilePath $emu -ArgumentList @('-avd', $avd, '-gpu', 'host', '-no-snapshot-load', '-no-boot-anim')
Write-Host ''
Write-Host 'Emulator launching with hardware GPU. Wait for the Android home screen,'
Write-Host 'then run the app from Trae. If it is STILL blank, edit this script and'
Write-Host 'change  -gpu host  to  -gpu swiftshader_indirect  and re-run.'
