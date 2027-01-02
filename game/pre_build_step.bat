@echo off
rem GameMaker runs this before every build on Windows.
rem It copies the VERSION macro to resources\app\manifests\app_version.txt.
rem Keep it in step with pre_build_step.sh, which does the same on macOS and Linux.

setlocal
set "MACROS_FILE=%~dp0scripts\define_global_macros\define_global_macros.gml"
set "VERSION_FILE=%~dp0..\resources\app\manifests\app_version.txt"
set "VERSION="

rem Splits the line at its quotes, so the second part is the version.
for /f tokens^=2^ delims^=^" %%v in ('findstr /b /c:"#macro VERSION " "%MACROS_FILE%"') do set "VERSION=%%v"

rem A problem here only prints a warning, so it never stops the build.
if not defined VERSION (
  echo WARNING: VERSION not found, app_version.txt was not updated
) else if not exist "%VERSION_FILE%" (
  echo WARNING: app_version.txt not found, it was not updated
) else (
  >"%VERSION_FILE%" echo %VERSION%
)

exit /b 0
