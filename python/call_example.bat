@echo off
rem ##########################################################################
rem # Script Name:    call_example.bat
rem # Author:         [Your Name]
rem # Version:        2.0
rem #
rem # Description:    Runs the PEP-723 Python template via uv, automatically
rem #                 resolving isolated dependencies without a manual venv.
rem ##########################################################################

setlocal

where /q uv > nul 2>&1
if errorlevel 1 (
    echo [ERROR] 'uv' was not found in PATH. Install uv from https://docs.astral.sh/uv/
    endlocal
    exit /b 1
)

uv run "%~dp0python_template.py" %*
set "EXIT_CODE=%errorlevel%"

endlocal & exit /b %EXIT_CODE%
