@echo off
REM Double-click to permanently switch the AVD to hardware GPU and cold-boot it.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0fix_emu.ps1"
echo(
pause
