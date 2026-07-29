@echo off
REM ============================================================================
REM  Cleanzy — clean rebuild & run
REM  Fixes the Kotlin incremental-cache corruption
REM  ("Could not close incremental caches" / "Storage is already registered")
REM  by killing stale Gradle/Kotlin daemons and clearing corrupted caches,
REM  then rebuilds and launches on the emulator.
REM
REM  The real fix (kotlin.incremental=false + kotlin.daemon.jvmargs) is already
REM  in android\gradle.properties; this script just clears state and runs.
REM
REM  Usage: double-click this file, or run it from a terminal in the
REM         project root:
REM         clean_and_run.bat
REM ============================================================================
setlocal enabledelayedexpansion
cd /d "%~dp0"

echo(
echo === [1/6] Stopping Gradle daemons (releases the corrupt Kotlin storage) ===
pushd android
call gradlew.bat --stop
popd

echo(
echo === [2/6] Deleting corrupted build / Kotlin incremental caches ===
if exist "build"            rmdir /s /q "build"
if exist "android\.gradle"  rmdir /s /q "android\.gradle"
if exist "android\build"    rmdir /s /q "android\build"
if exist "android\app\build" rmdir /s /q "android\app\build"
if exist ".dart_tool"       rmdir /s /q ".dart_tool"

REM --- OPTIONAL: if the error STILL appears after this run, uncomment the next
REM     two lines to also clear the user-level Gradle Kotlin caches, then re-run.
REM echo === Clearing user-level Gradle caches (heavier; re-downloads) ===
REM if exist "%USERPROFILE%\.gradle\caches" rmdir /s /q "%USERPROFILE%\.gradle\caches"

echo(
echo === [3/6] flutter clean ===
call flutter clean

echo(
echo === [4/6] flutter pub get ===
call flutter pub get

echo(
echo === [5/6] Checking for a running device / emulator ===
call flutter devices
echo(
echo If NO emulator is listed above, start one with HARDWARE GPU first:
echo     start_emulator.bat
echo (this cold-boots the AVD with -gpu host, which fixes the blank/black
echo  screen from the software graphics path). Wait for the Android home
echo  screen, then continue.

echo(
echo === [6/6] Building and launching the app ===
call flutter run

echo(
echo === Done. Press any key to close this window. ===
pause >nul
endlocal
