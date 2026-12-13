@echo off
rem Build a standalone Windows copy of Aetherfall into build\ :
rem   Aetherfall.exe + Aetherfall.pck   the game (scripts, data, shaders, sounds)
rem   art\                              the pictures, read as plain files at run time
rem The first build downloads Godot's export templates (about 1 GB, once).
setlocal
set "VER=4.7.2"
set "ROOT=%~dp0"
set "GODOT=%ROOT%..\Godot_v%VER%-stable_win64.exe"
set "OUT=%ROOT%build"
set "TPL_DIR=%APPDATA%\Godot\export_templates\%VER%.stable"
set "TPL=%TPL_DIR%\windows_release_x86_64.exe"
set "TPZ=%TEMP%\Godot_v%VER%-stable_export_templates.tpz"

if not exist "%GODOT%" (
	echo Godot not found at "%GODOT%"
	goto :fail
)

if not exist "%TPL%" (
	echo Export template missing, downloading it ^(about 1 GB^)...
	curl.exe -L --fail -C - -o "%TPZ%" "https://github.com/godotengine/godot/releases/download/%VER%-stable/Godot_v%VER%-stable_export_templates.tpz"
	if errorlevel 1 goto :fail
	if not exist "%TPL_DIR%" mkdir "%TPL_DIR%"
	rem The archive is a zip with everything under templates\; only the Windows release one is needed.
	tar -xf "%TPZ%" -C "%TPL_DIR%" --strip-components=1 templates/windows_release_x86_64.exe templates/version.txt
	if errorlevel 1 goto :fail
	del "%TPZ%"
)

if exist "%OUT%" rmdir /s /q "%OUT%"
mkdir "%OUT%"

echo Exporting...
"%GODOT%" --path "%ROOT%." --headless --export-release "Windows Desktop" "%OUT%\Aetherfall.exe"
if not exist "%OUT%\Aetherfall.exe" goto :fail
if not exist "%OUT%\Aetherfall.pck" goto :fail

echo Copying art...
robocopy "%ROOT%art" "%OUT%\art" /e /xd sheets preview /xf *.import *.txt /njh /njs /ndl /nfl >nul
if errorlevel 8 goto :fail

echo.
echo Built "%OUT%\Aetherfall.exe"
exit /b 0

:fail
echo.
echo Build failed.
exit /b 1
