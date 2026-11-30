@echo off
setlocal
title cubething app - sideload setup
cd /d "%~dp0"

echo.
echo   cubething app - sideload setup
echo   Installs Apple Mobile Device Support, iTunes, and Sideloadly,
echo   then repairs drivers until the iPhone/iPad is detected.
echo.

where powershell.exe >nul 2>nul
if errorlevel 1 (
  echo [sideload] PowerShell is required but was not found.
  pause
  exit /b 1
)

if not exist "%~dp0Sideload-Setup.ps1" (
  echo [sideload] Sideload-Setup.ps1 is missing next to this file.
  echo [sideload] Extract the whole release zip and run this file again.
  pause
  exit /b 1
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Sideload-Setup.ps1" %*
set "RESULT=%ERRORLEVEL%"

echo.
if "%RESULT%"=="0" (
  echo [sideload] Setup finished. Open Sideloadly and drop the IPA in.
) else (
  echo [sideload] Setup finished with warnings. Read the checklist above.
)
echo.
pause
exit /b %RESULT%
