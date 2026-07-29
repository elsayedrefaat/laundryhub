@echo off
REM ============================================================================
REM  Cleanzy — cold-boot the Android emulator with HARDWARE GPU
REM
REM  Fixes the blank/black emulator screen caused by the software graphics
REM  path (GLES "emulation"/SwiftShader). Boots the AVD with the host GPU and
REM  a cold boot (no stale snapshot), per the graphics-acceleration fix.
REM
REM  Usage: double-click, then wait for the Android home screen before running
REM         clean_and_run.bat (or `flutter run`).
REM ============================================================================
setlocal enabledelayedexpansion

REM SDK location comes from android\local.properties (sdk.dir=...) or ANDROID_HOME.
set "SDK=%LOCALAPPDATA%\Android\Sdk"
if defined ANDROID_HOME set "SDK=%ANDROID_HOME%"
set "EMU=%SDK%\emulator\emulator.exe"
if not exist "%EMU%" set "EMU=emulator"

REM Pick the first available AVD.
set "AVD="
for /f "delims=" %%A in ('"%EMU%" -list-avds') do (
  if not defined AVD set "AVD=%%A"
)
if not defined AVD (
  echo No AVD found. Create one in Android Studio - Device Manager first.
  echo Tip: this project's AVD is API 36 / Android 16; if the screen stays blank
  echo even with hardware GPU, create an API 34 or 35 image as a fallback.
  pause
  exit /b 1
)

echo Cold-booting "%AVD%" with hardware GPU (host)...
echo If it stays blank, close it and re-run this script after changing the line
echo below to:  -gpu swiftshader_indirect   (software, but far more reliable
echo than the current "emulation" path).
echo(

start "" "%EMU%" -avd "%AVD%" -gpu host -no-snapshot-load -no-boot-anim

echo Emulator launching. Wait for the Android home screen, then run:
echo     clean_and_run.bat      (or)      flutter run
endlocal
