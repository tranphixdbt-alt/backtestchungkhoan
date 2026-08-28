@echo off
setlocal
cd /d "%~dp0"

powershell -NoProfile -ExecutionPolicy Bypass -File "packaging\build_setup.ps1"
if errorlevel 1 (
  echo.
  echo Tao Setup that bai.
  pause
  exit /b 1
)

echo.
echo Da tao xong bo cai dat.
pause
