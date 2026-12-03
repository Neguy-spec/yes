@echo off
setlocal EnableExtensions EnableDelayedExpansion
cd /d "%~dp0"
title cubething Sideloader

echo.
echo   cubething Sideloader
echo   --------------------
echo.

set "PY_EXE="
set "PY_ARGS="

where python >nul 2>nul
if not errorlevel 1 (
  python -c "import sys; raise SystemExit(0 if sys.version_info >= (3,9) else 1)" >nul 2>nul
  if not errorlevel 1 set "PY_EXE=python"
)

if not defined PY_EXE (
  where py >nul 2>nul
  if not errorlevel 1 (
    py -3 -c "import sys; raise SystemExit(0 if sys.version_info >= (3,9) else 1)" >nul 2>nul
    if not errorlevel 1 (
      set "PY_EXE=py"
      set "PY_ARGS=-3"
    )
  )
)

if not defined PY_EXE (
  if exist "%LOCALAPPDATA%\Programs\Python\Python312\python.exe" set "PY_EXE=%LOCALAPPDATA%\Programs\Python\Python312\python.exe"
)

if not defined PY_EXE (
  echo Python 3.9 or newer is required. Installing Python 3.12 with winget...
  where winget >nul 2>nul
  if errorlevel 1 (
    echo.
    echo winget is not available on this computer.
    echo Install Python from https://www.python.org/downloads/ and run this file again.
    echo.
    pause
    exit /b 1
  )
  winget install --id Python.Python.3.12 --exact --silent --accept-package-agreements --accept-source-agreements --disable-interactivity
  if exist "%LOCALAPPDATA%\Programs\Python\Python312\python.exe" (
    set "PY_EXE=%LOCALAPPDATA%\Programs\Python\Python312\python.exe"
  ) else (
    echo.
    echo Python was installed. Close this window and run Sideloader.cmd again.
    echo.
    pause
    exit /b 0
  )
)

"%PY_EXE%" %PY_ARGS% app.py %*
if errorlevel 1 (
  echo.
  echo The sideloader stopped with an error. The log is in %LOCALAPPDATA%\cubething-sideloader\sideloader.log
  echo.
  if not defined CI pause
)

endlocal
