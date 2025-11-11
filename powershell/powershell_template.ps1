<#
.SYNOPSIS
    A short, one-line description of the script.
.DESCRIPTION
    A more detailed description of the script: what it does, its intended use, and how to run it.
.PARAMETER ComputerName
    The name of the computer where the operation should be performed.
.PARAMETER LogPath
    Path to the log file. By default it is stored in the same directory as the script.
.EXAMPLE
    .\MyPowerShellScript.ps1 -ComputerName "Server01"
    Runs the script against the server named "Server01".
.EXAMPLE
    .\MyPowerShellScript.ps1 -ComputerName "Server02" -LogPath "C:\Logs\MyScript.log"
    Runs the script on "Server02" and writes the log file to "C:\Logs\MyScript.log".
.NOTES
    Author: [Your Name]
    Date: [Today's Date]
    Version: 1.0
#>

[# PowerShell scripts should start with "CmdletBinding" to enable advanced features.
#]
[CmdletBinding(DefaultParameterSetName='DefaultSet')]
param (
    [Parameter(Mandatory=$true,
               HelpMessage="The name of the computer where the operation should be performed.")]
    [string]$ComputerName,

    [Parameter(HelpMessage="Path to the log file.")]
    [string]$LogPath = (Join-Path -Path $PSScriptRoot -ChildPath "MyScript.log")
)

#----------------------------------------------------------------------------------
# Region: Function declarations
#----------------------------------------------------------------------------------

function Write-Log {
    <#
    .SYNOPSIS
        Writes a message to the console and to a log file.
    #>
    param (
        [Parameter(Mandatory=$true)]
        [string]$Message,
        [string]$LogFile = $LogPath,
        [ValidateSet("INFO", "WARN", "ERROR")]
        [string]$Level = "INFO"
    )

    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "[$timestamp] [$Level] $Message"

    # Output to console
    Write-Host $logEntry
    
    # Ensure the directory exists
    $logDirectory = Split-Path -Path $LogFile -Parent
    if (-not (Test-Path -Path $logDirectory)) {
        New-Item -Path $logDirectory -ItemType Directory -Force | Out-Null
    }

    # Append to the log file
    Add-Content -Path $LogFile -Value $logEntry
}

#----------------------------------------------------------------------------------
# Region: Main script logic
#----------------------------------------------------------------------------------

# Greeting and script start
Write-Log -Message "Script execution started for '$ComputerName'..." -Level "INFO"

try {
    # Test if the computer is reachable
    if (-not (Test-Connection -ComputerName $ComputerName -Count 1 -Quiet)) {
        Write-Log -Message "The computer '$ComputerName' is not reachable." -Level "ERROR"
        # Prefer throwing an exception to stop the script.
        throw "Computer not reachable."
    }
    
    # Example operation
    $osInfo = Get-CimInstance -ClassName Win32_OperatingSystem -ComputerName $ComputerName
    Write-Log -Message "Successfully retrieved OS information for '$ComputerName'." -Level "INFO"
    
    # Example variable for demonstration
    $version = $osInfo.Version
    Write-Log -Message "The OS version is: $version" -Level "INFO"

    # Error handling for the WMI query
    if ($null -eq $osInfo) {
        Write-Log -Message "Could not retrieve OS information from '$ComputerName'." -Level "ERROR"
    }
    
    # Further logic here...

} catch {
    # Catch errors
    Write-Log -Message "An error occurred: $_" -Level "ERROR"
    # Exit the script on a fatal error
    Exit 1
}

# Script end
Write-Log -Message "Script execution finished." -Level "INFO"