@echo off
setlocal
cd /d "%~dp0"
echo Starting bundled Python in:
echo %CD%
"C:\Users\admin\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe" -i
