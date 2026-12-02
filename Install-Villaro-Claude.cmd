@echo off
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install-Villaro-Claude.ps1" %*
set "VILLARO_INSTALL_EXIT=%ERRORLEVEL%"
if not "%VILLARO_INSTALL_EXIT%"=="0" echo Villaro setup did not complete. Read the error above.
pause
exit /b %VILLARO_INSTALL_EXIT%
