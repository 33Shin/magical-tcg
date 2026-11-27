@echo off
rem Launch the Aetherfall sandbox. Add "-- --auto" to watch the AI play both sides.
set "GODOT=%~dp0..\Godot_v4.7.2-stable_win64.exe"
set "ROOT=%~dp0."
if not exist "%GODOT%" (
	echo Godot not found at "%GODOT%"
	pause
	exit /b 1
)
rem Godot only learns of a script's class name when the project is imported, so a
rem fresh clone, or a pull that brings in new scripts, fails with "Could not find type".
rem Import whenever there is no class cache or a script is newer than the last import.
set "STAMP=%~dp0.godot\run_import.stamp"
set "NEED="
if not exist "%~dp0.godot\global_script_class_cache.cfg" set "NEED=1"
if not exist "%STAMP%" set "NEED=1"
if not defined NEED (
	powershell -NoProfile -Command "$t=(Get-Item -LiteralPath $env:STAMP).LastWriteTime; if (Get-ChildItem -LiteralPath (Join-Path $env:ROOT 'scripts'),(Join-Path $env:ROOT 'tools') -Recurse -Filter *.gd | Where-Object { $_.LastWriteTime -gt $t } | Select-Object -First 1) { exit 1 }"
	if errorlevel 1 set "NEED=1"
)
if defined NEED (
	echo Importing the project, this takes a moment...
	"%GODOT%" --path "%~dp0." --headless --import
	type nul > "%STAMP%"
)
"%GODOT%" --path "%~dp0." %*
