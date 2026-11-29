@echo off
rem ##########################################################################
rem # Script Name:    batch_template.bat
rem # Author:         [Your Name]
rem # Version:        1.1
rem #
rem # Description:    Starter template for Windows batch automation scripts.
rem #                 Demonstrates safe path quoting, logging, error checking,
rem #                 and clean subroutine layout.
rem ##########################################################################

rem #-------------------------------------------------------------------------
rem # Configuration and variables
rem #-------------------------------------------------------------------------
setlocal enableextensions enabledelayedexpansion

set "SCRIPT_NAME=%~nx0"
set "LOG_DIR=%~dp0logs"
set "LOG_FILE=%LOG_DIR%\%SCRIPT_NAME%.log"

if not exist "%LOG_DIR%" (
    mkdir "%LOG_DIR%"
    if errorlevel 1 (
        echo [ERROR] Could not create log directory: "%LOG_DIR%"
        exit /b 1
    )
)

rem #-------------------------------------------------------------------------
rem # Main logic
rem #-------------------------------------------------------------------------
call :LogMessage "INFO" "Script execution started."

call :CheckPrerequisites
if errorlevel 1 goto :ErrorExit

set "TARGET_HOST=8.8.8.8"

ping -n 1 "%TARGET_HOST%" > nul 2>&1
if errorlevel 1 (
    call :LogMessage "ERROR" "Could not reach %TARGET_HOST%."
    goto :ErrorExit
) else (
    call :LogMessage "INFO" "Successfully pinged %TARGET_HOST%."
)

rem # Example loop over files in the script directory
for %%f in ("%~dp0*.txt") do (
    call :LogMessage "INFO" "Processing file: %%~f"
)

call :LogMessage "INFO" "Script execution finished."
goto :SuccessfulExit

rem #-------------------------------------------------------------------------
rem # Exit handlers
rem #-------------------------------------------------------------------------
:ErrorExit
echo.
echo =========================================================
echo !! An error occurred. Exiting with code 1. !!
echo =========================================================
endlocal
exit /b 1

:SuccessfulExit
echo.
echo =========================================================
echo !! Script completed successfully. !!
echo =========================================================
endlocal
exit /b 0

rem #-------------------------------------------------------------------------
rem # Subroutines (placed after exit handlers to prevent fall-through)
rem #-------------------------------------------------------------------------
:LogMessage
set "LOG_LEVEL=%~1"
set "MESSAGE=%~2"
set "TIMESTAMP=%date% %time%"
echo [%TIMESTAMP%] [%LOG_LEVEL%] %MESSAGE% >> "%LOG_FILE%"
echo [%TIMESTAMP%] [%LOG_LEVEL%] %MESSAGE%
exit /b 0

:CheckPrerequisites
call :LogMessage "INFO" "Checking prerequisites..."
where /q ping > nul 2>&1
if errorlevel 1 (
    call :LogMessage "ERROR" "Required command 'ping' was not found."
    exit /b 1
)
call :LogMessage "INFO" "Prerequisites satisfied."
exit /b 0
