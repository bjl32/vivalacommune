@echo off
rem Wrapper so the dev-install script runs under any PowerShell execution policy.
rem Uses PowerShell 7 when available, otherwise Windows PowerShell 5.1.
setlocal
set "PSH="
where pwsh >nul 2>nul && set "PSH=pwsh"
if not defined PSH set "PSH=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"

"%PSH%" -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-dev.ps1" %*
exit /b %ERRORLEVEL%
