@echo off
setlocal
cd /d "%~dp0"

set "PYTHON=C:\Users\admin\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe"

echo Checking Flask...
"%PYTHON%" -c "import flask" >nul 2>nul
if errorlevel 1 (
  echo Flask chưa có. Đang cài đặt...
  "%PYTHON%" -m pip install -r "AI_STOCK_BENTHANH\requirements_gui.txt"
  if errorlevel 1 (
    echo Cài Flask thất bại.
    pause
    exit /b 1
  )
)

echo Đang khởi chạy GUI tại http://127.0.0.1:5010
start "" http://127.0.0.1:5010
"%PYTHON%" "AI_STOCK_BENTHANH\run_gui.py"
