@echo off
rem Launch the Aetherfall sandbox. Add "-- --auto" to watch the AI play both sides.
set "GODOT=%~dp0..\Godot_v4.7.2-stable_win64.exe"
if not exist "%GODOT%" (
	echo Godot not found at "%GODOT%"
	pause
	exit /b 1
)
rem A fresh clone has no .godot cache, so scripts fail with "Could not find type".
rem Import once to build the class cache and the imported art.
if not exist "%~dp0.godot\global_script_class_cache.cfg" (
	echo First run: importing assets, this takes a moment...
	"%GODOT%" --path "%~dp0." --headless --import
)
"%GODOT%" --path "%~dp0." %*
