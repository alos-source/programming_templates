@echo off
rem ##########################################################################
rem # Script Name:    run_script.bat
rem # Author:         [Your Name]
rem # Version:        2.0
rem #
rem # Description:    Launches powershell_template.ps1 from the script's
rem #                 directory and propagates its exit code.
rem ##########################################################################

setlocal

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0powershell_template.ps1" %*
set "EXIT_CODE=%errorlevel%"

endlocal & exit /b %EXIT_CODE%
