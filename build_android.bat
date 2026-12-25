@echo off
rem Build Aetherfall for Android into build_android\ :
rem   Aetherfall.apk   the whole game (over 1 GB: the pictures are in it)
rem   export.log       what Godot said
rem   godot\           Godot's settings for this build alone (see below)
rem "build_android.bat install" also puts the game on the phone plugged in over USB (with
rem USB debugging on) and starts it.
rem
rem Needs the Android SDK (Android Studio's, or the one ANDROID_HOME names) and a JDK
rem (JAVA_HOME, Android Studio's, or java on the PATH). The first build downloads Godot's
rem export templates (about 1 GB, once).
rem
rem The APK is signed with this PC's Android debug key, which is enough for your own
rem devices. To sign with a key of your own, set GODOT_ANDROID_KEYSTORE_RELEASE_PATH,
rem GODOT_ANDROID_KEYSTORE_RELEASE_USER and GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD first.
setlocal
set "VER=4.7.2"
set "ROOT=%~dp0"
set "GODOT=%ROOT%..\Godot_v%VER%-stable_win64.exe"
set "OUT=%ROOT%build_android"
set "APK=%OUT%\Aetherfall.apk"
set "LOG=%OUT%\export.log"
set "TPL_DIR=%APPDATA%\Godot\export_templates\%VER%.stable"
set "TPL=%TPL_DIR%\android_release.apk"
set "TPZ=%TEMP%\Godot_v%VER%-stable_export_templates.tpz"
set "DEBUG_KEY=%USERPROFILE%\.android\debug.keystore"
rem Godot only takes the JDK's and the SDK's places from its editor settings. Rather than
rem change yours, the export runs with a settings folder of its own, which says them.
set "HOME_DIR=%OUT%\godot"
set "HOME_TPL=%HOME_DIR%\Godot\export_templates\%VER%.stable"
set "HOME_CFG=%HOME_DIR%\Godot\editor_settings-%VER:~0,3%.tres"

if not exist "%GODOT%" (
	echo Godot not found at "%GODOT%"
	goto :fail
)

if not defined ANDROID_HOME if defined ANDROID_SDK_ROOT set "ANDROID_HOME=%ANDROID_SDK_ROOT%"
if not defined ANDROID_HOME set "ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk"
set "ADB=%ANDROID_HOME%\platform-tools\adb.exe"
if not exist "%ADB%" (
	echo Android SDK not found at "%ANDROID_HOME%". Install Android Studio, or set ANDROID_HOME.
	goto :fail
)
if not exist "%ANDROID_HOME%\build-tools" (
	echo The Android SDK at "%ANDROID_HOME%" has no build-tools. Add them in Android Studio's SDK Manager.
	goto :fail
)

if not defined JAVA_HOME if exist "%ProgramFiles%\Android\Android Studio\jbr\bin\java.exe" set "JAVA_HOME=%ProgramFiles%\Android\Android Studio\jbr"
rem java on the PATH is often a launcher outside the JDK, so ask it where its home is.
if not defined JAVA_HOME for /f "tokens=1* delims==" %%A in ('java -XshowSettings:properties -version 2^>^&1 ^| findstr /c:"java.home"') do set "JAVA_HOME=%%B"
if defined JAVA_HOME if "%JAVA_HOME:~0,1%"==" " set "JAVA_HOME=%JAVA_HOME:~1%"
if not defined JAVA_HOME goto :no_java
if not exist "%JAVA_HOME%\bin\java.exe" goto :no_java

rem Godot wants a debug key as well as the one it signs with; both default to the debug key.
set "MAKE_KEY="
if not defined GODOT_ANDROID_KEYSTORE_DEBUG_PATH (
	set "GODOT_ANDROID_KEYSTORE_DEBUG_PATH=%DEBUG_KEY%"
	set "GODOT_ANDROID_KEYSTORE_DEBUG_USER=androiddebugkey"
	set "GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD=android"
	set "MAKE_KEY=1"
)
if not defined GODOT_ANDROID_KEYSTORE_RELEASE_PATH (
	set "GODOT_ANDROID_KEYSTORE_RELEASE_PATH=%DEBUG_KEY%"
	set "GODOT_ANDROID_KEYSTORE_RELEASE_USER=androiddebugkey"
	set "GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=android"
	set "MAKE_KEY=1"
)
if defined MAKE_KEY if not exist "%DEBUG_KEY%" (
	echo Making the Android debug key...
	if not exist "%USERPROFILE%\.android" mkdir "%USERPROFILE%\.android"
	"%JAVA_HOME%\bin\keytool.exe" -genkeypair -keyalg RSA -keysize 2048 -validity 10000 -alias androiddebugkey -keystore "%DEBUG_KEY%" -storepass android -keypass android -dname "CN=Android Debug,O=Android,C=US"
	if errorlevel 1 goto :fail
)
if not exist "%GODOT_ANDROID_KEYSTORE_RELEASE_PATH%" (
	echo Keystore not found at "%GODOT_ANDROID_KEYSTORE_RELEASE_PATH%"
	goto :fail
)

if not exist "%TPL%" (
	echo Export template missing, downloading it ^(about 1 GB^)...
	curl.exe -L --fail -C - -o "%TPZ%" "https://github.com/godotengine/godot/releases/download/%VER%-stable/Godot_v%VER%-stable_export_templates.tpz"
	if errorlevel 1 goto :fail
	if not exist "%TPL_DIR%" mkdir "%TPL_DIR%"
	rem The archive is a zip with everything under templates\; only the Android release one is needed.
	tar -xf "%TPZ%" -C "%TPL_DIR%" --strip-components=1 templates/android_release.apk templates/version.txt
	if errorlevel 1 goto :fail
	del "%TPZ%"
)

if not exist "%OUT%" mkdir "%OUT%"
rem Keeps the editor from taking what is in here for part of the project.
if not exist "%OUT%\.gdignore" type nul > "%OUT%\.gdignore"

echo Importing...
"%GODOT%" --path "%ROOT%." --headless --import > "%LOG%" 2>&1

rem The settings folder of this build: the two paths, and the export template.
if not exist "%HOME_TPL%" mkdir "%HOME_TPL%"
copy /y "%TPL%" "%HOME_TPL%\" >nul
copy /y "%TPL_DIR%\version.txt" "%HOME_TPL%\" >nul
> "%HOME_CFG%" echo [gd_resource type="EditorSettings" format=3]
>> "%HOME_CFG%" echo.
>> "%HOME_CFG%" echo [resource]
>> "%HOME_CFG%" echo export/android/java_sdk_path = "%JAVA_HOME:\=/%"
>> "%HOME_CFG%" echo export/android/android_sdk_path = "%ANDROID_HOME:\=/%"

echo Exporting, which takes a minute...
if exist "%APK%" del "%APK%"
set "APPDATA=%HOME_DIR%"
"%GODOT%" --path "%ROOT%." --headless --export-release "Android" "%APK%" >> "%LOG%" 2>&1
if not exist "%APK%" (
	findstr /c:"ERROR" /c:"required" "%LOG%"
	echo The whole log is in "%LOG%"
	goto :fail
)

echo.
echo Built "%APK%"

if /i not "%~1"=="install" exit /b 0
for /f "tokens=1* delims==" %%A in ('findstr /b /c:"package/unique_name=" "%ROOT%export_presets.cfg"') do set "PKG=%%~B"
echo Installing on the phone...
"%ADB%" install -r "%APK%"
if errorlevel 1 goto :fail
"%ADB%" shell monkey -p %PKG% -c android.intent.category.LAUNCHER 1 >nul
if errorlevel 1 goto :fail
exit /b 0

:no_java
echo No JDK found. Install one (Android Studio brings its own), or set JAVA_HOME.

:fail
echo.
echo Build failed.
exit /b 1
