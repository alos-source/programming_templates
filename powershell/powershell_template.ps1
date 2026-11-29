<#
.SYNOPSIS
    Starter template for Windows 11 PowerShell automation scripts (PS 5.1 and 7+ compatible).

.DESCRIPTION
    Demonstrates strict mode, fail-fast error handling, structured logging,
    safe path handling (-LiteralPath / Join-Path), and pipeline-friendly object output.

.PARAMETER ComputerName
    Target computer name to query. Defaults to the local computer.

.PARAMETER LogPath
    Path to the log file. Defaults to a file next to this script.

.EXAMPLE
    .\powershell_template.ps1 -ComputerName "localhost"

.EXAMPLE
    .\powershell_template.ps1 -ComputerName "Server01" -LogPath "C:\Logs\MyScript.log" -Verbose
#>
[CmdletBinding()]
param (
    [Parameter()]
    [ValidateNotNullOrEmpty()]
    [string]$ComputerName = $env:COMPUTERNAME,

    [Parameter()]
    [ValidateNotNullOrEmpty()]
    [string]$LogPath = (Join-Path -Path $PSScriptRoot -ChildPath 'MyScript.log')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

#----------------------------------------------------------------------------------
# Region: Function declarations
#----------------------------------------------------------------------------------

function Write-Log {
    <#
    .SYNOPSIS
        Writes a timestamped log entry to the Information/Verbose stream and a log file.
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Message,

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$LogFile = $LogPath,

        [Parameter()]
        [ValidateSet('INFO', 'WARN', 'ERROR')]
        [string]$Level = 'INFO'
    )

    $timestamp = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
    $logEntry = "[{0}] [{1}] {2}" -f $timestamp, $Level, $Message

    if ($Level -eq 'WARN') {
        Write-Warning $logEntry
    }
    elseif ($Level -eq 'ERROR') {
        Write-Error $logEntry -ErrorAction Continue
    }
    else {
        Write-Information $logEntry -InformationAction Continue
    }

    $logDirectory = Split-Path -Path $LogFile -Parent
    if ($logDirectory -and -not (Test-Path -LiteralPath $logDirectory)) {
        $null = New-Item -Path $logDirectory -ItemType Directory -Force
    }

    Add-Content -LiteralPath $LogFile -Value $logEntry -Encoding UTF8
}

#----------------------------------------------------------------------------------
# Region: Main script logic
#----------------------------------------------------------------------------------

Write-Log -Message ("Script execution started for '{0}'." -f $ComputerName) -Level 'INFO'

try {
    if (-not (Test-Connection -ComputerName $ComputerName -Count 1 -Quiet)) {
        throw ("The computer '{0}' is not reachable." -f $ComputerName)
    }

    $osInfo = Get-CimInstance -ClassName Win32_OperatingSystem -ComputerName $ComputerName
    if ($null -eq $osInfo) {
        throw ("Could not retrieve OS information from '{0}'." -f $ComputerName)
    }

    Write-Log -Message ("Retrieved OS version '{0}' from '{1}'." -f $osInfo.Version, $ComputerName) -Level 'INFO'

    [PSCustomObject]@{
        ComputerName = $ComputerName
        Caption      = $osInfo.Caption
        Version      = $osInfo.Version
        TimestampUtc = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
    }
}
catch {
    Write-Log -Message ("An error occurred: {0}" -f $_.Exception.Message) -Level 'ERROR'
    throw
}
finally {
    Write-Log -Message 'Script execution finished.' -Level 'INFO'
}
