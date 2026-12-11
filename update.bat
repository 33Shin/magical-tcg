@echo off
rem Update this copy of Aetherfall to the latest main from GitHub, then import the
rem project so Godot knows the new scripts. Run the game with run.bat afterwards.
rem
rem Nothing of yours is thrown away: if files you changed, or commits you have not
rem pushed, are in the way, the update stops and says so.

rem Git rewrites this file while it runs when an update brings a new one, and cmd
rem reads a batch file line by line from disk. So the work is done by a copy in the
rem temp folder: "update.bat /from <project folder> <hold>".
if /i "%~1"=="/from" goto :work

rem Started by a double click the window closes at the end; hold it open then.
set "HOLD=0"
setlocal enabledelayedexpansion
set "CL=!cmdcmdline!"
if not "!CL:%~nx0=!"=="!CL!" (endlocal & set "HOLD=1") else endlocal

copy /y "%~f0" "%TEMP%\aetherfall_update.bat" >nul
if errorlevel 1 (
	echo Could not write to "%TEMP%".
	if "%HOLD%"=="1" pause
	exit /b 1
)
"%TEMP%\aetherfall_update.bat" /from "%~dp0." %HOLD%

:work
setlocal
set "ROOT=%~2"
set "HOLD=%~3"
set "GODOT=%ROOT%\..\Godot_v4.7.2-stable_win64.exe"
set "STAMP=%ROOT%\.godot\run_import.stamp"
cd /d "%ROOT%"
if errorlevel 1 goto :fail

where git >nul 2>nul
if errorlevel 1 (
	echo Git was not found. Install Git for Windows from https://git-scm.com and try again.
	goto :fail
)
git rev-parse --is-inside-work-tree >nul 2>nul
if errorlevel 1 (
	echo "%ROOT%" is not a Git copy of the game, so it cannot be updated this way.
	goto :fail
)

set "BRANCH="
for /f "delims=" %%b in ('git branch --show-current') do set "BRANCH=%%b"
if /i not "%BRANCH%"=="main" (
	echo This copy is on "%BRANCH%", switching to main...
	git switch -q main
	if errorlevel 1 (
		echo.
		echo Could not switch to main. Nothing was changed.
		goto :fail
	)
)

set "OLD="
for /f %%h in ('git rev-parse HEAD') do set "OLD=%%h"

echo Looking for the latest main...
git fetch origin main
if errorlevel 1 (
	echo.
	echo Could not reach the game's repository. Check the internet connection and try again.
	goto :fail
)

rem Godot rewrites .import files with other line ends. Git then counts them as changed
rem and refuses the update, although their text is the same. Put back the ones this
rem update replaces anyway, and only those whose text really is unchanged.
set "LIST=%TEMP%\aetherfall_update_list.txt"
if exist "%LIST%" del "%LIST%"
powershell -NoProfile -Command "$real = @(git diff --name-only 2>$null); $new = @(git diff --name-only HEAD FETCH_HEAD 2>$null); $same = @(git ls-files -m 2>$null | Where-Object { $real -notcontains $_ -and $new -contains $_ }); if ($same.Count) { [IO.File]::WriteAllLines($env:LIST, $same) }"
if exist "%LIST%" (
	git --literal-pathspecs restore --pathspec-from-file="%LIST%"
	del "%LIST%"
)

git merge --ff-only FETCH_HEAD
if errorlevel 1 (
	echo.
	echo The update was not applied and nothing was changed.
	echo Git says why above: either files changed on this PC are in the way
	echo ^(commit them, or undo them with "git restore <file>"^), or this copy has
	echo commits of its own that main does not have.
	goto :fail
)

set "NEW="
for /f %%h in ('git rev-parse HEAD') do set "NEW=%%h"
if "%OLD%"=="%NEW%" (
	echo.
	echo The game is already the latest main.
	goto :done
)

echo.
if not exist "%GODOT%" (
	echo Godot was not found at "%GODOT%", so the project was not imported.
	echo run.bat imports it the next time the game starts.
	goto :updated
)
echo Importing the project, this takes a moment...
"%GODOT%" --path "%ROOT%" --headless --import
if exist "%ROOT%\.godot" type nul > "%STAMP%"

:updated
echo.
echo What is new:
git --no-pager log --oneline --no-merges %OLD%..%NEW%
echo.
echo The game is updated. Start it with run.bat.

:done
if "%HOLD%"=="1" pause
exit /b 0

:fail
echo.
echo Update failed.
if "%HOLD%"=="1" pause
exit /b 1
