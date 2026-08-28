@echo off
setlocal

set "APP_EXE=%LOCALAPPDATA%\AI Stock Benthanh\AI_STOCK_BENTHANH.exe"
set "APP_DIR=%LOCALAPPDATA%\AI Stock Benthanh"

if not exist "%APP_EXE%" (
  echo Khong tim thay ban cai dat trong may.
  echo Duong dan da kiem tra:
  echo %APP_EXE%
  echo.
  echo Hay cai dat bang file Setup truoc, sau do thu lai.
  pause
  exit /b 1
)

echo Dang mo ban cai dat...
start "" "%APP_EXE%"

